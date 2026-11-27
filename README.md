# StudySync (`Mini-Project`)

**StudySync** is a cross-platform educational productivity and study management suite built with **Flutter**, **Dart**, **Provider**, and **Firebase**. It combines role-based learning workspaces (**Student**, **Teacher**, and **Admin**) with notes & file organization, flashcards, timed & adaptive quizzes, CSV test import/export, study groups, Pomodoro focus timers, and progress analytics.

---

## Architecture & Key Capabilities

StudySync uses a **hybrid local-first + cloud-sync architecture**:
- **Local Persistence (`SharedPreferences`):** Enables offline-first operation, instant startup, and debug-mode demo data seeding (`DemoSeed`) without requiring an active backend.
- **Cloud Integration (`FirebaseService`):** Optionally syncs users, tests, test results, flashcards, notes, and study groups with **Firebase Authentication**, **Cloud Firestore** (with bounded `.limit(50)` queries and 3-second timeouts), and **Firebase Storage**.

### Core Functional Modules

| Module | Location | Capabilities |
| --- | --- | --- |
| **Authentication & Roles** | `lib/core/auth/` & `lib/features/auth/` | Local & Firebase login/signup supporting `Student`, `Teacher`, and `Admin` roles (`admin` / `admin123` built-in admin credentials) |
| **Dashboard & Pomodoro** | `lib/features/dashboard/` | Role-aware KPIs, quick actions, group announcements feed, Pomodoro focus timer, and adaptive mobile/desktop navigation |
| **Notes & Materials** | `lib/features/notes/` | Folder organization, text notes, and PDF/image file attachments with cross-platform file viewer/picker |
| **Flashcards** | `lib/features/flashcards/` | Create, edit, review, and persist study flashcards |
| **Tests & Adaptive Engine** | `lib/features/tests/` | Manual test creation, CSV bulk question import (`CsvTestParser`), standard timed runner, and difficulty-adaptive test runner (`easy`/`medium`/`hard`) |
| **Study Groups** | `lib/features/groups/` | Teacher-managed groups with 6-character join codes, student rosters, announcements, shared materials, and group tests |
| **Analytics & Reports** | `lib/features/dashboard/progress_screen.dart` | Visual performance charts (`fl_chart`) and CSV test result export |
| **Theme Engine** | `lib/core/theme/` & `lib/features/settings/` | Light/Dark mode, role-tailored color palettes, and custom animated backgrounds (`AppBackground`) |

---

## Project Structure

```text
Mini-Project/
├── build.bat                                 # Portable Windows debug APK build script
├── .gitignore                                # IDE, build, and log exclusions
├── README.md                                 # Root project documentation
└── StudySync/
    ├── README.md                             # Application notes & status
    └── frontend/
        └── studysync_app/                    # Active Flutter application
            ├── lib/
            │   ├── main.dart                 # Firebase init, demo seeding, app entrypoint
            │   ├── app.dart                  # MultiProvider setup & Material 3 theme builder
            │   ├── firebase_options.dart     # FlutterFire platform configuration
            │   ├── core/                     # Auth, theme, responsive helpers, providers, widgets
            │   ├── features/                 # Feature screens (auth, dashboard, notes, flashcards, tests, groups, settings)
            │   ├── models/                   # Domain models (Test, Result, Flashcard, Group, Note)
            │   └── services/                 # Repositories (local + Firebase sync) & CSV parser
            ├── test/
            │   ├── auth_controller_test.dart # Unit tests for signup, login, roles, admin access
            │   ├── repositories_test.dart    # Unit tests for groups, tests, results, dashboard stats
            │   └── widget_test.dart          # App smoke widget test
            ├── android/                      # Android Gradle config (R8 minification enabled in release)
            ├── ios/                          # iOS runner scaffold
            ├── web/                          # Web target entry & PWA manifest
            ├── windows/                      # Windows desktop runner
            ├── linux/                        # Linux desktop runner
            ├── macos/                        # macOS desktop runner
            ├── firebase.json                 # Firebase CLI & Firestore config
            ├── firestore.rules               # Firestore security rules
            ├── firestore.indexes.json        # Firestore composite indexes
            └── pubspec.yaml                  # Dart & Flutter package dependencies
```

---

