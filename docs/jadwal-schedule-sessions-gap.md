# Gap Report: Jadwal Monitoring (`GET /schedules` vs `GET /schedule-sessions`)

**Tanggal**: 2026-12-22  
**Referensi Kontrak**: `GET /api/v1/schedule-sessions` (`updated_at: 2026-12-21`)  
**Scope Mobile**: `lib/features/monitoring/` & `lib/features/dashboard/`

---

## 1. Endpoint & Mekanisme Data

| Aspek | Kondisi Mobile Saat Ini | Kontrak Baru (`GET /api/v1/schedule-sessions`) | Gap |
| --- | --- | --- | --- |
| Endpoint utama Jadwal Monitoring | `GET /api/v1/schedules?from=&to=` (tanpa pagination, maks 31 hari) | `GET /api/v1/schedule-sessions` (dengan pagination `page`, `per_page`) | Mobile belum memanggil `/schedule-sessions` |
| Filter status & pencarian | Dilakukan lokal di client dari array hasil `GET /schedules` | Server-side via query `status` (`WAITING`, `PENDING_REVIEW`, `REVISION_REQUIRED`, `APPROVED`) dan `search` | Perlu migrasi ke server-side filtering & pagination |
| Cakupan data Revisi | Terbatas rentang tanggal 1 bulan kalender (maks 31 hari) | Tab `REVISION_REQUIRED` tidak dibatasi tanggal (tetap muncul sampai di-resubmit) | Revisi jadwal lama (>31 hari) tidak muncul di mobile saat ini |
| Cakupan data Menunggu | Terbatas rentang tanggal yang dipilih | Tab `WAITING` otomatis dibatasi 30 hari ke belakang & diurutkan `days_overdue` menurun | Perlu penyesuaian logic tab `WAITING` |

---

## 2. Gap Filter Tanggal vs Tab Status (Perlu Konfirmasi BE)

- **Kondisi Mobile Saat Ini**: `MonitoringPage` (`lib/features/monitoring/presentation/pages/monitoring_page.dart`) memiliki filter rentang tanggal (`Hari Ini`, `7 Hari Ke Depan`, `Bulan Ini`, `Pilih Rentang Tanggal`) serta navigasi bulan (`<` / `>`).
- **Kontrak `GET /schedule-sessions`**: Query yang tersedia hanya `status`, `search`, `page`, dan `per_page` (**tidak ada** `from` / `to`).
- **Dampak**:
  - Jika tab status menggunakan `GET /schedule-sessions`, filter tanggal/bulan tidak bisa diterapkan ke endpoint ini.
  - `GET /schedules` tetap dipertahankan di kontrak khusus untuk tampilan kalender & mode offline (7 hari ke depan).

---

## 3. Perbedaan Penamaan Status & Chip UI

| Status Kontrak | Label di Kontrak | Label di Mobile Saat Ini | Catatan |
| --- | --- | --- | --- |
| `WAITING` | **Menunggu** (belum ada laporan) | `Belum dimonitor` | Perlu diselaraskan |
| `PENDING_REVIEW` | **Belum direview** (sudah lapor) | `Menunggu` | **Tertukar makna** dengan `WAITING` di kontrak; perlu diubah ke `Belum direview` |
| `REVISION_REQUIRED` | **Revisi** | `Revisi` | Sesuai |
| `APPROVED` | **Disetujui** | `Disetujui` | Sesuai |

---

## 4. Field & Response Contract yang Belum Terpasang di Mobile

1. **DTO `ScheduleSession` belum tersedia** (baru ada `ScheduleModel` untuk `/schedules`):
   - Field pada `ScheduleSession`: `key` (`"<schedule_id>:<station_id>"`), `schedule_id`, `schedule_date`, `vendor_organization`, `area_name`, `station`, `days_overdue` (khusus tab `WAITING`), dan `report` (pengganti `scheduled_report`).
2. **`meta.counts` belum digunakan**:
   - Kontrak menyediakan `meta.counts: { all, waiting, pending_review, revision_required, approved }` yang tidak terpengaruh filter `status` & `search`.
   - Angka pada chip/tab status dan banner **"perlu revisi"** (di Dashboard maupun Jadwal) seharusnya membaca `meta.counts.revision_required`, bukan menghitung lokal dari `GET /schedules`.

---

## 5. Pertanyaan / Konfirmasi untuk Tim Backend

1. Apakah endpoint `GET /api/v1/schedule-sessions` sudah aktif di server dev (`https://kirk-tulsa-compatibility-acquire.trycloudflare.com/api/v1/schedule-sessions`)?
2. Untuk struktur response `GET /api/v1/schedule-sessions`, apakah `counts` berada di dalam `meta.counts` pada envelope standar berikut?
   ```json
   {
     "success": true,
     "code": "...",
     "message": "...",
     "data": [...],
     "meta": {
       "current_page": 1,
       "per_page": 20,
       "total": 0,
       "last_page": 1,
       "counts": {
         "all": 0,
         "waiting": 0,
         "pending_review": 0,
         "revision_required": 0,
         "approved": 0
       }
     }
   }
   ```
3. Apakah `GET /schedule-sessions` memang sengaja tanpa query `from`/`to` (sehingga filter tanggal di `MonitoringPage` nantinya hanya untuk mode kalender `GET /schedules`), atau ada rencana menambahkan filter tanggal?
