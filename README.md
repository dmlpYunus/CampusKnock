# CampusKnock

A university appointment scheduling system built with Flutter and Firebase. Students book 30-minute consultation slots with instructors; instructors manage their availability and approve or reject requests.

> Documentation is available in [English](SETUP.md) and [Türkçe](SETUP.tr.md).

---

## Features

### Students
- Browse instructors and book 30-minute appointment slots
- Track upcoming appointments by status (Pending, Approved)
- Cancel pending appointments
- Join Zoom meetings directly from approved appointments
- Review past appointments (last 6 months) filtered by Completed, Lapsed, Rejected, or Cancelled
- Receive push notifications for appointment status changes

### Instructors
- See today's approved appointments with time slots
- Approve or reject pending requests with swipe gestures
- Browse upcoming and past appointments
- Manage availability: working hours and blocked dates
- Automatic Zoom meeting creation on approval
- Receive push notifications for new requests

### Admin
- Create instructors (provisions Firebase Auth user + Firestore records)
- View, deactivate, or delete students and instructors
- Manage all appointments and override slot limits
- Manage departments (Turkish + English names)
- Manage rejection/cancellation reasons
- Configure system settings: max active appointments, response deadlines
- Bulk CSV import for departments, instructors, and rejection reasons
- View statistics: total students, instructors, and appointments

---

## Screenshots

### Authentication
<p align="center">
  <img src="assets/screenshots/campusknock_login.PNG" width="220" alt="Login"/>
  &nbsp;&nbsp;
  <img src="assets/screenshots/campusknock_register.PNG" width="220" alt="Register"/>
</p>

### Student
<p align="center">
  <img src="assets/screenshots/student_reservation.PNG" width="220" alt="Book Appointment"/>
  &nbsp;&nbsp;
  <img src="assets/screenshots/appointment_details_approved.PNG" width="220" alt="Appointment Details"/>
  &nbsp;&nbsp;
  <img src="assets/screenshots/student_history.PNG" width="220" alt="Appointment History"/>
</p>

### Instructor
<p align="center">
  <img src="assets/screenshots/instructor_today-1.PNG" width="220" alt="Today's Schedule"/>
</p>

### Admin
<p align="center">
  <img src="assets/screenshots/admin_dashboard.PNG" width="220" alt="Dashboard"/>
  &nbsp;&nbsp;
  <img src="assets/screenshots/admin_settings.PNG" width="220" alt="System Settings"/>
</p>

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter (Dart SDK ≥ 3.8.0) |
| State Management | Riverpod 3.x |
| Models | freezed + json_serializable |
| Navigation | go_router |
| Database | Cloud Firestore |
| Auth | Firebase Authentication |
| Push Notifications | FCM HTTP v1 — server-side via Cloud Functions (Blaze) or client-side (Spark) |
| Video Meetings | Zoom Server-to-Server OAuth (optional) |
| HTTP | Dio, googleapis_auth |
| Local Storage | shared_preferences, flutter_dotenv |
| Deep Linking | app_links |
| Localization | flutter_localizations + intl (TR + EN) |
| Logging | Firebase Crashlytics + Analytics + Firestore `/logs` |
| Code Quality | very_good_analysis |

---

## Supported Platforms

| Platform | Minimum Version |
|----------|----------------|
| Android | 10 (API 29) |
| iOS | 18 |
| Web | Modern browsers (Chrome, Safari, Firefox) |

---

## Architecture

```
lib/
├── core/
│   ├── config/          # Feature flags, environment config
│   ├── constants/       # App-wide constants and colors
│   ├── theme/           # Light/dark theme definitions
│   ├── localization/    # .arb files for TR + EN
│   ├── router/          # go_router configuration
│   ├── services/        # FCM direct service (Spark plan push)
│   └── utils/           # Date utils, validators, extensions
│
├── data/
│   ├── models/          # freezed models (UserModel, AppointmentModel, …)
│   ├── datasources/     # Direct Firestore/Auth/Zoom calls
│   └── repositories/    # Business logic layer over datasources
│
└── presentation/
    ├── auth/            # Login, Signup, ForgotPassword, ChangePassword
    ├── student/         # Student shell, instructor list, reservation, upcoming, past, profile
    ├── instructor/      # Instructor shell (Today, Approval, Upcoming, History, Profile) + availability
    ├── admin/           # Admin shell (Dashboard, Appointments, Instructors, Students, Settings)
    └── shared/          # Notifications screen, widgets, providers
```

**There is no domain/usecases layer** — business logic lives directly in repositories.

---

## Firestore Schema

```
/users/{uid}           — Base user: name, email, role, language, theme, fcmTokens, isActive
/students/{uid}        — Student: studentNumber, departmentId
/instructors/{uid}     — Instructor: title, weeklySlots, blockedDates, workingHours
/departments/{id}      — Department: { name: { tr, en } }
/appointments/{id}     — Appointment: studentId, instructorId, slotDate, startTime,
                         status, zoomLink, responseDeadline, approvedAt, rejectedAt,
                         rejectionReasonId, cancellationReasonId, cancelledBy, ...
/notifications/{id}    — Notification: userId, title/body (localized map), read
/rejectionReasons/{id} — Pre-defined rejection and cancellation reasons
/settings/global       — System config: maxActiveAppointmentsPerInstructor,
                         responseDeadlineHours
/logs/{id}             — Audit log entries
```

---

## Getting Started

For the full walkthrough, see **[SETUP.md](SETUP.md)** (English) or **[SETUP.tr.md](SETUP.tr.md)** (Türkçe).

### Quick Start (Spark — Free Plan)

