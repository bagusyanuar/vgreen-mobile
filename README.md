# vgreen_mobile

Aplikasi mobile (Android) berbasis Flutter untuk **mapping ketersediaan stasiun/titik charging motor dan mobil listrik di Indonesia**.

## Konteks & Tujuan Project

- **Domain**: Pemetaan dan rekapitulasi seluruh data serta lokasi tempat pengisian daya (charging) kendaraan listrik (motor listrik dan mobil listrik) di Indonesia.
- **Target Pengguna**: Petugas survei lapangan (*field surveyor*).
- **Cakupan Monitoring**: Memantau siklus hidup lokasi/fasilitas charging secara menyeluruh, mulai dari tahap **survei/pembangunan (konstruksi)** hingga **operasional dan perawatan (maintenance)**.

## Arsitektur & Tech Stack

- **Target Utama**: Android (`com.vgreen.vgreen_mobile`)
- **Arsitektur**: Feature-First Clean Architecture (`domain`, `data`, `presentation`)
- **Tech Stack**:
  - Dart SDK `^3.14.0` & Flutter
  - `flutter_riverpod` (`^3.5.0`) untuk state management & dependency injection
  - `material_ui` (`^1.1.0`) dengan Material 3 theming (`AppTheme.light` / `AppTheme.dark`)
  - `widgetbook` (`^3.25.0`, dev) untuk preview komponen UI reusable
- **Panduan Pengembangan**: Lihat [AGENTS.md](AGENTS.md) dan aturan detail di `.agents/rules/`.

## Struktur Direktori Utama

```text
lib/
  core/
    config/mock_flags.dart     # Switch mock/real API per fitur
    theme/app_theme.dart       # Brand colors & Material 3 Light/Dark theme
    theme/bento_tokens.dart    # Token spacing & radius untuk Bento Grid
  shared/
    widgets/bento_card.dart    # Komponen reusable BentoCard
  features/                    # Modul fitur (domain, data, presentation)
widgetbook/
  main.dart                    # Entrypoint Widgetbook untuk preview komponen
test/                          # Unit & widget tests (mirror struktur lib/)
.agents/
  rules/                       # Standar arsitektur, UI/UX, keamanan, testing
  skills/                      # Workflow skill (scaffold, testing, git-commit, dll.)
```

## Cara Menjalankan Project

### 1. Prasyarat
- Flutter SDK (kompatibel dengan Dart `^3.14.0`)
- Android SDK / Android Studio (untuk build & run di emulator atau perangkat Android)

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Menjalankan Aplikasi Utama
```bash
flutter run
```
*(Gunakan `-d <device_id>` jika ada lebih dari satu perangkat/emulator yang terhubung.)*

## Preview Komponen Reusable (Widgetbook)

Project ini menggunakan **Widgetbook** untuk melakukan preview dan pengujian visual komponen UI secara terisolasi (misalnya `BentoCard`), lengkap dengan toggle **Light/Dark theme** (`ThemeAddon`) dan **Text Scale** (`TextScaleAddon`).

Entrypoint Widgetbook berada di `widgetbook/main.dart`. Untuk menjalankannya:

```bash
# Jalankan di device/emulator aktif (atau pilih target saat diminta)
flutter run -t widgetbook/main.dart

# Atau langsung targetkan ke browser / desktop (jika tersedia)
flutter run -t widgetbook/main.dart -d chrome
flutter run -t widgetbook/main.dart -d macos
```

## Verifikasi & Quality Checks

Sebelum melakukan commit atau handoff, pastikan seluruh pemeriksaan berikut lolos tanpa error:

```bash
dart format .
flutter analyze
flutter test
```
