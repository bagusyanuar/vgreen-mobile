# AGENTS.md — vgreen_mobile

Primary development guide for the **vgreen_mobile** Flutter project (primary target: **Android**).

## 1. Project Overview
- **Package**: `vgreen_mobile`
- **Primary Target**: Android mobile
- **Architecture**: Feature-First Clean Architecture (`domain`, `data`, `presentation`)
- **Tech Stack**: Flutter (Dart `^3.14.0`), `flutter_riverpod` (state management & DI), Material Design (`material_ui`), standard lints via `flutter_lints` (`analysis_options.yaml`).

## 2. Mandatory Verification Commands
Before considering any change complete, ensure the following commands pass cleanly:
- **Static analysis**: `flutter analyze` (must report `No issues found!`; avoid `// ignore:` without a clear justification)
- **Formatting**: `dart format .`
- **Testing**: `flutter test`
- **Dependencies** (whenever `pubspec.yaml` changes): `flutter pub get`

## 3. Modular Rules (`.agents/rules/`)
Detailed domain rules are split into `.agents/rules/`:
- `dart-flutter-standards.md` — Clean Architecture layers, Riverpod state management/DI, `lib/` structure, naming, widget best practices, lifecycle, async safety, and null safety.
- `android-ui-ux.md` — Overflow prevention, Material 3 theming, async UI states, and Android ergonomics.
- `visual-craft-anti-slop.md` — Visual variety, Bento composition, `CustomPainter` craft, semantic EV accents, and anti-AI-slop standards.
- `android-platform-security.md` — `android/` configuration, permissions, and credential security.
- `testing-and-dependencies.md` — Unit/widget testing standards, dependency management, and assets.
