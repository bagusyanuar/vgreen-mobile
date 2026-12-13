# API Integration Gaps Index (`/api/v1`)

> **Rujukan Kontrak**: [`docs/api-reference.md`](../api-reference.md) (update BE `2026-12-11`)  
> **Prinsip Kerja**: **ACL-First** — perbedaan bentuk JSON / penamaan key diselesaikan di `data/models/` (DTO) + `data/mappers/` (ACL) + `data/datasources/`. Layer `presentation/` dan `domain/` yang sudah fix **tidak disentuh** sebelum gap dicatat dan disepakati.

Folder ini memisahkan catatan gap **per endpoint** agar tim **BE** mudah menindaklanjuti item yang perlu revisi dan tim **FE** mudah melakukan rewire bertahap.

## Status Integrasi per Endpoint

| Endpoint | Fitur / Layar Terkait | `MockFlags` | Status | Dokumen Gap |
| --- | --- | --- | --- | --- |
| `POST /auth/login`<br>`POST /auth/refresh`<br>`POST /auth/logout`<br>`GET /auth/me` | Login, Splash, Auth Interceptor, Profile Logout | `MockFlags.auth = false` | Integrated (Live) | [`auth.md`](./auth.md) |
| `GET /assignments` | Dashboard Status Stasiun (`DashboardStatusBentoSection`), `StationsPage` | `MockFlags.stations = false` | Partial Integrated (`StationsPage` UI belum di-wire) | [`assignments.md`](./assignments.md) |
| `GET /schedules` | Dashboard Jadwal (`DashboardStationQueueSection`), `MonitoringPage` | `MockFlags.dashboard = false` | Integrated (1 bulan berjalan) | [`schedules.md`](./schedules.md) |
| `GET /stations/{id}` | Info Stasiun (Bottom Sheet) & Form Monitoring (`machines[]`) | — | Pending Audit | — |
| `GET /checklist-slots`<br>`POST /stations/{id}/inspections`<br>`GET /inspections`<br>`GET /inspections/{id}`<br>`POST /inspections/{id}/resubmit` | Form Monitoring, Riwayat Monitoring, Detail & Revisi | — | Pending Audit | — |
| `GET /contracts`<br>`GET /contracts/{id}` | Kontrak V-Green | — | Pending Audit | — |
| `POST /devices`<br>`DELETE /devices/{id}`<br>`GET /notifications`<br>`POST /notifications/{id}/read`<br>`POST /notifications/read-all` | Notifikasi & Push FCM | — | Pending Audit | — |
| `GET /provinces`<br>`GET /cities` | Data Master Wilayah (Filter & Offline) | — | Pending Audit | — |
