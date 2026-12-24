# API Integration Gaps Index (`/api/v1`)

> **Rujukan Kontrak**: [`docs/api-reference.md`](../api-reference.md) & [`docs/openapi.yaml`](../openapi.yaml) (update BE `2026-12-17`)  
> **Prinsip Kerja**: **ACL-First** — perbedaan bentuk JSON / penamaan key diselesaikan di `data/models/` (DTO) + `data/mappers/` (ACL) + `data/datasources/`. Layer `presentation/` dan `domain/` yang sudah fix **tidak disentuh** sebelum gap dicatat dan disepakati.

Folder ini memisahkan catatan gap **per endpoint** agar tim **BE** mudah menindaklanjuti item yang perlu revisi dan tim **FE** mudah melakukan rewire bertahap.

## Status Integrasi per Endpoint

| Endpoint | Fitur / Layar Terkait | `MockFlags` | Status | Dokumen Gap |
| --- | --- | --- | --- | --- |
| `GET /app/version` | Cek versi aplikasi (Splash / Startup Force & Soft Update) | — | Pending Audit | — |
| `POST /auth/login`<br>`POST /auth/refresh`<br>`POST /auth/logout`<br>`GET /auth/me` | Login, Splash, Auth Interceptor, Profile Logout | `MockFlags.auth = false` | Integrated (Live) | [`auth.md`](./auth.md) |
| `POST /auth/password` | Profile — Ganti kata sandi sendiri | — | Pending Audit | [`auth.md`](./auth.md) |
| `GET /assignments` | Dashboard Status Stasiun (`DashboardStatusBentoSection`), `StationsPage` | `MockFlags.stations = false` | Integrated (Live) | [`assignments.md`](./assignments.md) |
| `GET /schedules` | Dashboard Jadwal (`DashboardStationQueueSection`), `MonitoringPage` | `MockFlags.dashboard = false` | Integrated (dinamis ≤ 31 hari) | [`schedules.md`](./schedules.md) |
| `GET /stations/{id}` | Info Stasiun (Bottom Sheet) & Form Monitoring (`machines[]`) | `MockFlags.monitoring = false` | Partial Integrated (Form Monitoring live; bottom sheet pending) | [`inspections.md`](./inspections.md) |
| `GET /checklist-slots`<br>`POST /stations/{id}/inspections`<br>`GET /inspections`<br>`GET /inspections/{id}`<br>`POST /inspections/{id}/resubmit` | Form Monitoring, Riwayat Monitoring, Detail & Revisi | `MockFlags.monitoring = false` | Partial Integrated (form/detail/resubmit live; riwayat `GET /inspections` pending) | [`inspections.md`](./inspections.md) |
| `GET /contracts`<br>`GET /contracts/{id}` | Kontrak V-Green | — | Pending Audit | — |
| `POST /devices`<br>`DELETE /devices/{id}`<br>`GET /notifications`<br>`POST /notifications/{id}/read`<br>`POST /notifications/read-all` | Notifikasi & Push FCM (`NotificationsPage`, `DashboardTopNavbar`) | — | Integrated (Live) | — |
| `GET /provinces`<br>`GET /cities` | Data Master Wilayah (Filter & Offline) | — | Pending Audit | — |
