# API Integration Gaps (`vgreen_mobile` vs `/api/v1`)

> **Rujukan Kontrak**: [`docs/api-reference.md`](./api-reference.md) (update BE `2026-12-11`)  
> **Prinsip Kerja**: **ACL-First** — perbedaan bentuk JSON / penamaan key diselesaikan di `data/models/` (DTO) + `data/mappers/` (ACL) + `data/datasources/`. Layer `presentation/` dan `domain/` yang sudah fix **tidak disentuh** sebelum gap fungsionalnya dicatat dan disetujui di dokumen ini.

---

## Ringkasan Status Audit

| Fitur / Modul | Status Audit | Catatan Singkat |
| --- | --- | --- |
| **Auth & Sesi** (`/auth/*`) | Integrated (2026-12-13) | `MockFlags.auth = false`. Gap DTO, `/auth/me`, dan interceptor sudah selesai; tersisa item opsional Profil/FCM (`Deferred`). |
| **Dashboard & Penugasan** (`/assignments`, `/schedules`) | Partial Integrated (2026-12-13) | `DashboardStatusBentoSection` live via `MockFlags.stations = false` (`GET /assignments`). Jadwal (`GET /schedules`) masih mock (`MockFlags.dashboard = true`). |
| **Stations** (`/assignments`, `/stations/{id}`) | Partial Integrated (2026-12-13) | `GET /assignments` DTO/ACL/Repo siap (`MockFlags.stations = false`); `StationsPage` masih memakai `StationsMockData` dan `GET /stations/{id}` `Pending Audit`. |
| **Monitoring & Revisi** (`/checklist-slots`, `/inspections/*`) | Pending Audit | Belum punya layer `data/`. |
| **Kontrak** (`/contracts/*`) | Pending Audit | Belum punya fitur/modul. |
| **Notifikasi & Device** (`/notifications/*`, `/devices/*`) | Pending Audit | Belum punya fitur/modul. |
| **Data Master Wilayah** (`/provinces`, `/cities`) | Pending Audit | Belum punya layer `data/`. |

---

## 1. Auth & Sesi (`lib/features/auth/`, `lib/core/network/`)

### A. Diselesaikan murni di Data Layer / ACL — **Resolved (2026-12-13)**

1. **Key `token` vs `access_token` pada Login & Refresh** — *Resolved*
   - `AuthSessionModel.fromJson` kini membaca `token` (plus `token_type`, `expires_in`, `refresh_expires_in`), dan `AuthRemoteDataSourceImpl.refreshToken()` mem-parse respons lewat `ApiResponse<AuthSessionModel>`.

2. **Key `User` (`role_id`, `role_name`, `organization`, `phone_number`)** — *Resolved*
   - `AuthUserModel` selaras dengan field JSON BE (`name`, `role_id`, `role_name`, `organization`, `phone_number`), dan `AuthUserMapper.toEntity()` memetakan `roleName ?? roleId` ke `User.role`. `AuthMockDataSourceImpl` ikut diselaraskan (`FIELD_VENDOR`, `invalid_credentials`).

3. **`skipAuth` & `device_name` pada `POST /auth/login`** — *Resolved*
   - `ApiClient` mendukung `Options? options`; `login()` mengirim `AuthInterceptor.skipAuthKey: true` dan opsional `device_name`.

4. **`expires_in` & `refresh_expires_in`** — *Resolved*
   - Sudah diparse di `AuthSessionModel` (`expiresIn`, `refreshExpiresIn`).

---

### B. Gap Fungsional / Lifecycle

1. **`GET /auth/me` & Validasi Sesi Saat Cold Start** — *Resolved (2026-12-13)*
   - `AuthRemoteDataSource.getMe()`, `AuthRepository.restoreSession()`, dan `AuthNotifier.restoreSession()` sudah diimplementasikan dan dipanggil di `VGreenApp._resolveInitialRoute()` (`lib/main.dart`). Jika offline (`NetworkFailure`), token tetap dipertahankan agar mode lapangan offline tetap berjalan.

2. **Edge Case `AuthInterceptor` (Timeout 30s & `403 account_inactive`/`role_not_allowed`)** — *Resolved (2026-12-13)*
   - `AuthInterceptor` kini tidak menghapus `refresh_token` pada network/timeout error (menjaga grace window 30 detik BE) dan memicu `_expireSession()` pada `403 account_inactive` / `role_not_allowed`.

3. **Penambahan Field Profil di Domain `User` (`roleName`, `organization`, `phoneNumber`)** — *Deferred*
   - **Kontrak BE**: `User` menyertakan `role_name`, `organization`, `phone_number`.
   - **Kondisi FE**: Domain `User` (`lib/features/auth/domain/entities/user.dart`) saat ini hanya memiliki `id`, `name`, `email`, `role`.
   - **Keputusan**: Tetap minimal sampai audit fitur **Profil**.

4. **`device_token` (FCM) pada `POST /auth/logout` & Checkbox `rememberMe`** — *Deferred*
   - **Kondisi FE**: `logout({String? deviceToken})` sudah siap menerima token FCM untuk disambungkan saat integrasi modul **Notifikasi/FCM**; `AuthRepositoryImpl.login()` selalu menyimpan token ke `SecureTokenStorage` sesuai saran docs.

---

## 2. Dashboard Status Stasiun & Stations (`GET /api/v1/assignments`)

### A. Diselesaikan murni di Data Layer / ACL — **Resolved untuk Dashboard Status Stasiun (2026-12-13)**

1. **`DashboardStatusBentoSection` (`meta.status_counts` & `meta.total`)** — *Resolved*
   - `PaginationMeta` (`lib/core/network/api_response.dart`) kini mem-parse `status_counts`, dan `stationStatusSummaryProvider` memanggil `GET /assignments?per_page=1` untuk mengisi `DashboardStatusBentoSection` (`MockFlags.stations = false`).

2. **Mapping `StationSummaryModel` → `Station` (`lib/features/stations/`)** — *Resolved (Data Layer)*
   - `StationSummaryModel` + `StationSummaryMapper` (`lib/features/stations/data/`) memetakan `facility_type`, `status`, `landlord_type`, `power_capacity_kw`, `socket_types`, dan `slot_count` ke entity `Station`.

### B. Gap Fungsional (Dicatat untuk `StationsPage`, `Detail Stasiun`, & `Jadwal`)

1. **`StationsPage` masih memakai `StationsMockData`**
   - `StationsRepository.fetchAssignments(...)` sudah siap, tinggal dihubungkan ke `StationsPage` (pagination/search/filter).
2. **`distanceKm` / `distanceLabel` tidak dikirim BE**
   - BE mengirim `coordinates: { latitude, longitude }`. ACL saat ini memberi fallback `distanceKm = 0.0` hingga helper jarak GPS perangkat ditambahkan.
3. **`progressPercent` di `Station`**
   - `StationSummary` tidak memiliki persentase progres konstruksi (`progressPercent` tetap `null`).
4. **`GET /stations/{id}` (Info Stasiun bottom sheet) & `GET /schedules` (Jadwal Dashboard)**
   - Masih ditahan di mode mock (`MockFlags.dashboard = true`) sampai audit fitur Jadwal & Detail Stasiun.
