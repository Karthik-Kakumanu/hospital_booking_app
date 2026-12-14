# MediKonn

MediKonn is a Flutter healthcare appointment application for discovering doctors, selecting an available time, saving appointments, and managing cancellations. It is prepared as a technical-evaluation project for Karthik Kakumanu.

## Current implementation

- Responsive patient home, doctor discovery, search and speciality filters.
- Doctor profile summary and date/time appointment selection.
- Offline demo mode with synthetic healthcare data.
- Session appointment persistence, duplicate-slot prevention, confirmation feedback and cancellation.
- Guarded Firebase initialization so an unavailable project does not create a blank screen.
- Existing Firebase e-prescription PDF and hospital scheduling screens retained for configured environments.
- Firestore rules no longer allow public prescription reads or writes.
- Firebase email/password and phone OTP authentication with Android auto-verification and web reCAPTCHA flow.
- Firebase fictional phone-number testing support without embedding OTP values in source code.

## Run locally

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Launch the app and choose **Continue in offline demo mode**. Demo data is synthetic and held in memory for the current run.

## Firebase fictional phone-number testing

The Firebase Spark plan cannot be assumed to deliver production SMS. For interview testing, configure fictional numbers in Firebase Console under Authentication → Sign-in method → Phone → Phone numbers for testing. Enter the fictional Indian number and its test code in the Firebase Console only. MediKonn never contains or bypasses that code; it calls Firebase `verifyPhoneNumber` on Android and `signInWithPhoneNumber` on web.

Use the fictional number in the app with the `+91` prefix omitted from the field. Firebase confirms the code, then the app opens the patient dashboard. Billing-disabled, provider-disabled, quota, network, invalid-code, and expired-session errors are shown as actionable messages. Fictional numbers are for testing only and do not send SMS.

## Firebase setup

The checked-in `lib/firebase_options.dart` points to the existing Firebase project configuration. To use real authentication, select a Firebase project, enable Email/Password, Firestore and Storage, then regenerate options with FlutterFire CLI. Deploy `firebase.rules` only after review:

```bash
firebase login
firebase use <project-id>
firebase deploy --only firestore:rules
```

No credentials are fabricated by this repository.

### Android Phone Authentication configuration

The current Android application identity is:

- Package name: `com.example.hospital_booking_app`
- Firebase project: `medikonn-pixelkode`
- Debug SHA-1: `DA:78:DC:5C:22:E4:58:A6:95:CB:DB:D0:E2:93:30:AA:A8:4B:66:12`
- Debug SHA-256: `FF:C2:33:6C:3A:2F:D5:A7:0A:D7:22:AC:59:31:69:FF:4F:F5:6C:06:8A:B2:06:90:95:20:60:52:50:C8:1B:65`

In Firebase Console, open Project settings → Your apps → Android app, confirm the package name, and add both fingerprints. Under Authentication → Sign-in method, enable Phone and Email/Password. For web phone auth, add the exact development and production domains under Authentication → Settings → Authorized domains. SMS quota, billing, reCAPTCHA, and region policy must also be enabled as required by Firebase.

The fingerprints above are for the local debug keystore. A release keystore has different fingerprints and must also be registered before distributing a release APK. Generate them with:

```powershell
keytool -list -v -alias <release-alias> -keystore <release-keystore.jks>
```

## Architecture

```mermaid
flowchart LR
  UI[Flutter patient screens] --> DATA[DemoDataService]
  UI --> AUTH[Firebase Authentication]
  AUTH --> FS[(Firestore)]
  FS --> RULES[Ownership and role rules]
  UI --> PDF[Prescription services]
```

See [IMPLEMENTATION.md](IMPLEMENTATION.md), [CHANGELOG.md](CHANGELOG.md), [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), and [docs/TESTING.md](docs/TESTING.md).

## Known limitations

The offline demo is in-memory and does not claim cloud persistence. Firebase fictional numbers do not send real SMS. Real SMS delivery may require billing, quota, region, and project policy configuration. Appointment cloud persistence, role-based administration, backend APIs and production signing require additional implementation and configuration. No production deployment or real patient data is included.

## Screenshots

The repository includes the existing review capture at `flutter_app_screenshot.png`. Runtime screenshots should be refreshed from the configured Android or Chrome session after Firebase test authentication is enabled; no screenshot is presented as proof of live SMS delivery.

## Original implementation vs recent improvements

The original project provided the Flutter/Firebase prototype, prescription services, scheduling screens, assets, and initial appointment concepts. Recent AI-assisted improvements are limited to guarded Firebase startup, the explicit offline demo adapter, the patient discovery/booking flow, appointment validation and tests, phone OTP UI/API integration, security-rule tightening, documentation, and build-readiness cleanup. No commercial deployment or completed backend integration is claimed.

## Submission checklist

```text
[ ] Enable Email/Password and Phone in Firebase Authentication.
[ ] Add Android package name and SHA fingerprints from this README.
[ ] Add a Firebase fictional phone number and test code in the Console.
[ ] Run dart format lib test.
[ ] Run flutter analyze.
[ ] Run flutter test.
[ ] Run flutter build apk --release.
[ ] Verify the generated APK path before submission.
```

## Actual verification results

The final local verification completed on the prepared workspace:

```text
dart format lib test        Formatted 22 files (0 changed)
flutter analyze             No issues found!
flutter test                All tests passed! (4 tests)
flutter build apk --release Built build/app/outputs/flutter-apk/app-release.apk (65.6MB)
```

The APK was built successfully after clearing generated build artifacts to recover disk space. Firebase fictional-number OTP login was not live-tested against a supplied Console test number or physical device in this workspace; the implementation uses the real Firebase APIs and requires the manual Console setup above.

## Developer

Karthik Kakumanu · MediKonn technical-evaluation project
