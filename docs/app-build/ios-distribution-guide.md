# Panduan Build & Distribusi iOS (Aplikasi Internal) — vgreen_mobile

Dokumen ini menjadi acuan teknis dan non-teknis apabila **vgreen_mobile** (yang saat ini berfokus pada target Android) akan di-build dan didistribusikan untuk **iOS** sebagai aplikasi internal perusahaan client.

---

## 1. Kesiapan Teknis Project untuk iOS

Secara arsitektur dan *dependencies*, project ini **memungkinkan (feasible)** untuk di-build ke iOS:

- **Framework & Toolchain:** Dibangun dengan Flutter pada environment macOS (syarat wajib untuk kompilasi iOS via Xcode). Direktori `ios/` sudah tersedia di root repository.
- **Kompatibilitas Dependencies (`pubspec.yaml`):** Seluruh package utama (`flutter_riverpod`, `dio`, `google_fonts`, `lucide_icons_flutter`, `flutter_secure_storage`, `shared_preferences`, `image_picker`, `flutter_image_compress`, `path_provider`, `geolocator`, `material_ui`) mendukung platform iOS.
- **Penyesuaian Teknis yang Perlu Dilakukan Saat Masuk Fase iOS:**
  1. **Izin Perangkat (`ios/Runner/Info.plist`):** Saat ini permission baru dikonfigurasi di `android/app/src/main/AndroidManifest.xml`. Untuk iOS wajib menambahkan deskripsi izin yang jelas agar aplikasi tidak crash atau ditolak Apple Review:
     - `NSCameraUsageDescription` (pengambilan foto kamera via `image_picker`)
     - `NSPhotoLibraryUsageDescription` (jika mengizinkan pemilihan foto dari galeri)
     - `NSLocationWhenInUseUsageDescription` (pengambilan koordinat GPS via `geolocator`)
  2. **Signing & Konfigurasi Xcode:** Penentuan Bundle Identifier, minimum iOS deployment target, serta *Code Signing* menggunakan tim Apple Developer milik client.
  3. **Perilaku Platform Khusus:**
     - `flutter_secure_storage` di iOS menggunakan **Apple Keychain** (data dapat tetap bertahan meski aplikasi di-uninstall—perlu penanganan jika sesi login tidak boleh persisten setelah uninstall).
     - Verifikasi tata letak UI terhadap area *notch*, Dynamic Island, *home indicator* (`SafeArea`), serta perilaku keyboard iOS.

---

## 2. Opsi Distribusi Aplikasi Internal di iOS

Berbeda dengan Android (yang bisa langsung membagikan file `.apk`), Apple **tidak mengizinkan distribusi bebas tanpa Apple Developer Program berbayar** untuk pemakaian produksi/client. Aplikasi internal **tidak wajib tampil di App Store publik**; jalur yang tersedia antara lain:

| Jalur Distribusi | Akun & Biaya | Muncul di Search App Store? | Masa Berlaku App di HP User | Batas Device | Butuh Review Apple? | Catatan Utama |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Unlisted App** *(Rekomendasi utama jika tanpa MDM)* | Apple Developer Program ($99/tahun) | **Tidak** (akses via link khusus) | **Permanen** (tidak expired) | Tidak ada batas 100 device | **Ya** (review standar + form pengajuan Unlisted) | Paling praktis jika client tidak punya MDM. Wajib proteksi login karena link bisa dibuka siapa saja yang memilikinya. |
| **Custom App via Apple Business Manager (ABM)** | Apple Developer ($99/tahun) + ABM (Gratis) | **Tidak** (Private untuk organisasi client) | **Permanen** (tidak expired) | Tidak ada batas 100 device | **Ya** (review App Store Connect) | Paling ideal untuk perusahaan yang sudah menggunakan **MDM** (Intune, Jamf, Mosyle) atau distribusi via *redemption code*. |
| **TestFlight** | Apple Developer Program ($99/tahun) | **Tidak** (via app TestFlight) | **Kedaluwarsa tiap 90 hari** | Internal: 100 user; External: 10.000 user | Build internal: Tidak; External: Review awal | Cocok untuk fase UAT/pilot. Wajib upload build baru minimal setiap 90 hari agar tidak mati. |
| **Ad Hoc** (`.ipa` via Firebase App Distribution / OTA) | Apple Developer Program ($99/tahun) | **Tidak** | **Kedaluwarsa tiap 1 tahun** (ikut masa profile) | **Maks. 100 iPhone/tahun** (wajib daftar UDID) | **Tidak** | Cocok hanya untuk tim kecil (< 100 device tetap) & harus rebuild + install ulang setiap tahun/tambah device baru. |
| **Apple Developer Enterprise Program** | Enterprise ($299/tahun) | **Tidak** | Mengikuti masa sertifikat (perlu pembaruan berkala) | Tidak terbatas | **Tidak** | Syarat approval Apple sangat ketat (umumnya hanya perusahaan besar dengan karyawan ratusan & legalitas lengkap). |

