# API Integration Gaps (`vgreen_mobile` vs `/api/v1`)

> **Rujukan Kontrak**: [`docs/api-reference.md`](./api-reference.md) (update BE `2026-12-11`)  
> **Prinsip Kerja**: **ACL-First** — perbedaan bentuk JSON / penamaan key diselesaikan di `data/models/` (DTO) + `data/mappers/` (ACL) + `data/datasources/`. Layer `presentation/` dan `domain/` yang sudah fix **tidak disentuh** sebelum gap fungsionalnya dicatat dan disetujui di dokumen ini.

---

## Ringkasan Status Audit

| Fitur / Modul | Status Audit | Catatan Singkat |
| --- | --- | --- |
| **Auth & Sesi** (`/auth/*`) | Audited (2026-12-13) | Gap ada di FE (DTO/Mapper, `GET /auth/me`, & edge case interceptor). BE sudah lengkap. |
| **Dashboard & Penugasan** (`/assignments`, `/schedules`) | Pending Audit | Belum punya `data/models/` dan `data/mappers/`. |
| **Stations** (`/stations/{id}`) | Pending Audit | Belum punya remote datasource, model, dan mapper. |
| **Monitoring & Revisi** (`/checklist-slots`, `/inspections/*`) | Pending Audit | Belum punya layer `data/`. |
| **Kontrak** (`/contracts/*`) | Pending Audit | Belum punya fitur/modul. |
| **Notifikasi & Device** (`/notifications/*`, `/devices/*`) | Pending Audit | Belum punya fitur/modul. |
| **Data Master Wilayah** (`/provinces`, `/cities`) | Pending Audit | Belum punya layer `data/`. |

---

## 1. Auth & Sesi (`lib/features/auth/`, `lib/core/network/`)

### A. Diselesaikan murni di Data Layer / ACL (tanpa sentuh `domain/` & `presentation/`)

1. **Key `token` vs `access_token` pada Login & Refresh**
   - **Kontrak BE**: `POST /auth/login` dan `POST /auth/refresh` mengirim `"token": "12|abc..."`.
   - **Kondisi FE**:
     - `lib/features/auth/data/models/auth_session_model.dart`: `AuthSessionModel.fromJson` hanya membaca `json['access_token'] ?? json['accessToken']`.
     - `lib/features/auth/data/datasources/auth_remote_datasource.dart`: `refreshToken()` hanya membaca `payload['access_token']`.
   - **Rencana ACL**: Tambahkan pembacaan `json['token']` di `AuthSessionModel.fromJson`, dan arahkan `refreshToken()` agar parsing lewat `AuthSessionModel` / `ApiResponse` (bukan parsing JSON manual).

2. **Key `User` (`role_id`, `role_name`, `organization`, `phone_number`)**
   - **Kontrak BE**: `User = { id, name, email, role_id, role_name, organization, phone_number }`.
   - **Kondisi FE**:
     - `AuthUserModel` hanya membaca `full_name` / `name` dan `role` (tidak membaca `role_id`, `role_name`, `organization`, `phone_number`).
     - `AuthMockDataSourceImpl` masih memakai `role: 'surveyor'` dan error code `'INVALID_CREDENTIALS'` (kontrak BE: `FIELD_VENDOR`/`ADMIN_SSI`/`DIRECTOR_SSI` dan `'invalid_credentials'`).
   - **Rencana ACL**: Sesuaikan `AuthUserModel` dengan field JSON BE, lalu lakukan mapping/fallback ke domain `User` di `AuthUserMapper.toEntity()`.

3. **`skipAuth` & `device_name` pada `POST /auth/login`**
   - **Kontrak BE**: `POST /auth/login` adalah endpoint tanpa Bearer token dan menerima opsional `device_name`.
   - **Kondisi FE**: `ApiClient.post` (`lib/core/network/dio_client.dart`) belum menerima `Options?` untuk mengirim `extra: {AuthInterceptor.skipAuthKey: true}`, dan `device_name` belum dikirim.
   - **Rencana**: Tambahkan parameter `Options? options` di `ApiClient` dan teruskan `skipAuthKey: true` pada `login()` serta opsional `device_name`.