## Prerequisites

- **Flutter SDK** (Dart SDK `^3.10.8` per `pubspec.yaml`)
- **IDE:** Android Studio or VS Code with Flutter & Dart extensions
- **Target Runtime (at least one):**
  - Android Emulator or physical Android device (with USB debugging)
  - Google Chrome (Web target)
  - Windows Desktop toolchain (Visual Studio C++ workload)

Verify your environment before running:

```bash
flutter doctor
```

---

## Getting Started

1. **Navigate to the Flutter app directory:**

   ```bash
   cd StudySync/frontend/studysync_app
   ```

2. **Install dependencies:**

   ```bash
   flutter pub get
   ```

3. **Check available target devices:**

   ```bash
   flutter devices
   ```

4. **Run the application:**

   ```bash
   # Auto-select connected device or browser
   flutter run

   # Or target a specific platform:
   flutter run -d chrome
   flutter run -d windows
   flutter run -d android
   ```

### First-Run Behavior & Demo Credentials

- In **debug mode** (when Firebase is not active/available), `DemoSeed.ensureSeeded()` automatically populates sample notes, flashcards, a demo group (`joinCode: DEMO01`), a demo quiz, and sample score history.
- **Built-in Admin Login:** `admin` / `admin123` (defined in `AuthController`).
- **Student / Teacher Accounts:** Can be created directly from the login screen via **Sign up** (`Student` or `Teacher` role).

---

## Building for Production

| Platform | Command |
| --- | --- |
| **Android Debug APK (Windows batch helper)** | Run `build.bat` from `Mini-Project/` |
| **Android Release APK** | `cd StudySync/frontend/studysync_app && flutter build apk --release` |
| **Web** | `cd StudySync/frontend/studysync_app && flutter build web` |
| **Windows Desktop** | `cd StudySync/frontend/studysync_app && flutter build windows` |

> **Android Release Signing Note:** `android/app/build.gradle.kts` enables R8 code shrinking (`isMinifyEnabled = true`, `isShrinkResources = true`) and currently falls back to debug signing keys. Configure a release keystore in `signingConfigs` before publishing to the Play Store.

---

## Testing & Static Analysis

Run all commands from `StudySync/frontend/studysync_app`:

```bash
# Static analyzer (lints & type checks)
flutter analyze

# Unit and widget test suite
flutter test
```

---

## Firebase Configuration & Security Notes

- `lib/firebase_options.dart` provides FlutterFire options for **Android**, **iOS**, **macOS**, **Web**, and **Windows**.
- `android/app/google-services.json` is included for Android builds; iOS/macOS (`GoogleService-Info.plist`) and Linux Firebase configs are not included in this repository—run `flutterfire configure` if targeting those platforms.
- **Firestore Rules Warning:** `firestore.rules` contains a time-bounded development rule (`allow read, write: if request.time < timestamp.date(2026, 5, 19);`). Replace this with authenticated, role-based Firestore security rules before production deployment.
- **Query Bounds:** All collection reads in `FirebaseService` use `defaultQueryLimit = 50` to prevent unbounded reads.

---

## Troubleshooting

- **Gradle build fails with Java / Gradle incompatibility (e.g., Java 25 vs Gradle 8.14):**
  Point Flutter to a compatible JDK (such as JDK 17 or JDK 21):
  ```bash
  flutter config --jdk-dir="C:\Program Files\Java\jdk-21"
  ```
- **Corrupted Gradle transform cache (`Could not read workspace metadata ... metadata.bin`):**
  Stop Gradle daemons and clear the Gradle transforms cache for that version (e.g., `8.14`):
  ```powershell
  cd StudySync\frontend\studysync_app\android
  .\gradlew.bat --stop
  Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle\caches\8.14\transforms"
  ```
- **Dependency or build cache errors:**
  ```bash
  cd StudySync/frontend/studysync_app
  flutter clean
  flutter pub get
  ```
- **Firebase initialization fails offline / on unsupported desktop platforms:**
  `main.dart` catches Firebase startup exceptions gracefully and falls back to `SharedPreferences` local storage so core features remain usable offline.
- **No devices detected:**
  Run `flutter doctor` and `flutter devices` to verify Android SDK / Chrome / Visual Studio Desktop setup.

