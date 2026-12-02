# Tech Debt

Daftar technical debt yang perlu ditangani sebelum rilis produksi.

## 1. Migrasi Font `google_fonts` ke Asset `.ttf` Lokal

- **Status**: Open
- **Area**: `lib/core/theme/app_theme.dart`, `pubspec.yaml`
- **Konteks**: Saat ini tipografi aplikasi (**Plus Jakarta Sans** untuk display/heading dan **IBM Plex Sans** untuk body/label) masih dimuat secara runtime melalui package `google_fonts`.
- **Risiko**: Di area survei lapangan dengan koneksi internet lemah atau offline, font berpotensi gagal terunduh pada cold start pertama dan fallback ke font sistem.
- **Rencana Perbaikan**:
  1. Unduh file `.ttf` resmi untuk `Plus Jakarta Sans` dan `IBM Plex Sans` ke `assets/fonts/`.
  2. Daftarkan `fonts:` di `pubspec.yaml`.
  3. Ganti `GoogleFonts.*` di `lib/core/theme/app_theme.dart` menjadi `fontFamily` lokal dan hapus dependency `google_fonts` jika tidak lagi dipakai.