4. **`expires_in` & `refresh_expires_in`**
   - **Kontrak BE**: Login & refresh mengembalikan `expires_in` (detik) dan `refresh_expires_in` (detik), serta menyarankan tidak menanam durasi expiry di kode.
   - **Kondisi FE**: Kedua field ini belum diparse di `AuthSessionModel`.
   - **Rencana ACL**: Tambahkan ke `AuthSessionModel` (dan jika diperlukan proaktif refresh, evaluasi sebelum tambah ke domain `AuthSession`).

---

### B. Gap Fungsional / Lifecycle (Perlu keputusan sebelum sentuh `domain/` / `presentation/` / `core/`)

1. **`GET /auth/me` & Validasi Sesi Saat Cold Start**
   - **Kontrak BE**: `GET /auth/me` mengembalikan `User`, dipakai saat aplikasi dibuka untuk memastikan token masih valid.
   - **Kondisi FE**:
     - `AuthRemoteDataSource` dan `AuthRepository` belum memiliki method `getMe()` / `fetchCurrentUser()`.
     - `_resolveInitialRoute()` di `lib/main.dart` hanya memeriksa apakah `tokenStorage.getAccessToken()` tidak kosong, lalu langsung masuk ke `DashboardPage`.
     - Akibatnya `authProvider` (`AuthNotifier.build()`) masih bernilai `null` setelah cold start dan token yang sudah kedaluwarsa/dicabut tidak langsung terdeteksi di Splash.
   - **Keputusan yang dibutuhkan**: Apakah di `SplashPage` / `_resolveInitialRoute()` kita panggil `GET /auth/me` (mengisi `authProvider` saat online, dan fallback tetap masuk dengan cache/offline jika tidak ada koneksi)?

2. **Edge Case `AuthInterceptor` (Timeout 30s & `403 account_inactive`/`role_not_allowed`)**
   - **Kontrak BE**:
     - Jika respons `POST /auth/refresh` hilang/timeout, refresh dengan token yang sama masih boleh diulang dalam **30 detik** sebelum dianggap pencurian token.
     - Pada endpoint mana pun, `403 account_inactive` atau `role_not_allowed` mengharuskan aplikasi menghapus token dan keluar ke layar login.
   - **Kondisi FE**:
     - `lib/core/network/auth_interceptor.dart` langsung memanggil `_expireSession()` (`clearTokens()`) untuk semua exception saat refresh (termasuk timeout/network error).
     - `AuthInterceptor.onError` baru menangani `401`, belum men-trigger clear token + session expired signal untuk `403` dengan `code == 'account_inactive'` atau `'role_not_allowed'`.
   - **Keputusan yang dibutuhkan**: Perketat `AuthInterceptor` agar hanya menghapus token pada `401`/`403` dari server (bukan network timeout) dan tambahkan penanganan `403 account_inactive`/`role_not_allowed`.

3. **Penambahan Field Profil di Domain `User` (`roleName`, `organization`, `phoneNumber`)**
   - **Kontrak BE**: `User` menyertakan `role_name`, `organization`, `phone_number`.
   - **Kondisi FE**: Domain `User` (`lib/features/auth/domain/entities/user.dart`) saat ini hanya memiliki `id`, `name`, `email`, `role`.
   - **Keputusan yang dibutuhkan**: Jika halaman Profil / Dashboard membutuhkan nama organisasi, label role, atau nomor HP user, field ini perlu ditambahkan ke `User` (atau biarkan tetap minimal sampai audit fitur Profil).

4. **`device_token` (FCM) pada `POST /auth/logout` & Checkbox `rememberMe`**
   - **Kontrak BE**: `POST /auth/logout` menerima opsional `{ "device_token": "..." }`. (Saat ini push FCM di BE belum aktif).
   - **Kondisi FE**:
     - `AuthRemoteDataSourceImpl.logout()` belum menerima `deviceToken`.
     - `LoginFormSection` punya checkbox `rememberMe`, tetapi `AuthRepositoryImpl.login()` selalu menyimpan token ke `SecureTokenStorage` tanpa membedakan `rememberMe`.
   - **Keputusan yang dibutuhkan**: `device_token` bisa disiapkan saat integrasi modul Notifikasi/FCM; untuk `rememberMe`, tentukan apakah tetap selalu persist (sesuai saran docs simpan akses + refresh token aman) atau dibedakan ke in-memory saat `rememberMe == false`.
