# Gap: Form Monitoring (`GET /stations/{id}`, `GET /checklist-slots`, `POST /stations/{id}/inspections`)

- **Endpoint**:
  - `GET /api/v1/stations/{id}`
  - `GET /api/v1/checklist-slots`
  - `POST /api/v1/stations/{id}/inspections`
  - *(Next)* `GET /api/v1/inspections`, `GET /api/v1/inspections/{id}`, `POST /api/v1/inspections/{id}/resubmit`
- **Status Integrasi FE**: `Integrated untuk Form, Detail, & Revisi (2026-12-19)` — `MockFlags.monitoring = false`
  - **Live**: bootstrap detail stasiun (`machines[]`), daftar slot foto dinamis (`GET /checklist-slots`), kirim laporan baru (`POST /stations/{id}/inspections`), detail laporan read-only (`GET /inspections/{id}` + foto `Authorization: Bearer`), dan kirim ulang revisi (`POST /inspections/{id}/resubmit`, hanya unggah foto yang diganti).
  - **Pending (tahap berikutnya)**: `GET /inspections` (halaman riwayat monitoring).
- **Kebutuhan ke BE**: Lihat poin konfirmasi `schedule_id` untuk role `DIRECTOR_SSI`/`ADMIN_SSI` di [`schedules.md`](./schedules.md). Kontrak JSON form sudah lengkap (`stage`, `overall_condition`, `notes`, `machine_conditions[]`, 7 slot foto).

---

## 1. Item ACL & Integrasi — Resolved (2026-12-19)

| Item | Detail | Implementasi FE |
| --- | --- | --- |
| `GET /stations/{id}` → `machines[]` | Daftar mesin aktif (termasuk `OFFLINE`) wajib dimuat sebelum mengisi form; jangan log PII (`landlord_name`, `landlord_phone`) | `StationDetailModel` + `StationMachineModel` + mapper ke `List<StationMachine>` |
| `GET /checklist-slots` | Endpoint publik tanpa token; ID uppercase (`LAHAN_DEPAN`, dst.) | `ChecklistSlotModel` + mapper ke `MonitoringPhotoSlot` dengan `AuthInterceptor.skipAuthKey: true` |
| `POST /stations/{id}/inspections` | Upload `multipart/form-data`, `client_ref` UUID idempoten, `schedule_id?`, `machine_conditions[]`, `photo_<SLOT_ID>`, `lat_`, `lng_`, `taken_at_` UTC; HTTP 201 & 200 `inspection_already_submitted` sama-sama sukses | `MonitoringRemoteDataSourceImpl.submitInspection` dengan timeout unggah longgar (`sendTimeout: 90s`, `receiveTimeout: 60s`) |
| Mapping `stage` & `overall_condition` | `MonitoringFieldStage` ↔ `INITIAL_SURVEY`/`CONSTRUCTION_PROGRESS`/`COMMISSIONING`/`ROUTINE_PERIODIC`; `PhysicalCondition` ↔ `BAIK`/`CUKUP`/`RUSAK_RINGAN`/`RUSAK_BERAT` | Extension mapper di `monitoring_mapper.dart` |
| HTTP `413` unggahan terlalu besar | Response 413 bisa datang tanpa envelope JSON | Tambah default message `413` di `HttpErrorMapper` |
| Loading state & anti race condition | Form tidak boleh bisa diisi/dikirim sebelum `stations/{id}`, `checklist-slots`, dan (jika ada `reportId`) `inspections/{id}` selesai dimuat; kunci seluruh input saat kompresi foto & submit | `monitoringFormBootstrapProvider` (`MonitoringBootstrapKey`), `_MonitoringFormSkeleton`, `_isBootstrapped` guard, locking semua kontrol saat `_isSubmitting` / `_processingSlotId != null`, `PopScope(canPop: !_isSubmitting)` |
| `GET /inspections/{id}` & `POST /inspections/{id}/resubmit` | Detail read-only & pre-fill revisi; foto lama butuh `Authorization: Bearer <token>`; resubmit hanya kirim foto baru yang diganti + kirim ulang `latitude`/`longitude` + `machine_conditions[]` lengkap; `422 report_already_approved` muat ulang data | `InspectionDetailModel`, `MonitoringRemoteDataSourceImpl.fetchInspectionDetail` & `resubmitInspection`, `monitoringAuthTokenProvider`, `Image.network` ber-header Bearer |

## 2. Item Belum Terintegrasi (Tahap Berikutnya)

1. **`GET /api/v1/inspections` (Riwayat Monitoring)**
   - **Status**: `Pending` — menunggu layar riwayat monitoring.
2. **Offline queue & simpan draft lintas sesi**
   - **Status**: `Deferred` — `client_ref` sudah persisten selama form terbuka agar retry aman/idempoten.
3. **Input `issues_found[]`**
   - **Status**: `Optional` — opsional di BE; saat ini temuan ditulis di `notes`.
