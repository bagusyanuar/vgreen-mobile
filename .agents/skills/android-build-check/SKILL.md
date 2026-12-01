---
name: android-build-check
description: >-
  Verify Android build readiness and run pre-release checks for vgreen_mobile, including
  static analysis, formatting, tests, AndroidManifest/Gradle audit, and APK/AppBundle build.
  Use before building an Android APK/AAB or preparing a release.
---

# Android Build & Release Check

Run a structured verification checklist before building or releasing the Android app.

## Step-by-Step Procedure

### 1. Code Quality & Tests
Run all mandatory checks and confirm zero issues:
```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

### 2. Audit Android Configuration & Security
- Check `pubspec.yaml`:
  - Verify `version` (`versionName+versionCode`) is intentional and no unused dependencies/assets exist.
- Check `android/app/src/main/AndroidManifest.xml`:
  - Verify all `<uses-permission>` entries are strictly required and documented.
  - Verify `android:label` and `applicationId` (in `android/app/build.gradle*`) are accurate.
- Scan `lib/` and `android/` to confirm **no** hardcoded API keys, tokens, or signing passwords are present.

### 3. Check Android Toolchain
Run `flutter doctor` and confirm:
- Android SDK `cmdline-tools` is installed.
- Android SDK licenses are accepted (`flutter doctor --android-licenses`).

### 4. Build Android Artifact
Depending on the goal:
- Debug/QA APK:
  ```bash
  flutter build apk --debug
  ```
- Release APK / Play Store AppBundle:
  ```bash
  flutter build apk --release
  # or
  flutter build appbundle --release
  ```
Report the exact build command output and artifact path.
