# Flutter-Development

<p align="center">
  <img src="./assets/images/app_icon_social.png" width="120" alt="social app icon" />
</p>

<h1 align="center">social — Flutter Social Media App</h1>

<p align="center">
  A cross-platform social media application built with <strong>Flutter</strong>, <strong>Dart</strong>, <strong>Firebase</strong>, and <strong>BLoC/Cubit</strong> Clean Architecture (Android, iOS, Web).
</p>

<p align="center">
  <!-- <img src="https://img.shields.io/badge/Android-2E8B57?style=for-the-badge&logo=android&logoColor=white" /> -->
  <img src="https://img.shields.io/badge/Web-%232C2D72?style=for-the-badge&logo=html5&logoColor=white" />
  <img src="https://img.shields.io/badge/iOS-%23232F3E?style=for-the-badge&logo=ios&logoColor=white" />
  <img src="https://img.shields.io/badge/Flutter-3.50+-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-3.5+-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/BLoC%20Pattern-1C1E24?style=for-the-badge&logo=planetscale&logoColor=00C7B7" />
  <img src="https://img.shields.io/badge/License-MIT-1C1E24?style=for-the-badge" />
</p>

---

## Features

- **Authentication:** Email/password login, registration, logout, and session check (`AuthCubit`).
- **Home Feed:** Browse posts, pull/tap to refresh, like posts, comment, delete own posts, and open user profiles.
- **Create Post:** Pick images, crop and compress on mobile (byte-based on web), and upload with captions.
- **Profiles & Social Graph:** View own and other users' profiles, edit bio/avatar, follow/unfollow users, and browse followers/following lists.
- **User Search:** Prefix search across users via Firestore `searchableName` (`SearchUsers` use case).
- **Media Previewer:** Full-screen zoomable image carousel (`PhotoSlider`).
- **Settings & Theming:** Dark/light mode toggle (`ThemeCubit`) and logout confirmation dialog.
- **Offline / Mock Preview Mode:** Run and explore the full UI with in-memory sample users and posts via `--dart-define=MOCK_PREVIEW=true` without configuring Firebase.

---

## Screenshots

<p align="center">
  <img src="./_archive/screenshots/screen_login_dark.png" width="180" />
  <img src="./_archive/screenshots/screen_home_1_dark.png" width="180" />
  <img src="./_archive/screenshots/screen_home_2_light.png" width="180" />
  <img src="./_archive/screenshots/screen_profile_dark.png" width="180" />
</p>

---

## Architecture

Feature-first **Clean Architecture** using **BLoC/Cubit** for state management and **GetIt** for dependency injection:

```text
lib/
├── main.dart                  # Entry point (Firebase optional in MOCK_PREVIEW, Hive, GetIt)
└── src/
    ├── app.dart               # MultiBlocProvider, MaterialApp, AuthCubit routing
    ├── core/
    │   ├── configs/           # Firebase placeholder & mock_preview_repositories.dart
    │   ├── constants/         # Assets, colors, dimensions, strings, styles, storage paths
    │   ├── dependency_injection/  # GetIt service locator
    │   ├── services/storage/  # Hive local storage wrapper
    │   ├── themes/            # Dark/light themes & ThemeCubit
    │   ├── utils/             # Logger, date/time, platform, text helpers
    │   └── validations/       # Input validators & limits
    ├── features/
    │   ├── auth/              # data / domain / presentation
    │   ├── home/
    │   ├── post/
    │   ├── previewer/
    │   ├── profile/
    │   ├── search/
    │   ├── settings/
    │   └── storage/
    └── shared/
        ├── entities/result/   # Result<T> & typed ErrorWrapper
        ├── handlers/          # Global LoadingCubit & ErrorAlertCubit
        └── widgets/           # Custom bottom nav bar, post/comment/user tiles, scaffolds
```

### Firebase Data Paths

- **Firestore collections:** `users`, `posts` (likes and comments embedded on post documents)
- **Firebase Storage folders:** `profile_images`, `post_images`
- **Hive box:** `lyxaAppBox`

---

## Getting Started

### Prerequisites

- Flutter SDK `3.50+` (Dart `3.5+`)
- Android SDK (`minSdk 24`, `targetSdk 34`, `compileSdk` auto-raised to `36+` for plugin subprojects)
- Java `25` compatible toolchain (configured for Gradle `9.5.0`, AGP `9.3.1`, Kotlin `2.4.20`)

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Run in Offline / Mock Preview Mode (No Firebase Required)

Because `lib/src/core/configs/firebase_options.dart` is gitignored, create a minimal placeholder file first if you haven't run `flutterfire configure`:

```dart
// lib/src/core/configs/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      throw UnsupportedError('Run `flutterfire configure` or use MOCK_PREVIEW=true.');
}
```

Then launch the app with mock data:

```bash
flutter run --dart-define=MOCK_PREVIEW=true
```

- Opens signed in as a mock user (**Aarav Mehta**).
- Use **Settings → Logout** to view Login/Register screens; signing in with any email/password re-enters the mock session.

### 3. Run with Your Own Firebase Project

1. Run `flutterfire configure` to generate `lib/src/core/configs/firebase_options.dart`.
2. Place `google-services.json` inside `android/app/` (the Google Services Gradle plugin activates automatically when this file is present).
3. Enable **Authentication** (Email/Password), **Cloud Firestore**, and **Firebase Storage** in your Firebase console.
4. Run:

```bash
flutter run
```

---

## Recent Updates

- **Rebranded app to `social`** across Android (`AndroidManifest.xml`), iOS (`Info.plist`), Web (`index.html`, `manifest.json`), and in-app strings (`AppStrings`, `MaterialApp.title`).
- **New app icon** generated and applied across Android mipmap densities (`ic_launcher`, `round_launcher`, adaptive foreground/background, monochrome silhouette), Web icons/favicon, and saved at `assets/images/app_icon_social.png`.
- **Added opt-in offline/mock preview mode** (`--dart-define=MOCK_PREVIEW=true`) with in-memory repositories for all 6 repository contracts.
- **Upgraded Android build toolchain** for Flutter `3.50.1` / Java `25` (Gradle `9.5.0`, AGP `9.3.1`, Kotlin `2.4.20`, Google Services `4.4.2`), conditional `google-services.json` plugin activation, and an AGP 9 `finalizeDsl` `compileSdk` floor of `36` for plugin libraries.

---

## License

Licensed under the [MIT License](./LICENSE).

*Originally based on [NovaLogics/lyxa-live-flutter-app](https://github.com/NovaLogics/lyxa-live-flutter-app).*
