# Gap: Penugasan Stasiun (`GET /api/v1/assignments`)

- **Endpoint**: `GET /api/v1/assignments`
- **Status Integrasi FE**: `Integrated (2026-12-24)` — `MockFlags.stations = false`
  - **Sudah live**:
    - `DashboardStatusBentoSection` (`stationStatusSummaryProvider` memanggil `GET /assignments?per_page=1`).
    - `StationsPage` (`stationsFeedProvider` dengan pagination, search debounce 350ms, filter status server-side, pull-to-refresh, loading skeleton, error retry, dan `showStationDetailSheet` saat kartu diketuk).
- **Kebutuhan ke BE**: **Tidak ada** untuk ringkasan status Dashboard maupun daftar dasar stasiun.

---

## 1. Item ACL & Data Layer — Resolved (2026-12-13 & 2026-12-24)

| Item | Detail | Implementasi FE |
| --- | --- | --- |
| `meta.status_counts` & `meta.total` | Bento Dashboard & chip filter butuh jumlah `Total`, `Live`, `In Progress`, `On Hold` | `PaginationMeta.fromJson` mem-parse `status_counts`; `AssignmentsPageMapper.toStatusCounts()` memetakan `OPERATIONAL`, `CONSTRUCTION`, `ON_HOLD` |
| `StationSummary` → `Station` | Penamaan & struktur field BE (`facility_type`, `status`, `landlord_type`, `power_capacity_kw`, `socket_types`, `slot_count`) | `StationSummaryModel` + `StationSummaryMapper` di `lib/features/stations/data/` |
| `StationsPage` wiring & `distanceLabel` | Wire UI daftar stasiun ke `StationsRepository.fetchAssignments` dan sembunyikan jarak `0 m` saat `distanceKm <= 0` | `StationsFeedNotifier` (`stationsFeedProvider`), `StationsPage` menjadi `ConsumerStatefulWidget`, dan `StationListCard` hanya menampilkan `distanceLabel` bila `distanceKm > 0` |

## 2. Catatan / Opsional Lanjutan

1. **Filter `facility_type` & `landlord_type` Server-Side (Opsional)**
   - Saat ini filter Tipe Armada & Kepemilikan Lahan diterapkan client-side terhadap hasil yang sudah dimuat karena `GET /assignments` baru mendukung `search` dan `status`.
2. **`progressPercent` pada `Station` (BE / FE)**
   - **Kondisi BE**: `StationSummary` tidak memiliki field persentase progres pembangunan untuk stasiun berstatus `CONSTRUCTION`.
   - **Dampak FE**: `Station.progressPercent` tetap `null` di ACL mapper.
