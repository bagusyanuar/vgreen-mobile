# Gap: Jadwal Monitoring (`GET /api/v1/schedules`)

- **Endpoint**: `GET /api/v1/schedules`
- **Status Integrasi FE**: `Integrated untuk Dashboard & Filter Jadwal Monitoring (2026-12-19)` — `MockFlags.dashboard = false`
- **Kebutuhan ke BE**: Lihat bagian **Gap untuk Request ke BE** di bawah (poin #1 tentang `schedule_id` untuk role `DIRECTOR_SSI`/`ADMIN_SSI` perlu konfirmasi BE).

---

## 1. Item ACL & UI — Resolved (2026-12-13)

| Item | Detail | Penyelesaian di FE |
| --- | --- | --- |
| Pemisahan endpoint jadwal | Sebelumnya menyatu di `DashboardOverview` + `DashboardSummary` | Dipisah ke `dashboardSchedulesProvider` (`DashboardRepository.fetchSchedules(from, to)`) yang memanggil `GET /schedules` rentang 1 bulan berjalan (`YYYY-MM-DD`, ≤ 31 hari) |
| Mapping `Schedule` & `ScheduleStation` | Konversi `date`, `facility_type`, `scheduled_report.approval_status`, dan `rejection_reason` | `ScheduleModel` + `ScheduleMapper` memetakan ke `List<StationTask>` termasuk `scheduleId` & `reportId` opsional |
| `distanceLabel` | BE tidak mengirim jarak pada `ScheduleStation` | Tampilan jarak di `StationTaskCard` & `MonitoringDetailPage` di-take out sesuai keputusan produk |
| Navigasi bulan & rentang tanggal `MonitoringPage` (2026-12-19) | Sebelumnya `MonitoringPage` selalu memakai `dashboardSchedulesProvider` bulan berjalan sehingga geser bulan `<`/`>`, `initialMonth`, dan `7 Hari ke Depan` lintas bulan tidak fetch ulang, dan custom range tidak dibatasi 31 hari | Ditambah `ScheduleDateRange` & `monitoringSchedulesProvider` (`FutureProvider.family`); `MonitoringPage` fetch dinamis per rentang aktif, validasi maks 31 hari (sesuai batas BE), dan header filter tetap tampil saat loading/error |

## 2. Gap untuk Request ke BE / Audit Lanjutan

1. **Validasi `schedule_id` pada `POST /stations/{id}/inspections` untuk Role `DIRECTOR_SSI` / `ADMIN_SSI` *(Konfirmasi BE — 2026-12-19)***
   - **Kasus uji nyata**:
     - Akun: **`DIRECTOR_SSI`** (Direktur PT SSI)
     - Stasiun: **`VG-BDG-00001`** (`Stasiun Dummy Bandung #8`)
     - Jadwal yang dibuka: `schedule_id = 01a25b37-7a74-726a-a496-44479b25a55d` (`date = 2026-12-09`)
     - Laporan yang terbentuk di Web Admin: sesi **`#01a28caf-efdb-7202-a44c-b3b2b90a8830`**, status **`Belum direview` (`PENDING_REVIEW`)**, namun terlabel **`Di luar jadwal`**.
     - Respons `GET /api/v1/schedules` setelah submit & refresh: **`scheduled_report: null`**, sehingga di mobile kartu `VG-BDG-00001` tetap tampil **`Belum dimonitor`**.
   - **Dugaan akar masalah (sesuai kontrak BE)**:
     - Kontrak `POST /stations/{id}/inspections` menyatakan `schedule_id` hanya dipakai bila *"jadwal milik organisasi petugas, memuat stasiun ini, dan tanggalnya tidak di masa depan; selain itu diabaikan tanpa error"*.
     - Karena `DIRECTOR_SSI` dapat melihat seluruh jadwal lintas organisasi tetapi memiliki organisasi yang berbeda dengan vendor pemilik jadwal, `schedule_id` diduga diabaikan tanpa error dan tersimpan sebagai `null` (`Di luar jadwal`).
   - **Permintaan konfirmasi ke BE**:
     1. Apakah perilaku ini **disengaja** (sehingga pengujian alur jadwal hanya boleh memakai akun `FIELD_VENDOR` milik jadwal tersebut)?
     2. Jika **`DIRECTOR_SSI` / `ADMIN_SSI`** memang diperbolehkan mengirim laporan dari jadwal di aplikasi mobile, mohon kecualikan pengecekan organisasi pemilik jadwal untuk kedua role tersebut agar laporan ter-link ke `schedule_id` dan `GET /schedules` mengembalikan `scheduled_report`.
     3. *(Opsional)* Jika `schedule_id` diabaikan, pertimbangkan mengembalikan field/warning eksplisit (bukan diabaikan diam-diam) agar mobile dapat memberi tahu petugas bahwa laporan tersimpan di luar jadwal.
2. **Filter `?status=` / `?search=` Server-Side *(Opsional BE — tidak memblokir)***
   - **Kondisi BE saat ini**: `GET /schedules?from=&to=` memiliki batas maksimum **31 hari** per request dan belum mendukung `?status=` atau `?search=` di server.
   - **Status FE**: Karena `/schedules` tidak dipaginasi dan `MonitoringPage` sudah fetch dinamis per rentang ≤ 31 hari (dengan validasi batas 31 hari pada custom date picker), filter status & pencarian client-side sudah akurat untuk rentang aktif. Rekap/riwayat lintas banyak bulan diarahkan ke `GET /inspections` (berpaginasi).
3. **Penanda Area saat >1 Jadwal di Tanggal yang Sama *(Opsional UI / BE)***
   - **Kondisi BE**: Satu organisasi vendor boleh memiliki lebih dari satu jadwal (`area.name`, `notes`) pada tanggal yang sama.
   - **Dampak FE**: `DashboardStationQueueSection` & `MonitoringPage` saat ini merender flat list per tanggal (aman, tetapi belum mengelompokkan sub-header per `area.name` jika ada 2 jadwal berbeda di hari yang sama).
4. **`DashboardHeroSection` (`newFromAdminCount`, `completedCount`, `priorityStation`) *(Archived/Inactive)***
   - `DashboardHeroSection` saat ini tidak dirender di `_DashboardHomeTab`. Jika suatu saat diaktifkan lagi, BE belum menyediakan flag khusus `newFromAdminCount` di `/schedules` atau `/assignments`.
