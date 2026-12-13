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
docs/
  api-reference.md             # Kontrak API /api/v1 & changelog backend
  gaps/                        # Catatan gap integrasi per endpoint (README, auth, assignments, schedules, ...)
```

## Cara Menjalankan Project

### 1. Prasyarat
- Flutter SDK (kompatibel dengan Dart `^3.14.0`)
- Android SDK / Android Studio (untuk build & run di emulator atau perangkat Android)

### 2. Install Dependencies & Siapkan Environment API
```bash
make get
# atau: flutter pub get
```

Salin template `.env.example.json` menjadi `.env.dev.json` (file `.env.*.json` otomatis di-ignore Git):
```bash
cp .env.example.json .env.dev.json
```
Contoh isi `.env.dev.json`:
```json
{
  "API_BASE_URL": "https://dev.youseemobileled.com/api/v1"
}
```
*(Untuk backend lokal di mesin yang sama dari emulator Android, gunakan `http://10.0.2.2:8000/api/v1`.)*

### 3. Start ADB & Emulator Android

Jika menggunakan macOS dan `adb` belum masuk ke `PATH`, gunakan path default Android SDK (`~/Library/Android/sdk/platform-tools/adb`):

```bash
# Pastikan ADB server berjalan (atau reset jika koneksi nyangkut)
~/Library/Android/sdk/platform-tools/adb kill-server
~/Library/Android/sdk/platform-tools/adb start-server

# Lihat daftar emulator yang tersedia
flutter emulators

# Jalankan emulator dengan cold boot (-no-snapshot-load) agar state GPU/EGL bersih dan tidak mudah freeze
~/Library/Android/sdk/emulator/emulator -avd Pixel_8_API_35 -no-snapshot-load

# Alternatif launch standar (via quick boot snapshot)
# flutter emulators --launch Pixel_8_API_35
```

Tunggu hingga emulator selesai booting dan masuk ke Home Screen, lalu pastikan perangkat terdeteksi:

```bash
flutter devices
```

### 4. Menjalankan Aplikasi Utama

#### Menggunakan Shortcut `Makefile` (Direkomendasikan)
```bash
# Jalankan app dengan config .env.dev.json
make dev

# Target environment lain
make staging
make prod
```

#### Menjalankan Manual via `flutter run`
```bash
# Direkomendasikan di macOS Android Emulator (pakai Skia agar hot reload tidak freeze di EGL_emulation)
flutter run --dart-define-from-file=.env.dev.json --no-enable-impeller
```
*(Gunakan `flutter run --dart-define-from-file=.env.dev.json` jika di HP fisik. Tambahkan `-d <device_id>`, misalnya `flutter run -d emulator-5554 --dart-define-from-file=.env.dev.json --no-enable-impeller`, jika ada lebih dari satu perangkat/emulator yang terhubung.)*

#### Build Release (APK / AppBundle)
```bash
make build-dev      # APK release dengan .env.dev.json
make build-staging  # APK release dengan .env.staging.json
make build-prod     # AppBundle (.aab) release dengan .env.prod.json
```

#### Kontrol di Terminal `flutter run`:
- **`r`** (huruf kecil) → **Hot Reload** (update perubahan UI cepat tanpa mengulang state dari awal)
- **`R`** (huruf besar / `Shift + R`) → **Hot Restart** (mengulang aplikasi dari `main()`, berguna untuk menguji ulang Splash & Onboarding)
- **`q`** → **Quit** (menghentikan sesi `flutter run`)

### 5. Cara Kill, Restart Emulator & Troubleshooting

Jika emulator hang, koneksi service protocol/DDS menolak koneksi (misalnya setelah menyalakan/mematikan VPN), atau ingin restart bersih:

```bash
# 1. Matikan emulator yang sedang berjalan
~/Library/Android/sdk/platform-tools/adb emu kill

# 2. Reset ADB server
~/Library/Android/sdk/platform-tools/adb kill-server
~/Library/Android/sdk/platform-tools/adb start-server

# 3. Nyalakan ulang emulator (cold boot) lalu jalankan app dengan Skia
~/Library/Android/sdk/emulator/emulator -avd Pixel_8_API_35 -no-snapshot-load
flutter run --no-enable-impeller
```

*(Jika muncul error `DartDevelopmentServiceException` / `Connection refused` ke `127.0.0.1`, pastikan VPN/Proxy tidak memblokir loopback atau coba jalankan sementara dengan `flutter run --no-dds`.)*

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
make check
```
atau jalankan satu per satu:
```bash
dart format .
flutter analyze
flutter test
```
