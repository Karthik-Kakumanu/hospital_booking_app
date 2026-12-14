# Testing

Automated coverage includes successful appointment creation, duplicate booking rejection for the same doctor/date/time, and cancellation status transition.

Run:

```bash
flutter analyze
flutter test
flutter build apk --release
```

Chrome and Android manual smoke testing still require execution on the target machine. Firebase authentication and Firestore rules require project-level integration testing after configuration.

## Phone OTP manual verification

1. Enable Phone and Email/Password providers in Firebase Authentication.
2. Add the Android package, SHA-1, and SHA-256 listed in the README.
3. Add a fictional phone number and test code in Firebase Console.
4. Run the app on Android or an authorized web domain.
5. Enter the fictional number, verify with the Console-configured test code, confirm dashboard navigation, restart to confirm session restoration, and use Sign out.
6. Verify invalid, expired, quota, billing-disabled, and network error messages.

Fictional numbers do not send SMS. A successful test is only claimed when Firebase returns a valid authenticated user.

## Final local results

- `dart format lib test`: completed; 22 files checked, 0 changed.
- `flutter analyze`: `No issues found!`.
- `flutter test`: all 4 tests passed.
- `flutter build apk --release`: succeeded; `build/app/outputs/flutter-apk/app-release.apk`, 65.6 MB.
- Live Firebase fictional-number OTP verification remains a manual Console/device step because no test number or Firebase Console session was supplied to the workspace.
