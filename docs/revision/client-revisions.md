# Client Revisions

Daftar catatan revisi dari client untuk aplikasi **vgreen_mobile**.

---

## Revision Log

### 1. Perubahan & Penambahan Status: "On Site" & "Maintenance" (Status "Go Live" Tetap Dipakai)
- **Tanggal**: 2026-12-24
- **Status**: Open (Pending)
- **Kategori**: Status / Domain & UI
- **Detail**:
  - Status **"Go Live"** tetap dipertahankan (tidak diganti).
  - Status **"On Site"** digunakan sebagai **pengganti status "On Progress"**.
  - Tambahkan 1 status baru lagi: **"Maintenance"** — khusus untuk **status mesin** (bukan status stasiun).
- **Referensi Status Saat Ini di Codebase (`lib/`)**:
  - `lib/features/monitoring/domain/entities/monitoring_report.dart` (line 10): `commissioning(label: 'Komisioning', subtitle: 'Uji Fungsi Akhir (Go-Live)')`
  - `lib/features/monitoring/data/mappers/monitoring_mapper.dart` (line 36): `'OPERATIONAL' => 'Go Live'`
  - `lib/features/monitoring/data/datasources/monitoring_mock_datasource.dart` (line 19): `statusName: 'Go Live'`
  - `lib/features/stations/data/datasources/stations_mock_datasource.dart` (line 86): `StationStatus.live => const RefModel(id: 'OPERATIONAL', name: 'Go Live')`

### 2. Fitur Update Koordinat Saat di Lapangan
- **Tanggal**: 2026-12-24
- **Status**: Open (Pending)
- **Kategori**: Fitur Baru / Field Operations
- **Detail**:
  Penambahan fitur agar user/teknisi dapat melakukan update koordinat lokasi (latitude & longitude) ketika sedang berada di lapangan.

### 3. Theming Warna Status
- **Tanggal**: 2026-12-24
- **Status**: Open (Pending)
- **Kategori**: UI / Theming
- **Detail**:
  - **On Site**: Biru
  - **Go Live**: Hijau

### 4. Penambahan Linimasa di Halaman Detail untuk Role Perwakilan V-Green
- **Tanggal**: 2026-12-24
- **Status**: Open (Pending)
- **Kategori**: Fitur Baru / UI & Role Access
- **Detail**:
  Menambahkan bagian **linimasa (timeline)** pada halaman detail khusus untuk user dengan role **Perwakilan V-Green**.

### 5. Tampilan Web Responsif di Semua Perangkat
- **Tanggal**: 2026-12-24
- **Status**: Open (Pending)
- **Kategori**: UI / Responsive Layout
- **Detail**:
  Memastikan tampilan web responsif dan menyesuaikan dengan baik di semua ukuran perangkat (desktop, tablet, dan mobile).

### 6. Penghapusan Tahap "Konstruksi" pada Sesi Lapangan
- **Tanggal**: 2026-12-24
- **Status**: Open (Pending)
- **Kategori**: Sesi Lapangan / Domain & UI
- **Detail**:
  Menghapus (take out) tahap **Konstruksi** dari pilihan/alur tahap sesi lapangan.
- **Referensi Saat Ini di Codebase (`lib/`)**:
  - `lib/features/monitoring/domain/entities/monitoring_report.dart` (line 9): `construction(label: 'Konstruksi', subtitle: 'Progres Pemasangan Fisik')`
  - `lib/features/monitoring/data/mappers/monitoring_mapper.dart` (lines 119, 127): mapping `MonitoringFieldStage.construction` / `'CONSTRUCTION_PROGRESS'`
