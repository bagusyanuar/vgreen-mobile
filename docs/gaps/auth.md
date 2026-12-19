# Gap: Auth & Sesi

- **Endpoint**:
  - `POST /api/v1/auth/login`
  - `POST /api/v1/auth/refresh`
  - `POST /api/v1/auth/logout`
  - `GET /api/v1/auth/me`
- **Status Integrasi FE**: `Integrated (2026-12-13)` — `MockFlags.auth = false`
- **Kebutuhan ke BE**: **Tidak ada** (kontrak BE sudah lengkap).

---

## 1. Item ACL & Lifecycle — Resolved (2026-12-13)

| Item | Detail Gap Sebelumnya | Penyelesaian di FE |
| --- | --- | --- |
| Key `token` vs `access_token` | `AuthSessionModel` & `refreshToken()` membaca `access_token`, sedangkan BE mengirim `token` | `AuthSessionModel.fromJson` membaca `token` (+ `expires_in`, `refresh_expires_in`); `refreshToken()` mem-parse lewat `ApiResponse<AuthSessionModel>` |
| Key `User` (`role_id`, `role_name`, `organization`, `phone_number`) | `AuthUserModel` memakai `full_name` & `role` | `AuthUserModel` disesuaikan ke field JSON BE; `AuthUserMapper` memetakan `roleName ?? roleId` ke `User.role` |
| `skipAuth` & `device_name` | `POST /auth/login` belum mengirim `skipAuth` maupun `device_name` | `ApiClient` mendukung `Options?`; `login()` mengirim `AuthInterceptor.skipAuthKey: true` & opsional `device_name` |
| `GET /auth/me` cold start | `_resolveInitialRoute()` belum memanggil `/auth/me` saat app dibuka | `AuthRepository.restoreSession()` + `AuthNotifier.restoreSession()` memanggil `GET /auth/me` di `main.dart` (offline tetap pertahankan token) |
| `AuthInterceptor` edge cases | Timeout refresh langsung menghapus token; `403 account_inactive` / `role_not_allowed` belum ditangani | Timeout/network error pada refresh mempertahankan `refresh_token` (grace window 30 detik); `403` `account_inactive`/`role_not_allowed` langsung clear token & expire session |

## 2. Item Ditunda (Deferred)

1. **Field tambahan di Domain `User` (`organization`, `phoneNumber`, `roleId`)**
   - **Status**: `Deferred` (menunggu audit fitur **Profile**).
   - **Konteks**: Saat ini `User` domain hanya memakai `id`, `name`, `email`, `role` (`roleName ?? roleId`). Data `organization` dan `phone_number` sudah diparse di `AuthUserModel`, tinggal diekspos ke `User` jika UI `ProfilePage` membutuhkannya.
2. **`device_token` FCM pada `POST /auth/logout` & `rememberMe`**
   - **Status**: `Deferred` (menunggu modul **Notifikasi / FCM**).
   - **Konteks**: `logout({String? deviceToken})` sudah siap menerima token FCM; token saat ini selalu dipersist di `SecureTokenStorage` sesuai panduan BE.
3. **`POST /api/v1/auth/password` (Ganti kata sandi sendiri — baru `2026-12-17`)**
   - **Status**: `Pending Audit` (menunggu audit fitur **Profile**).
   - **Konteks**: Endpoint sudah aktif di server dev (`current_password`, `password`, `password_confirmation`; sukses `code: password_changed`; maks 5 req/menit).
4. **Copy pesan "Lupa kata sandi?" di `LoginPage`**
   - **Status**: `Open` (minor UI copy).
   - **Konteks**: Kontrak BE `2026-12-11` menegaskan tidak ada API reset password dan meminta menampilkan pesan **"Hubungi admin PT SSI untuk mereset kata sandi."** Saat ini `LoginPage` masih menampilkan `"Fitur reset kata sandi segera hadir."`.