```bash
# 1. Clone & install
git clone <repo-url>
cd campusknock
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# 2. Firebase setup
firebase login
flutterfire configure

# 3. Deploy rules & indexes
firebase deploy --only firestore:rules,firestore:indexes

# 4. Environment
cp .env.example .env   # fill in the values

# 5. (Required for push notifications) Add a service account
#    Firebase Console → Project Settings → Service Accounts → Generate new private key
#    Save the downloaded JSON as assets/service_account.json
#    File structure reference: assets/service_account.example.json

# 6. Run
flutter run
```

### First Admin Setup

1. Run the app → register a normal account on the **Sign Up** screen.
2. Firebase Console → Firestore → `users` collection → find the new user document → change `role` to `admin`.
3. Log in as admin → add **Departments**, **Rejection Reasons**, and **Instructors** in that order (bulk CSV import is supported — samples live in `assets/seed/`).

> Students cannot register until at least one department exists. Instructors cannot reject appointments until rejection reasons are defined.

Details and step-by-step instructions → **[SETUP.md §7](SETUP.md#7-first-run--admin--seed-data)**.

---

## Push Notifications

CampusKnock can deliver push notifications in two modes:

| Plan | Delivery | How it works |
|------|----------|--------------|
| **Spark (Free)** | FCM HTTP v1 API | The app calls FCM directly from the client. Requires `assets/service_account.json`. |
| **Blaze (Paid)** | Cloud Functions | The `onNotificationCreated` Firestore trigger sends push server-side. More secure — recommended. |

Selection is controlled via `ENABLE_CLOUD_FUNCTIONS=true/false` in `.env`.

**Scheduled reminder notifications** only run on the Blaze plan (they require Cloud Functions).

Details → **[SETUP.md §9](SETUP.md#9-cloud-functions-blaze-plan-only)**.

---

## Cloud Functions (Blaze Plan)

Six Cloud Functions run on the Blaze plan. Each is deployed from `functions/src/index.ts`.

| Function | Type | Purpose |
|---|---|---|
| `onNotificationCreated` | Firestore trigger | Sends an FCM push when a notification document is created; prunes invalid tokens |
| `onFcmTokenAdded` | Firestore trigger | Removes a newly added FCM token from any other user document that still holds it |
| `onDepartmentDeleted` | Firestore trigger | Nullifies `departmentId` on all students and instructors referencing the deleted department |
| `expireUnansweredAppointments` | Scheduled (every 15 min) | Marks pending appointments past their response deadline as rejected |
| `endExpiredZoomMeetings` | Scheduled (every 5 min) | Ends or deletes Zoom meetings whose slot has passed |
| `sendAppointmentReminders` | Scheduled (every 15 min) | Sends reminder notifications before an appointment starts |

### Why `onFcmTokenAdded` matters

When a user signs out uncleanly (crash, lost connection) and a new user logs in on the same device, the previous account's FCM token can linger in Firestore. Without this function, the previous user would keep receiving pushes on the new user's device. The function uses the Admin SDK, which bypasses Firestore security rules so it can perform cross-user queries that clients cannot.

### Invalid token cleanup

`onNotificationCreated` and `sendAppointmentReminders` both prune FCM tokens that return `messaging/registration-token-not-registered` during delivery — otherwise every notification wastes an FCM call on a dead token.

**On the Spark plan:** `onFcmTokenAdded` does not run. The client attempts the same cross-user query, but Firestore security rules silently block it. Stale tokens may remain in the rare crash/disconnect scenario.

---

## Zoom Integration

Zoom integration is **optional**. If credentials are left empty in `.env`, the app works normally — Zoom meeting links simply aren't created.

With Zoom enabled:
- A 30-minute Zoom meeting is created automatically on appointment approval
- The join link is shown to both the student and the instructor
- On Blaze, expired meetings are ended automatically by `endExpiredZoomMeetings`

Setup: [marketplace.zoom.us](https://marketplace.zoom.us) → create a Server-to-Server OAuth app → paste the credentials into `.env`.

Details → **[SETUP.md §10](SETUP.md#10-zoom-integration-optional)**.

---

## Appointment Business Rules

- **Slot length:** 30 minutes
- **Active appointment limit per student, per instructor:** 2 (configurable by admin)
- **Max approved appointments per slot:** 1 (once filled, no further approvals)
- **Response window:** configurable — defaults to auto-reject 24 hours after the request; the UI shows a graduated near/mid/far indicator
- **Past appointments:** visible for the last 6 months
- **Past-appointment labels in the UI:** **Completed** (approved + past), **Lapsed** (auto-rejected after the response window or never answered), **Rejected**, **Cancelled**.

---

## Localization

- Turkish (default) and English are supported.
- ARB files live under `lib/core/localization/l10n/`.
- The user's language preference is persisted in Firestore and `shared_preferences`.

---

## Security

- Two layers of validation: client-side + Firestore security rules.
- Students can read/write only their own data.
- Instructors can only approve/reject appointments addressed to them.
- Admins have full access.
- Zoom credentials live in `.env` (git-ignored).
- The service account JSON is git-ignored and never committed.

---

## Testing

```bash
# Unit tests
flutter test test/unit/

# All tests
flutter test

# Static analysis
flutter analyze
```

- **Unit tests:** `test/unit/` — validators, date utils, models
- **Repository tests:** `test/repositories/` — use `fake_cloud_firestore` with hand-written datasource fakes (no `mockito`)
- **Widget tests:** `test/widget/`
- **End-to-end:** `integration_test/app_test.dart`

---

## Password Policy

- Minimum 8 characters
- At least 1 uppercase letter
- At least 1 digit

---

## Contributing

Pull requests are welcome. For major changes, please open an issue first to discuss what you'd like to change.

---

## License

MIT License — see [LICENSE](LICENSE) for details.
