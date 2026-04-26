import * as admin from 'firebase-admin';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { onDocumentCreated, onDocumentDeleted, onDocumentUpdated } from 'firebase-functions/v2/firestore';
import axios from 'axios';

admin.initializeApp();
const db = admin.firestore();

// ─── date helpers ─────────────────────────────────────────────────────────────

/**
 * Parses "DD.MM.YYYY" + "HH:mm" into a local Date.
 * All dates in Firestore are stored in this format.
 */
function parseDateTimeStr(dateStr: string, timeStr: string): Date {
  const [dd, mm, yyyy] = dateStr.split('.');
  const [hh, min] = timeStr.split(':');
  // Dates are stored in Europe/Istanbul time (UTC+3).
  // Use an explicit offset so the Date is correctly anchored to UTC.
  return new Date(`${yyyy}-${mm}-${dd}T${hh}:${min}:00+03:00`);
}

// ─── Zoom helpers ─────────────────────────────────────────────────────────────

async function getZoomToken(): Promise<string> {
  const accountId = process.env.ZOOM_ACCOUNT_ID;
  const clientId = process.env.ZOOM_CLIENT_ID;
  const clientSecret = process.env.ZOOM_CLIENT_SECRET;

  if (!accountId || !clientId || !clientSecret) {
    throw new Error('Zoom credentials not configured in functions/.env.local');
  }

  const credentials = Buffer.from(`${clientId}:${clientSecret}`).toString('base64');
  const response = await axios.post<{ access_token: string }>(
    `https://zoom.us/oauth/token?grant_type=account_credentials&account_id=${accountId}`,
    null,
    {
      headers: {
        Authorization: `Basic ${credentials}`,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
    },
  );
  return response.data.access_token;
}

/**
 * Tries to end a running Zoom meeting first.
 * Falls back to deleting the scheduled meeting if it was never started.
 * Both operations make the join URL invalid.
 */
async function endOrDeleteZoomMeeting(token: string, meetingId: string): Promise<void> {
  try {
    await axios.put(
      `https://api.zoom.us/v2/meetings/${meetingId}/status`,
      { action: 'end' },
      {
        headers: {
          Authorization: `Bearer ${token}`,
          'Content-Type': 'application/json',
        },
      },
    );
    console.log(`Ended live Zoom meeting ${meetingId}`);
  } catch {
    // Meeting was not live — delete the scheduled meeting instead
    try {
      await axios.delete(`https://api.zoom.us/v2/meetings/${meetingId}`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      console.log(`Deleted Zoom meeting ${meetingId}`);
    } catch (deleteErr) {
      // Meeting may already be gone (deleted by instructor/student) — safe to ignore
      console.warn(`Could not end/delete Zoom meeting ${meetingId}:`, deleteErr);
    }
  }
}

// ─── notification helper ──────────────────────────────────────────────────────

interface NotificationParams {
  userId: string;
  type: string;
  titleTr: string;
  titleEn: string;
  bodyTr: string;
  bodyEn: string;
  appointmentId: string;
  role: 'student' | 'instructor';
}

async function sendNotification(params: NotificationParams): Promise<void> {
  const { userId, type, titleTr, titleEn, bodyTr, bodyEn, appointmentId } = params;

  // Create in-app notification document. FCM push is handled exclusively by
  // the onNotificationCreated trigger to avoid double-sending.
  await db.collection('notifications').add({
    userId,
    type,
    title: { tr: titleTr, en: titleEn },
    body: { tr: bodyTr, en: bodyEn },
    appointmentId,
    read: false,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
}

// ─── Firestore trigger ────────────────────────────────────────────────────────

/**
 * Fires whenever a new document is created in /notifications/{notifId}.
 *
 * Sends an FCM push notification to the target user so they receive it
 * even when the app is closed. Works for ALL notification types:
 * appointment_request, appointment_approved, appointment_rejected,
 * appointment_cancelled, appointment_auto_rejected, etc.
 */
export const onNotificationCreated = onDocumentCreated(
  {
    document: 'notifications/{notifId}',
    region: 'europe-west1',
  },
  async (event) => {
    const data = event.data?.data();
    if (!data) return;

    const userId: string = data.userId;
    const appointmentId: string | undefined = data.appointmentId;
    const titleObj: { tr: string; en: string } = data.title ?? {};
    const bodyObj: { tr: string; en: string } = data.body ?? {};

    // Fetch user to get language + FCM tokens
    const userDoc = await db.collection('users').doc(userId).get();
    if (!userDoc.exists) return;

    const userData = userDoc.data()!;
    const fcmTokens: string[] = userData.fcmTokens ?? [];
    if (fcmTokens.length === 0) return;

    const isTr: boolean = (userData.language ?? 'tr') === 'tr';
    const title = isTr ? titleObj.tr : titleObj.en;
    const body = isTr ? bodyObj.tr : bodyObj.en;
    if (!title) return;

    // Determine role for navigation on tap
    const role: string = userData.role ?? 'student';

    const message: admin.messaging.MulticastMessage = {
      tokens: fcmTokens,
      notification: { title, body },
      data: {
        ...(appointmentId ? { appointmentId } : {}),
        role,
      },
      android: {
        notification: {
          channelId: 'campusknock_high',
          priority: 'high',
        },
      },
      apns: {
        payload: {
          aps: { sound: 'default' },
        },
      },
    };

    const result = await admin.messaging().sendEachForMulticast(message);

    // Remove stale tokens
    const staleTokens: string[] = [];
    result.responses.forEach((resp, idx) => {
      if (
        !resp.success &&
        resp.error?.code === 'messaging/registration-token-not-registered'
      ) {
        staleTokens.push(fcmTokens[idx]);
      }
    });
    if (staleTokens.length > 0) {
      await db.collection('users').doc(userId).update({
        fcmTokens: admin.firestore.FieldValue.arrayRemove(...staleTokens),
      });
    }
  },
);

// ─── scheduled functions ──────────────────────────────────────────────────────

/**
 * Runs every 15 minutes.
 *
 * Finds all pending appointments whose responseDeadline has passed and
 * marks them as `expired`, then sends a notification to the student.
 *
 * Requires a Firestore composite index on:
 *   appointments: status ASC, responseDeadline ASC
 * (already defined in firestore.indexes.json)
 */
export const expireUnansweredAppointments = onSchedule(
  {
    schedule: 'every 15 minutes',
    timeZone: 'Europe/Istanbul',
    region: 'europe-west1',
  },
  async () => {
    const now = new Date();
    const nowTimestamp = admin.firestore.Timestamp.fromDate(now);

    // Fetch all pending appointments; filter in-memory so we can also catch
    // appointments whose slot time has already passed (regardless of deadline).
    const pendingSnap = await db
      .collection('appointments')
      .where('status', '==', 'pending')
      .get();

    const expiredDocs = pendingSnap.docs.filter((doc) => {
      const appt = doc.data();
      // null deadline (e.g. admin-created appointments) means no response window —
      // only expire once the slot time itself has passed.
      const deadline: Date | null = appt.responseDeadline != null
        ? (appt.responseDeadline as admin.firestore.Timestamp).toDate()
        : null;
      let slotDt: Date;
      try {
        slotDt = parseDateTimeStr(appt.slotDate as string, appt.startTime as string);
      } catch {
        return false;
      }
      return (deadline !== null && deadline < now) || slotDt < now;
    });

    if (expiredDocs.length === 0) {
      console.log('expireUnansweredAppointments: nothing to expire');
      return;
    }

    console.log(
      `expireUnansweredAppointments: expiring ${expiredDocs.length} appointments`,
    );

    const batch = db.batch();

    for (const doc of expiredDocs) {
      batch.update(doc.ref, {
        status: 'expired',
        updatedAt: nowTimestamp,
      });
    }

    // Commit status changes first, then notify
    await batch.commit();
    console.log('expireUnansweredAppointments: batch committed');

    // Send notifications after commit so appointment status is updated
    for (const doc of expiredDocs) {
      const appt = doc.data();
      try {
        await sendNotification({
          userId: appt.studentId as string,
          type: 'appointment_expired',
          titleTr: 'Randevu Süresi Doldu',
          titleEn: 'Appointment Expired',
          bodyTr: `${appt.slotDate} tarihinde saat ${appt.startTime} için randevu talebiniz yanıt süresi dolduğundan sona erdi.`,
          bodyEn: `Your appointment request on ${appt.slotDate} at ${appt.startTime} has expired because no response was given in time.`,
          appointmentId: doc.id,
          role: 'student',
        });
      } catch (err) {
        console.error(
          `expireUnansweredAppointments: failed to notify student ${appt.studentId as string} for appointment ${doc.id}:`,
          err,
        );
      }
    }

    console.log('expireUnansweredAppointments: done');
  },
);

/**
 * Runs every 5 minutes.
 *
 * Finds approved appointments that have a Zoom meeting link and whose
 * end time has already passed, then ends/deletes the Zoom meeting so
 * the join URL becomes invalid.
 *
 * Skipped entirely when Zoom credentials are not set in the environment.
 */
export const endExpiredZoomMeetings = onSchedule(
  {
    schedule: 'every 5 minutes',
    timeZone: 'Europe/Istanbul',
    region: 'europe-west1',
  },
  async () => {
    const zoomConfigured =
      process.env.ZOOM_ACCOUNT_ID &&
      process.env.ZOOM_CLIENT_ID &&
      process.env.ZOOM_CLIENT_SECRET;

    if (!zoomConfigured) {
      console.log('endExpiredZoomMeetings: Zoom not configured — skipping');
      return;
    }

    const now = new Date();

    // Fetch all approved appointments (in-memory filter avoids composite index)
    const approvedSnap = await db
      .collection('appointments')
      .where('status', '==', 'approved')
      .get();

    const expired = approvedSnap.docs.filter((doc) => {
      const appt = doc.data();
      // Skip if no Zoom meeting or already cleaned up
      if (!appt.zoomMeetingId || appt.zoomMeetingEnded === true) return false;
      // Check whether the meeting's end time has passed
      const endDt = parseDateTimeStr(
        appt.slotDate as string,
        appt.endTime as string,
      );
      return endDt < now;
    });

    if (expired.length === 0) {
      console.log('endExpiredZoomMeetings: no expired meetings');
      return;
    }

    console.log(`endExpiredZoomMeetings: ending ${expired.length} meeting(s)`);

    let token: string;
    try {
      token = await getZoomToken();
    } catch (err) {
      console.error('endExpiredZoomMeetings: failed to get Zoom token', err);
      return;
    }

    const batch = db.batch();

    for (const doc of expired) {
      const meetingId = doc.data().zoomMeetingId as string;
      await endOrDeleteZoomMeeting(token, meetingId);
      batch.update(doc.ref, {
        zoomMeetingEnded: true,
      });
    }

    await batch.commit();
    console.log('endExpiredZoomMeetings: done');
  },
);

// ─── reminder notifications ───────────────────────────────────────────────────

/**
 * Runs every 15 minutes.
 *
 * Finds approved appointments whose reminder window is NOW:
 *   appointment_start - user.reminderSettings.beforeMinutes  ≤  now
 *                                                            <  appointment_start - beforeMinutes + 15 min
 *
 * Sends a reminder notification to both student and instructor.
 * Sets `reminderSent: true` on the appointment to prevent duplicate sends.
 */
/**
 * Returns true if `now` falls within the reminder window:
 *   [appointmentStart - beforeMinutes,  appointmentStart - beforeMinutes + 15 min)
 */
function isInReminderWindow(
  startDt: Date,
  beforeMinutes: number,
  now: Date,
): boolean {
  const windowStart = new Date(startDt.getTime() - beforeMinutes * 60_000);
  const windowEnd = new Date(windowStart.getTime() + 15 * 60_000);
  return now >= windowStart && now < windowEnd;
}

/**
 * Runs every 15 minutes.
 *
 * Finds approved appointments whose reminder window is active and sends
 * reminder push notifications to both the student and the instructor
 * based on each user's reminderSettings.beforeMinutes preference.
 *
 * Sets `reminderSent: true` on the appointment once the last possible
 * reminder window (min beforeMinutes of the two users) has been reached,
 * so the appointment is not rechecked on subsequent runs.
 */
export const sendAppointmentReminders = onSchedule(
  {
    schedule: '*/15 * * * *',
    timeZone: 'Europe/Istanbul',
    region: 'europe-west1',
  },
  async () => {
    const now = new Date();

    // Fetch all approved appointments; filter reminderSent in-memory
    // (Firestore does not match documents where the field is absent via ==false)
    const snap = await db
      .collection('appointments')
      .where('status', '==', 'approved')
      .get();

    if (snap.empty) {
      console.log('sendAppointmentReminders: nothing to remind');
      return;
    }

    console.log(`sendAppointmentReminders: checking ${snap.size} appointments`);

    for (const doc of snap.docs) {
      const appt = doc.data();

      // Skip if reminder already sent
      if (appt.reminderSent === true) continue;

      let startDt: Date;
      try {
        startDt = parseDateTimeStr(appt.slotDate as string, appt.startTime as string);
      } catch {
        console.warn(`sendAppointmentReminders: cannot parse date for appointment ${doc.id}`);
        continue;
      }

      // Fetch both user documents in parallel
      const [studentDoc, instructorDoc] = await Promise.all([
        db.collection('users').doc(appt.studentId as string).get(),
        db.collection('users').doc(appt.instructorId as string).get(),
      ]);

      const studentBefore: number =
        (studentDoc.data()?.reminderSettings as { beforeMinutes?: number } | undefined)
          ?.beforeMinutes ?? 60;
      const instructorBefore: number =
        (instructorDoc.data()?.reminderSettings as { beforeMinutes?: number } | undefined)
          ?.beforeMinutes ?? 60;

      const studentInWindow = studentDoc.exists && isInReminderWindow(startDt, studentBefore, now);
      const instructorInWindow = instructorDoc.exists && isInReminderWindow(startDt, instructorBefore, now);

      if (!studentInWindow && !instructorInWindow) continue;

      // The smallest beforeMinutes fires last (closest to the appointment).
      // When we're in that final window, mark reminderSent BEFORE sending so
      // a concurrent function run skips this appointment and avoids duplicates.
      const minBefore = Math.min(studentBefore, instructorBefore);
      const isLastWindow = isInReminderWindow(startDt, minBefore, now);
      if (isLastWindow) {
        try {
          await doc.ref.update({ reminderSent: true });
        } catch (err) {
          console.error(
            `sendAppointmentReminders: failed to mark reminderSent for ${doc.id}:`, err,
          );
          continue;
        }
      }

      // ── Student reminder ──────────────────────────────────────────────
      if (studentInWindow) {
        try {
          await sendNotification({
            userId: appt.studentId as string,
            type: 'appointment_reminder',
            titleTr: 'Randevu Hatırlatıcısı',
            titleEn: 'Appointment Reminder',
            bodyTr: `${appt.slotDate} tarihinde saat ${appt.startTime} randevunuz ${studentBefore} dakika sonra başlıyor.`,
            bodyEn: `Your appointment on ${appt.slotDate} at ${appt.startTime} starts in ${studentBefore} minutes.`,
            appointmentId: doc.id,
            role: 'student',
          });
        } catch (err) {
          console.error(
            `sendAppointmentReminders: failed student reminder for ${doc.id}:`, err,
          );
        }
      }

      // ── Instructor reminder ───────────────────────────────────────────
      if (instructorInWindow) {
        try {
          await sendNotification({
            userId: appt.instructorId as string,
            type: 'appointment_reminder',
            titleTr: 'Randevu Hatırlatıcısı',
            titleEn: 'Appointment Reminder',
            bodyTr: `${appt.slotDate} tarihinde saat ${appt.startTime} randevunuz ${instructorBefore} dakika sonra başlıyor.`,
            bodyEn: `Your appointment on ${appt.slotDate} at ${appt.startTime} starts in ${instructorBefore} minutes.`,
            appointmentId: doc.id,
            role: 'instructor',
          });
        } catch (err) {
          console.error(
            `sendAppointmentReminders: failed instructor reminder for ${doc.id}:`, err,
          );
        }
      }
    }

    console.log('sendAppointmentReminders: done');
  },
);

// ─── FCM token deduplication ──────────────────────────────────────────────────

/**
 * Fires whenever a user document is updated.
 *
 * When a new FCM token is added to `users/{uid}.fcmTokens`, this function
 * finds any other user document that still holds the same token (left behind
 * after a crash or unclean logout) and removes it using the Admin SDK —
 * bypassing Firestore security rules that prevent client-side cross-user queries.
 */
export const onFcmTokenAdded = onDocumentUpdated(
  {
    document: 'users/{uid}',
    region: 'europe-west1',
  },
  async (event) => {
    const beforeTokens: string[] = event.data?.before.data()?.fcmTokens ?? [];
    const afterTokens: string[] = event.data?.after.data()?.fcmTokens ?? [];
    const uid = event.params.uid;

    // Only care about newly added tokens
    const newTokens = afterTokens.filter((t) => !beforeTokens.includes(t));
    if (newTokens.length === 0) return;

    console.log(`onFcmTokenAdded: uid=${uid} added ${newTokens.length} token(s) — checking for duplicates`);

    for (const token of newTokens) {
      const snap = await db
        .collection('users')
        .where('fcmTokens', 'array-contains', token)
        .get();

      const others = snap.docs.filter((d) => d.id !== uid);
      if (others.length === 0) continue;

      console.log(`onFcmTokenAdded: removing token from ${others.length} other user(s)`);

      const batch = db.batch();
      for (const doc of others) {
        batch.update(doc.ref, {
          fcmTokens: admin.firestore.FieldValue.arrayRemove(token),
        });
      }
      await batch.commit();
    }
  },
);

// ─── department deletion cascade ──────────────────────────────────────────────

/**
 * Fires whenever a department document is deleted.
 *
 * Nullifies the `departmentId` field on all instructors and students
 * that belonged to the deleted department, so their records no longer
 * reference a non-existent department.
 */
export const onDepartmentDeleted = onDocumentDeleted(
  {
    document: 'departments/{deptId}',
    region: 'europe-west1',
  },
  async (event) => {
    const deptId = event.params.deptId;
    console.log(`onDepartmentDeleted: department ${deptId} deleted — nullifying references`);

    const [instructorSnap, studentSnap] = await Promise.all([
      db.collection('instructors').where('departmentId', '==', deptId).get(),
      db.collection('students').where('departmentId', '==', deptId).get(),
    ]);

    if (instructorSnap.empty && studentSnap.empty) {
      console.log(`onDepartmentDeleted: no instructors or students referenced department ${deptId}`);
      return;
    }

    const batch = db.batch();

    for (const doc of instructorSnap.docs) {
      batch.update(doc.ref, { departmentId: null });
    }
    for (const doc of studentSnap.docs) {
      batch.update(doc.ref, { departmentId: null });
    }

    await batch.commit();

    console.log(
      `onDepartmentDeleted: nullified departmentId on ` +
      `${instructorSnap.size} instructor(s) and ${studentSnap.size} student(s)`,
    );
  },
);
