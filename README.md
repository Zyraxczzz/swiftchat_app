# swiftchat_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Firebase Setup

1. Install FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
2. Configure Firebase for your project:
   ```bash
   flutterfire configure
   ```
   - Select your Firebase project.
   - Add Android, iOS, macOS, Windows, and web apps.
   - Download `google-services.json` for Android and place it in `android/app/`.
   - Download `GoogleService-Info.plist` for iOS/macOS and add it to the Runner targets.
3. Open `lib/firebase_options.dart` and replace placeholder values with your Firebase project settings if the CLI file is not generated automatically.
4. Enable Firebase Authentication using Email/Password in the Firebase console.
5. Create Firestore database in production mode and deploy security rules using `firestore.rules`.

## Run the App

```bash
flutter pub get
flutter run
```
