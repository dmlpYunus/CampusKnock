# CampusKnock — Setup Guide

> Read this in: **English** · [Türkçe](SETUP.tr.md)

This document walks a new developer through every step needed to get the project running from a fresh clone.

---

## Spark or Blaze?

| Capability | Spark (Free) | Blaze (Paid) |
|---|---|---|
| Manual appointment approve/reject | ✅ | ✅ |
| Push notifications (mobile) | ✅ (FCM HTTP v1 from the app) | ✅ (Cloud Functions — more secure) |
| Scheduled reminder notifications | ❌ | ✅ (Cloud Functions) |
| Auto-reject past-deadline appointments | ❌ | ✅ |
| Auto-end expired Zoom meetings | ❌ | ✅ |
| Cloud Functions | ❌ | ✅ |

You can start on Spark and upgrade to Blaze later. Steps are labelled for both plans.

---

## Git-Ignored Files

These files are **not** stored in the repo — each developer creates them locally:

| File | How it is generated |
|---|---|
| `lib/firebase_options.dart` | `flutterfire configure` |
| `android/app/google-services.json` | `flutterfire configure` |
| `ios/Runner/GoogleService-Info.plist` | `flutterfire configure` |
| `.env` | `cp .env.example .env` |
| `functions/.env` | `cp functions/.env.example functions/.env` |
| `assets/service_account.json` | Firebase Console → Service Accounts → Generate key (see §9) |
| `web/firebase-messaging-sw.js` | `cp web/firebase-messaging-sw.example.js web/firebase-messaging-sw.js` (see §3) |

---

## 1. Prerequisites

- Flutter SDK (≥ 3.8.0)
- Firebase CLI: `npm install -g firebase-tools`
- FlutterFire CLI: `dart pub global activate flutterfire_cli`
- Node.js 22+ **(Blaze plan only — required for Cloud Functions)**

---

## 2. Create a Firebase Project

