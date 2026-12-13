# Gap: Penugasan Stasiun (`GET /api/v1/assignments`)

- **Endpoint**: `GET /api/v1/assignments`
- **Status Integrasi FE**: `Partial Integrated (2026-12-13)` — `MockFlags.stations = false`
  - **Sudah live**: `DashboardStatusBentoSection` (`stationStatusSummaryProvider` memanggil `GET /assignments?per_page=1`).
  - **Belum di-wire di UI**: Halaman daftar `StationsPage` masih memakai `StationsMockData.stations`.
- **Kebutuhan ke BE**: **Tidak ada** untuk ringkasan status Dashboard maupun daftar dasar stasiun.

---

## 1. Item ACL & Data Layer — Resolved (2026-12-13)

| Item | Detail | Implementasi FE |
| --- | --- | --- |
| `meta.status_counts` & `meta.total` | Bento Dashboard butuh jumlah `Total`, `Live`, `In Progress`, `On Hold` | `PaginationMeta.fromJson` mem-parse `status_counts`; `AssignmentsPageMapper.toStatusCounts()` memetakan `OPERATIONAL`, `CONSTRUCTION`, `ON_HOLD` |
| `StationSummary` → `Station` | Penamaan & struktur field BE (`facility_type`, `status`, `landlord_type`, `power_capacity_kw`, `socket_types`, `slot_count`) | `StationSummaryModel` + `StationSummaryMapper` di `lib/features/stations/data/` |

## 2. Gap / Backlog Sebelum Wire Penuh ke `StationsPage`

1. **`StationsPage` belum membaca `StationsRepository` (FE)**
   - `StationsRepository.fetchAssignments(search, status, page, perPage)` sudah siap, tinggal dihubungkan ke UI `StationsPage` (pagination, search debounce, filter status/fleet/ownership).
2. **`distanceLabel` (`StationListCard` line 134) vs `coordinates` (BE / FE)**
   - **Kondisi BE**: `StationSummary` tidak mengirim jarak ke posisi petugas, hanya mengirim `coordinates: { latitude, longitude }`.
   - **Opsi**: Take out tampilan jarak di `StationListCard` (sama seperti `StationTaskCard`), atau hitung jarak di FE dari GPS perangkat saat `StationsPage` di-wire.
3. **`progressPercent` pada `Station` (BE / FE)**
   - **Kondisi BE**: `StationSummary` tidak memiliki field persentase progres pembangunan untuk stasiun berstatus `CONSTRUCTION`.
   - **Dampak FE**: `Station.progressPercent` tetap `null` di ACL mapper.
