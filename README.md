# Gull App — Android Flutter project

This package contains the Gull Flutter application source, a custom app logo, Firebase
security rules, and the one-time admin setup script.

## Included in this version
- Email/password sign-up and login through Firebase Authentication
- Phone-number OTP sign-in (after enabling Phone provider in Firebase)
- Personal weekly timetable stored under each user's own Firestore account
- Add, edit, and delete class entries
- English / Urdu language toggle for the main authentication and navigation flows
- Next-lecture dashboard and today's classes
- Admin-only announcement publishing, protected by Firebase custom claims
- Custom Gull logo asset

## Important: Firebase setup is required
The uploaded project did not contain your Firebase project configuration
(`google-services.json` or the generated `lib/firebase_options.dart`). These are
specific to your Firebase project and cannot safely be invented.

1. Install Flutter SDK and Android Studio on a computer.
2. Extract this ZIP.
3. Create/open your Firebase project at https://console.firebase.google.com/
4. Add an Android app to Firebase. Use the Android application ID from your
   Android project (if you have not created the Android folder yet, run
   `flutter create .` from this project folder first).
5. Download Firebase's `google-services.json` and place it in `android/app/`.
6. Install FlutterFire CLI and run `flutterfire configure` from this project folder.
   This generates `lib/firebase_options.dart` for your Firebase project.
7. In Firebase Authentication, enable Email/Password. Enable Phone only if you
   want OTP login.
8. Create a Cloud Firestore database.
9. Publish `firestore/firestore.rules` in Firebase Console → Firestore → Rules.
10. Run:
    ```bash
    flutter pub get
    flutter run
    ```

## Build an Android APK
After Firebase setup and after the app runs successfully on a connected Android
device or emulator:
```bash
flutter build apk --release
```
The APK will be created at:
`build/app/outputs/flutter-apk/app-release.apk`

## Admin account setup
Admin access is not a button in the app. It is granted securely using the Firebase
Admin SDK from a trusted computer/server.

- Never put `service-account.json` inside the mobile app or upload it to a public
  repository.
- Put the service-account file beside `scripts/set_admin_claim.js` only in a
  trusted local environment.
- Follow the usage shown in that script, then sign out and sign in again.

## Not included yet
Push notifications, a connected generative-AI assistant, and a verified holidays
calendar are not implemented in the supplied source. They need additional Firebase
configuration/backend work and should not be represented as working features yet.

## Build status
This is the completed source package based on the two ZIPs you supplied. It has
not been compiled into an APK in this environment because the Flutter SDK and your
Firebase project configuration are not available here. No installable APK is
included yet.