> **Catatan tentang Opsi Gratis:**
> iOS Simulator di Mac dan install langsung lewat kabel USB via Xcode (Free Apple ID) **hanya untuk development internal developer**. Aplikasi yang di-install dengan Free Apple ID akan **expired setiap 7 hari** dan tidak dapat didistribusikan ke user/client.

---

## 3. Pembagian Tanggung Jawab (Client vs Developer)

Agar tidak terjadi kesalahpahaman di kemudian hari terkait biaya, kepemilikan akun, maupun keberlanjutan aplikasi, berikut pembagian tanggung jawab yang perlu disepakati:

### A. Tanggung Jawab Client
1. **Pendaftaran Akun Apple Developer Program ($99/tahun):**
   - Akun didaftarkan dan dibayar **atas nama perusahaan/entitas client** (bukan akun pribadi developer) agar kepemilikan aplikasi dan hak akses jangka panjang sepenuhnya berada di pihak client.
   - **Sangat disarankan mendaftar sebagai *Organization* (Perusahaan)** dibanding *Individual*:
     - Memerlukan legalitas perusahaan & **D-U-N-S Number** (proses verifikasi Apple umumnya memakan waktu beberapa hari hingga ~1–2 minggu).
     - Memungkinkan client mengundang Apple ID developer sebagai anggota tim (*Admin* / *App Manager*) tanpa harus membagikan password Apple ID & OTP 2FA milik client.
     - Memungkinkan penggunaan **Apple Business Manager** jika suatu saat dibutuhkan.
2. **Perpanjangan Tahunan ($99/tahun) & Konsekuensinya:**
   - Biaya $99/tahun merupakan **biaya operasional berkelanjutan** selama aplikasi iOS masih aktif digunakan atau membutuhkan pembaruan.
   - **Apa yang terjadi jika akun tidak diperpanjang:**
     - **Semua jalur:** Tidak dapat mengunggah update, perbaikan bug, atau build baru.
     - **Jika menggunakan Unlisted App / Custom App:** Aplikasi yang *sudah terinstall* di iPhone karyawan tetap berjalan normal, namun **link download dinonaktifkan** (karyawan/HP baru tidak bisa install) dan tidak bisa menerima update.
     - **Jika menggunakan Ad Hoc:** Aplikasi di seluruh HP user akan **berhenti berjalan (crash saat dibuka)** setelah masa berlaku *provisioning profile* habis (maksimal 1 tahun).
     - **Jika menggunakan TestFlight:** Aplikasi di seluruh HP user akan **berhenti berjalan** paling lambat 90 hari setelah build terakhir diunggah.
3. **Akses Tim & Review Apple (Untuk Unlisted / Custom / App Store):**
   - Mengundang Apple ID developer ke App Store Connect.
   - Menyediakan **akun login demo (username & password)** untuk tim App Review Apple serta memastikan environment backend/API yang digunakan akun demo tersebut dapat diakses oleh tim reviewer Apple selama proses review.
   - Mengisi/menyetujui pengajuan formulir **Unlisted App Distribution** (atau menyiapkan akun Apple Business Manager & MDM jika memilih jalur Custom App).

### B. Tanggung Jawab Developer
1. **Konfigurasi Teknis iOS:** Melengkapi `ios/Runner/Info.plist`, Bundle ID, icon/splash iOS, dan *Code Signing* di Xcode menggunakan tim Apple Developer milik client.
2. **Build & Submission:** Menyiapkan build arsip (`.ipa`) melalui macOS/Xcode dan mengunggahnya ke App Store Connect / jalur distribusi yang disepakati.
3. **Verifikasi & QA iOS:** Menguji kompatibilitas UI (*SafeArea*, keyboard, responsivitas) dan fitur native (kamera, kompresi gambar, GPS, penyimpanan aman) di iOS.
4. **Pendampingan App Review:** Membantu menjawab catatan atau revisi teknis jika tim reviewer Apple meminta klarifikasi saat proses *submission*.

---

## 4. Checklist Sebelum Eksekusi Build iOS

- [ ] Client menentukan jalur distribusi yang dipilih (rekomendasi default: **Unlisted App**).
- [ ] Client telah memiliki akun **Apple Developer Program** aktif ($99/tahun, disarankan tipe *Organization*).
- [ ] Apple ID developer sudah di-invite ke App Store Connect dengan akses *App Manager*/*Admin* dan *Certificates, Identifiers & Profiles*.
- [ ] Tersedia akun demo & akses server backend untuk keperluan *App Store Review* Apple.
- [ ] Seluruh permission (`Info.plist`) dan alur fitur kamera/lokasi telah diuji di iOS Simulator/device fisik.
