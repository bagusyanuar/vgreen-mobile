# Gap: Jadwal Monitoring (`GET /api/v1/schedules`)

- **Endpoint**: `GET /api/v1/schedules`
- **Status Integrasi FE**: `Integrated untuk Dashboard (2026-12-13)` — `MockFlags.dashboard = false`
- **Kebutuhan ke BE**: Lihat bagian **Gap untuk Request ke BE** di bawah (tidak memblokir Dashboard bulan berjalan, relevan untuk `MonitoringPage` / pengembangan lanjutan).

---

## 1. Item ACL & UI — Resolved (2026-12-13)

| Item | Detail | Penyelesaian di FE |
| --- | --- | --- |
| Pemisahan endpoint jadwal | Sebelumnya menyatu di `DashboardOverview` + `DashboardSummary` | Dipisah ke `dashboardSchedulesProvider` (`DashboardRepository.fetchSchedules(from, to)`) yang memanggil `GET /schedules` rentang 1 bulan berjalan (`YYYY-MM-DD`, ≤ 31 hari) |
| Mapping `Schedule` & `ScheduleStation` | Konversi `date`, `facility_type`, `scheduled_report.approval_status`, dan `rejection_reason` | `ScheduleModel` + `ScheduleMapper` memetakan ke `List<StationTask>` termasuk `scheduleId` & `reportId` opsional |
| `distanceLabel` | BE tidak mengirim jarak pada `ScheduleStation` | Tampilan jarak di `StationTaskCard` & `MonitoringDetailPage` di-take out sesuai keputusan produk |

## 2. Gap untuk Request ke BE / Audit Lanjutan

1. **`MonitoringPage` ("Lihat semua") Lintas Bulan & Filter Server *(Request/Konfirmasi BE bila dibutuhkan)***
   - **Kondisi BE saat ini**: `GET /schedules?from=&to=` memiliki batas maksimum **31 hari** per request dan belum mendukung parameter query `?status=` (`PENDING_REVIEW`, `REVISION_REQUIRED`, `APPROVED`) atau `?search=` di server.
   - **Dampak FE**:
     - Di **Dashboard** (hanya 1 bulan berjalan ≤ 31 hari), 1 request sudah cukup.
     - Di **MonitoringPage** (user bisa pindah ke bulan lalu/depan dan filter status/pencarian), saat ini filter berjalan di client pada rentang bulan aktif saja. Jika user berpindah bulan di `MonitoringPage`, FE harus memicu fetch ulang per bulan (atau perlu endpoint `/schedules` dengan `?search=`, `?status=`, dan/atau pagination seperti `/assignments`).
2. **Penanda Area saat >1 Jadwal di Tanggal yang Sama *(Opsional UI / BE)***
   - **Kondisi BE**: Satu organisasi vendor boleh memiliki lebih dari satu jadwal (`area.name`, `notes`) pada tanggal yang sama.
   - **Dampak FE**: `DashboardStationQueueSection` & `MonitoringPage` saat ini merender flat list per tanggal (aman, tetapi belum mengelompokkan sub-header per `area.name` jika ada 2 jadwal berbeda di hari yang sama).
3. **`DashboardHeroSection` (`newFromAdminCount`, `completedCount`, `priorityStation`) *(Archived/Inactive)***
   - `DashboardHeroSection` saat ini tidak dirender di `_DashboardHomeTab`. Jika suatu saat diaktifkan lagi, BE belum menyediakan flag khusus `newFromAdminCount` di `/schedules` atau `/assignments`.
