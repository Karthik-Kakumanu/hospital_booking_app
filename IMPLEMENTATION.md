# Implementation notes

## Original issues found

- The entry point initialized Firebase unconditionally and opened a website-style screen.
- Appointment confirmation only changed a local boolean; it did not save a booking.
- Doctor data and slots were embedded in the screen instead of a data service.
- Firestore rules contained duplicate prescription matches, including public reads.
- A JDK distribution was present inside `lib/models`, which is not source code.

## Improvements implemented

- Added guarded Firebase startup and an explicit offline demo entry point.
- Added `DemoDataService` and `Appointment` model with session persistence, duplicate prevention and cancellation.
- Added a responsive patient experience covering home, search/filter, booking, appointments and profile.
- Added automated tests for booking, cancellation and duplicate prevention.
- Tightened prescription Firestore ownership rules.
- Added Firebase phone OTP authentication with Android auto-verification, web confirmation, resend countdown, and Firebase error handling.
- Added Firebase auth-state restoration and secure sign-out.
- Added fictional-number and Spark-plan limitations to the submission documentation.

## Original work and recent AI-assisted work

The original implementation supplied the Flutter project structure, Firebase configuration, prescription PDF services, schedule management, assets, and prototype healthcare screens. Recent AI-assisted changes are identified in the changelog and consist of restoration, validation, documentation, the isolated demo adapter, patient booking flow, and phone OTP integration. No production deployment or backend completion is claimed.

## Manual configuration

Configure Firebase Authentication, Firestore and Storage for real accounts. The application must not be presented as production-ready until those services and authorization rules are validated against the intended project.

For Spark-plan testing, configure fictional phone numbers in Firebase Console. OTP test values remain in Firebase Console and are never stored in this application.
