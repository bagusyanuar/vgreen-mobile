# Android Platform & Security Rules

- Do not modify Gradle configuration (`build.gradle*`), `AndroidManifest.xml`, or `minSdk`/`targetSdk` in `android/` without a clear requirement.
- When adding a new permission to `AndroidManifest.xml`, verify it is strictly required and document why.
- **Never** hardcode API keys, tokens, or signing credentials in Dart source files or committed configuration files.