1. [Firebase Console](https://console.firebase.google.com) → **Add project** → enter a project name (e.g. `campusknock`).
2. **Authentication** → Sign-in method → **Email/Password** → Enable.
3. **Firestore Database** → Create database → **Production mode** → choose a region (e.g. `eur3`).
4. **Project Settings** → **Your apps**: register the Android, iOS, and Web apps.

> **Blaze only:** Firebase Console → bottom-left → **Upgrade to Blaze** → add billing details (required even if you stay within the free quota).

---

## 3. Configure FlutterFire

Run these in the project root:

```bash
firebase login
flutterfire configure
```

This generates:
- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

### Web push service worker

`flutterfire configure` does **not** generate the FCM web service worker. Create it from the template and copy the `web` config values from `lib/firebase_options.dart`:

```bash
cp web/firebase-messaging-sw.example.js web/firebase-messaging-sw.js
```

Then open `web/firebase-messaging-sw.js` and replace the `YOUR_*` placeholders with the values from the `web` entry in `lib/firebase_options.dart` (apiKey, appId, messagingSenderId, projectId, authDomain, storageBucket).

> Skip this step if you don't run the web build. The mobile app works without it; only browser background push notifications need it.

---

## 4. Environment File

Copy the template:

```bash
cp .env.example .env
```

### Minimum `.env` for Spark:

```env
ENABLE_CLOUD_FUNCTIONS=false
FCM_VAPID_KEY=
ZOOM_ACCOUNT_ID=
ZOOM_CLIENT_ID=
ZOOM_CLIENT_SECRET=
```

### Full `.env` for Blaze:

```env
ENABLE_CLOUD_FUNCTIONS=true
FCM_VAPID_KEY=<Firebase Console → Project Settings → Cloud Messaging → Web Push certificates → Key pair>
ZOOM_ACCOUNT_ID=         # Optional — see §10
ZOOM_CLIENT_ID=          # Optional
ZOOM_CLIENT_SECRET=      # Optional
```

To generate `FCM_VAPID_KEY`: Firebase Console → Project Settings → Cloud Messaging → Web Push certificates → **Generate key pair** → copy the value.

---

## 5. Deploy Firestore Rules & Indexes

With `firebase login` already done in §3, deploy the rules and indexes:

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

Without this step, security rules are not active and multi-field queries fail with an index error.

---

## 6. Install Dependencies

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

---

## 7. First Run — Admin & Seed Data

On first launch the database is empty. You need an admin account to configure the system.

---

**Step 1 — Create an account**
Run the app and register through the Sign Up screen (email + password).

**Step 2 — Promote the user to admin via Firestore**
[Firebase Console](https://console.firebase.google.com) → Firestore → `users` collection → open the newly created document → change `role` to `admin`:

```
users/{uid}
  role: "admin"          ← change this
  isActive: true
  firstName: "..."
  ...
```

Logging in with that account now opens the Admin shell.

**Step 3 — Add seed data**
As admin, create entries in this order:

1. **Departments** *(first — required for student registration)*
   Admin → Settings → Departments → New Department
2. **Rejection reasons** *(required so instructors can reject appointments)*
   Admin → Settings → Rejection Reasons → “+”
3. **Instructors**
   Admin → Instructors → “+”

Each of these screens also supports CSV bulk import. Sample files live in `assets/seed/`:

| File | Contents |
|---|---|
| `assets/seed/departments.csv` | 10 sample departments |
| `assets/seed/rejection_reasons.csv` | 4 rejection + 2 cancellation reasons |
| `assets/seed/instructors.csv` | 10 sample instructors (password: `A1234567`) |

> **Chrome is recommended for CSV import.**
> Running with `flutter run -d chrome` lets the file picker reach the project directory directly. For emulators or physical devices, the CSV files must exist on that device.

> Without departments the department dropdown on the sign-up screen is empty and registration fails.
> Without rejection reasons, instructors cannot reject appointments.

---

### If You Forget the Admin Password

Two options:
1. Firebase Console → Authentication → find the user → reset password.
2. Register a new account and repeat the manual role promotion above.

---

## 8. Instructor & Department CSV Import

Once logged in as admin you can bulk-add records via CSV.

### Instructor CSV

**Admin → Instructors → Bulk Import (upload icon)**

```
firstName,lastName,email,password,title,departmentId
Ahmet,Yılmaz,ahmet.yilmaz@campusknock.com,A1234567,Dr.,dept_computer_engineering
Fatma,Kaya,fatma.kaya@campusknock.com,A1234567,Prof. Dr.,dept_electrical_engineering
```

- `departmentId`: the Firestore document ID in the `departments` collection.
- Password policy: at least 8 characters, 1 uppercase letter, 1 digit.
- The import screen flags invalid rows in red; only valid rows are written.

### Department CSV

**Admin → Settings → Departments → CSV Import**

```
id,name_tr,name_en
dept_computer_engineering,Bilgisayar Mühendisliği,Computer Engineering
dept_mathematics,Matematik,Mathematics
```

- `id`: used as the Firestore document ID — must be unique.
- `name_tr` and `name_en`: Turkish and English names.

---

## 9. Cloud Functions (Blaze Plan Only)

> **How push notifications work**
> - **Spark:** the app calls **FCM HTTP v1 API** directly on every new notification. Requires service account credentials (below).
> - **Blaze:** the `onNotificationCreated` Cloud Function watches Firestore and sends push server-side. No service account file needed, and the delivery path is more secure and observable — use Blaze if you have the option.

### ENABLE_CLOUD_FUNCTIONS=false (Spark)

| Feature | Status |
|---|---|
| Manual appointment approve/reject | ✅ Works |
| In-app notifications (bell icon) | ✅ Works |
| Push notifications (mobile) | ✅ Works with the service account setup below |
| Auto-reject past-deadline appointments | ❌ Disabled |
| Auto-end expired Zoom meetings | ❌ Disabled |

#### Service Account Setup (Spark — for push notifications)

**1. Generate a service account key**

Firebase Console → **Project Settings** → **Service accounts** tab → **Generate new private key** → download the JSON.

**2. Add the file to the project**

Save the downloaded JSON as `assets/service_account.json`. See `assets/service_account.example.json` for the expected structure.

> The file contains a private key. The project's `.gitignore` already excludes it — keep it that way.

Without this file the app still runs; push notifications are the only thing that silently stops working.

#### iOS Push Notifications — APNs Setup

To receive push notifications on iOS you must upload an APNs Authentication Key to Firebase.

**Create an APNs Authentication Key:**

1. [Apple Developer](https://developer.apple.com) → **Certificates, Identifiers & Profiles** → **Keys**.
2. **+** → enter a Key Name → tick **Apple Push Notifications service (APNs)** → **Continue** → **Register** → download the **.p8** file.

**Upload it to Firebase:**

Firebase Console → **Project Settings** → **Cloud Messaging** → **Apple app configuration** → **Upload** → pick the `.p8` → enter the Key ID and Team ID → **Upload**.

> If you don't have an Apple Developer account, skip this step. The app still works; iOS devices just won't receive push notifications.

### ENABLE_CLOUD_FUNCTIONS=true (Blaze)

First create `functions/.env`:

```bash
cp functions/.env.example functions/.env
```

Then deploy Functions:

```bash
cd functions
npm install
npm run build
npm run deploy
```

The six deployed functions:

| Function | Trigger | What it does |
|---|---|---|
| `onNotificationCreated` | Firestore: `notifications/{id}` create | Sends FCM push + prunes invalid tokens |
| `onFcmTokenAdded` | Firestore: `users/{uid}` update | Removes a newly added FCM token from any other user still holding it |
| `onDepartmentDeleted` | Firestore: `departments/{id}` delete | Nullifies `departmentId` on instructors/students referencing the deleted department |
| `expireUnansweredAppointments` | Scheduled, every 15 min | Auto-rejects pending appointments past their response deadline |
| `endExpiredZoomMeetings` | Scheduled, every 5 min | Ends/deletes Zoom meetings whose slot has passed |
| `sendAppointmentReminders` | Scheduled, every 15 min | Sends reminder notifications before appointments |

---

## 10. Zoom Integration (Optional)

If you leave the Zoom credentials in `.env` **empty**, the app works as normal — only Zoom meeting links aren't produced.

### Without Zoom

- Appointments can still be approved/rejected.
- Notifications are still sent (Blaze).
- The appointment detail screen does not display a Zoom link.

### With Zoom

- Approving an appointment creates a Zoom meeting automatically.
- Both the student and the instructor see the join link in the appointment detail screen.
- After the meeting window passes, a Cloud Function ends it automatically (*Blaze only*).

### Obtaining Zoom Server-to-Server OAuth Credentials

1. [marketplace.zoom.us](https://marketplace.zoom.us) → **Develop** → **Build App** → **Server-to-Server OAuth**.
2. Create the app → copy the **Account ID**, **Client ID**, and **Client Secret** → paste them into `.env`.
3. Required scopes: `meeting:write:admin`, `meeting:delete:admin`.

For Blaze, also copy those three values into `functions/.env` so `endExpiredZoomMeetings` can call the Zoom API.

---

## 11. Run the App

```bash
flutter run
```

Tests:

```bash
flutter test test/unit/
flutter analyze
```

---

## Summary — Spark

```
1.  git clone + flutter pub get + dart run build_runner build
2.  Firebase Console: create project, enable Auth + Firestore
3.  firebase login && flutterfire configure
4.  firebase deploy --only firestore:rules,firestore:indexes
5.  cp .env.example .env           → fill in values
6.  Firebase Console → Service Accounts → Generate key → save as assets/service_account.json
7.  (iOS) Create APNs key → Firebase Console → Cloud Messaging → Apple app configuration → upload
8.  (Web only) cp web/firebase-messaging-sw.example.js web/firebase-messaging-sw.js → fill in web config from firebase_options.dart
9.  flutter run                    → register the first account via Sign Up
10. Firestore: set role = "admin"  on that user
11. Admin panel: add departments, rejection reasons, instructors
12. Register a student account and test the full flow
```

## Summary — Blaze

```
1-4. Same as Spark
5.   Firebase Console → Upgrade to Blaze
6.   cp .env.example .env          → fill in values, set ENABLE_CLOUD_FUNCTIONS=true, FCM_VAPID_KEY=<key>
7.   cp functions/.env.example functions/.env   → fill in values (needed for Zoom)
8.   cd functions && npm install && npm run build && npm run deploy
9.   (iOS) Create APNs key → Firebase Console → Cloud Messaging → Apple app configuration → upload
10.  (Web only) cp web/firebase-messaging-sw.example.js web/firebase-messaging-sw.js → fill in web config from firebase_options.dart
11.  flutter run                   → register the first account via Sign Up
12.  Firestore: set role = "admin" on that user
13.  Admin panel: add departments, rejection reasons, instructors
14.  Register a student account and test the full flow
15.  Optional: fill in ZOOM_* values in both `.env` (root, used by the app) and `functions/.env` (used by `endExpiredZoomMeetings`)
```
