# Architecture

The app uses Flutter with Material 3. The patient UI is intentionally thin: `PatientAppScreen` renders state and delegates appointment creation/cancellation to `DemoDataService`. `Appointment` is the single model for the core booking flow.

The demo service is an explicit adapter for evaluation without credentials. The Firebase packages and existing prescription/schedule services remain available for a configured environment. A production follow-up should introduce repository interfaces with Firebase and local implementations behind the same contract.

The booking invariant is: an active appointment is unique by doctor, calendar day and time. The service checks this before adding the appointment. A Firestore implementation must enforce the same invariant with a transaction or a deterministic slot document.

Authentication has two explicit paths. `AuthScreen` uses Firebase email/password APIs or Firebase Phone Auth: Android calls `verifyPhoneNumber` and supports `verificationCompleted`; web calls `signInWithPhoneNumber` and confirms through `ConfirmationResult`. `MediKonnApp` listens to `authStateChanges`, so Firebase-restored sessions enter the patient shell and sign-out calls `FirebaseAuth.signOut`. Demo mode never calls Firebase and is labelled as synthetic in the UI.
