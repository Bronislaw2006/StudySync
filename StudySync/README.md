# StudySync

StudySync is a cross-platform study management application built with Flutter. The current repository contains a working frontend app and a placeholder `backend/` directory for future server-side services.

The app is organized around common study workflows such as notes, flashcards, tests, groups, notifications, theming, and dashboard analytics.

## Project Status

- `frontend/studysync_app`: active Flutter application
- `backend/`: currently empty placeholder for future backend services

## Tech Stack

### Frontend

- Flutter
- Dart
- Provider for state management
- Material 3 UI
- Google Fonts
- Flutter Animate
- Shimmer
- FL Chart

### Local Persistence and Device Integration

- SharedPreferences for local app/session storage
- File Picker for attaching files
- Open File for opening saved files
- Path Provider for filesystem access
- CSV package for test/result import-export
- UUID for ID generation

### Cloud / Backend Services in App

- Firebase Core
- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- FlutterFire configuration

## Current Functional Areas

- Authentication with local signup/login flow
- Dashboard and navigation
- Notes management
- Flashcards
- Group management
- Test creation and test history
- Notifications
- Theme switching
- CSV-based test/result workflows

## Repository Structure

```text
StudySync/
|-- backend/                    # Reserved for future backend services
`-- frontend/
    `-- studysync_app/          # Main Flutter application
        |-- lib/
        |   |-- core/           # App bootstrap, auth, theme, providers, shared widgets
        |   |-- features/       # Feature modules such as auth, notes, groups, tests
        |   |-- models/         # Data models
        |   `-- services/       # Local repositories and Firebase service layer
        |-- android/
        |-- ios/
        |-- macos/
        |-- web/
        |-- windows/
        `-- test/
```

## Prerequisites

Install the following before running the project:

- Flutter SDK
- Dart SDK (usually bundled with Flutter)
- Android Studio or VS Code with Flutter/Dart extensions
- A device or emulator:
  - Android emulator or physical Android device
  - Chrome for web
  - Windows desktop support if running on Windows

Verify your environment:

```bash
flutter doctor
```

## How To Run The Project

From the repository root:

```bash
cd frontend/studysync_app
flutter pub get
flutter run
```

### Run on a specific platform

Android:

```bash
flutter run -d android
```

Chrome:

```bash
flutter run -d chrome
```

Windows:

```bash
flutter run -d windows
```

If you are unsure which targets are available:

```bash
flutter devices
```

## Build Commands

Web:

```bash
flutter build web
```

Android APK:

```bash
flutter build apk
```

Windows desktop:

```bash
flutter build windows
```

## Testing and Analysis

Run widget tests:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

## Firebase Notes

Firebase is already wired into the Flutter app through:

- `lib/firebase_options.dart`
- `android/app/google-services.json`

Important notes:

- Android is configured with a Firebase config file in the repo.
- `firebase_options.dart` includes Android, iOS, macOS, web, and Windows options.
- Linux Firebase configuration is not set up in the current app.
- The iOS/macOS plist files are not present in this repository, so extra platform setup may still be required before those targets work fully with Firebase.

## Data Storage Behavior

The current app uses a mixed storage model:

- Local app data such as user sessions and several study features are stored with `SharedPreferences`.
- A Firebase service layer exists for authentication, Firestore collections, storage, and CSV export workflows.

In practice, this means basic local flows can work without a separate backend service, while Firebase-backed functionality is available in the codebase for cloud integration.

## First Run Behavior

- In debug mode, the app seeds demo content for notes, flashcards, groups, tests, and results.
- Authentication in the current UI uses a local signup/login flow.
- Users can create an account directly from the login screen.

## Recommended Development Flow

```bash
cd frontend/studysync_app
flutter pub get
flutter analyze
flutter test
flutter run
```

## Known Limitations

- The `backend/` directory is currently empty.
- Platform support is strongest for Android, web, and Windows based on the files present in the repo.
- Firebase platform setup is incomplete for some targets.
- Some features are currently implemented with local persistence rather than a full backend.

## Troubleshooting

If dependencies fail:

```bash
flutter clean
flutter pub get
```

If Flutter does not detect your device:

```bash
flutter doctor
flutter devices
```

If Firebase issues appear on a new machine, re-run FlutterFire configuration and restore any missing platform config files.

## Suggested Next Steps

- Add a real backend service inside `backend/`
- Standardize whether each feature is local-only or Firebase-backed
- Add environment/setup documentation for iOS and macOS Firebase support
- Expand automated tests

