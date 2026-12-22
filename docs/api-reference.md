# V-Green SSI Mobile API Reference (`/api/v1`)

> **Sumber Resmi**: https://dev.youseemobileled.com/api-docs/331053920967363510639212  
> **OpenAPI Spec**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/openapi ([`openapi.yaml`](./openapi.yaml))  
> **Disinkronkan pada**: 2026-12-19 (update BE terakhir: `2026-12-17`)

---

## Daftar Endpoint

| Layar / Modul | Method | Endpoint |
| --- | --- | --- |
| [Ikhtisar dan aturan umum](#umum) | `GET` | `/api/v1/app/version` |
| [Login dan sesi](#login) | `POST` | `/api/v1/auth/login` |
| [Login dan sesi](#login) | `POST` | `/api/v1/auth/refresh` |
| [Login dan sesi](#login) | `POST` | `/api/v1/auth/password` |
| [Login dan sesi](#login) | `POST` | `/api/v1/auth/logout` |
| [Login dan sesi](#login) | `GET` | `/api/v1/auth/me` |
| [Daftar penugasan](#penugasan) | `GET` | `/api/v1/assignments` |
| [Info stasiun](#detail-stasiun) | `GET` | `/api/v1/stations/{id}` |
| [Form monitoring](#form-monitoring) | `GET` | `/api/v1/checklist-slots` |
| [Form monitoring](#form-monitoring) | `POST` | `/api/v1/stations/{id}/inspections` |
| [Riwayat monitoring](#riwayat-monitoring) | `GET` | `/api/v1/inspections` |
| [Detail laporan dan revisi](#detail-laporan) | `GET` | `/api/v1/inspections/{id}` |
| [Detail laporan dan revisi](#detail-laporan) | `POST` | `/api/v1/inspections/{id}/resubmit` |
| [Jadwal monitoring](#jadwal) | `GET` | `/api/v1/schedules` |
| [Kontrak V-Green](#kontrak) | `GET` | `/api/v1/contracts` |
| [Kontrak V-Green](#kontrak) | `GET` | `/api/v1/contracts/{id}` |
| [Notifikasi dan push](#notifikasi) | `POST` | `/api/v1/devices` |
| [Notifikasi dan push](#notifikasi) | `DELETE` | `/api/v1/devices/{id}` |
| [Notifikasi dan push](#notifikasi) | `GET` | `/api/v1/notifications` |
| [Notifikasi dan push](#notifikasi) | `POST` | `/api/v1/notifications/{id}/read` |
| [Notifikasi dan push](#notifikasi) | `POST` | `/api/v1/notifications/read-all` |
| [Data master wilayah](#data-master) | `GET` | `/api/v1/provinces` |
| [Data master wilayah](#data-master) | `GET` | `/api/v1/cities` |

---

<a id="umum"></a>

# Ikhtisar dan aturan umum

**Layar**: Berlaku untuk semua layar  
**Terakhir diperbarui**: `2026-12-17`  
**URL Docs**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/umum

Panduan ini membagi API `v1` **per layar aplikasi**. Buka layar yang sedang Anda bangun, di sana
ada endpoint yang dipakai, contoh request dan response, error yang mungkin muncul, dan apa yang
harus dilakukan aplikasi. Setiap perubahan API dicatat di halaman **Perubahan** dan ikut tampil di
halaman layar yang terkena.

> 

Pembagian layar adalah saran dari sisi backend, bukan desain UI. Kalau aplikasi punya layar yang
berbeda, pakai halaman ini sebagai kamus endpoint.

## Mulai

|  |  |
| --- | --- |
| Base URL | `{HOST}/api/v1` |
| Host pengembangan | `http://127.0.0.1:8000` (server lokal); dari emulator Android `http://10.0.2.2:8000` |
| Host dev (server) | `https://dev.youseemobileled.com`, wajib `https` |
| Host produksi | belum tersedia |
| Coba langsung dari browser | menu **Uji API (YAML)** (`/openapi`) |
| Autentikasi | `Authorization: Bearer <token>` |
| Header wajib | `Accept: application/json` di setiap request |
| Akun uji | minta ke tim backend |

Jadikan host sebagai konfigurasi build. Jangan ditanam di kode.

## Alur utama aplikasi

1. Login, simpan token akses dan refresh token dengan aman. Token akses diperbarui lewat
`POST /auth/refresh` saat kedaluwarsa. (layar **Login**)

2. Daftarkan token FCM. (layar **Notifikasi**)

3. Unduh dan simpan untuk mode offline: slot foto, wilayah, penugasan, jadwal.

4. Sebelum mengisi laporan, ambil detail stasiun untuk daftar mesinnya.

5. Kirim laporan beserta 7 foto. (layar **Form Monitoring**)

6. Pantau hasil review lewat notifikasi atau detail laporan.

7. Kalau diminta revisi, kirim ulang. (layar **Detail Laporan**)

## Aturan umum

- Key `snake_case`. `id` berupa UUID string, kecuali yang disebut lain (mis. id slot foto).

- Waktu ISO 8601 UTC, mis. `2026-12-07T06:30:00+00:00`. Tanggal jadwal dan kontrak `YYYY-MM-DD`
menurut WIB.

- Key **selalu ada**. Nilai kosong dikirim `null`, daftar kosong `[]`.

- Di path dan field istilahnya `inspections`. Di layar aplikasi tampilkan sebagai **"Monitoring"**.

- **Abaikan field yang tidak dikenal.** Field opsional baru boleh ditambahkan kapan saja.

- Bentuk yang sudah ada **tidak berubah** tanpa pemberitahuan: tidak ada field yang dihapus,
diganti nama, atau berganti tipe. Yang bisa terjadi: endpoint baru dan field opsional baru.

## Bentuk response

```json
{ "success": true, "code": "ok", "message": "…", "data": {} }

{ "success": true, "code": "ok", "message": "…", "data": [],
  "meta": { "current_page": 1, "per_page": 20, "total": 42, "last_page": 3 } }

{ "success": false, "code": "validation_error", "message": "…", "data": null,
  "errors": { "stage": ["…"] } }
```

`data` berisi objeknya langsung, tanpa pembungkus tambahan. **Logika aplikasi membaca `code`**;
`message` (Bahasa Indonesia) hanya untuk ditampilkan.

## Kode error

| `code` | HTTP | Arti | Yang dilakukan aplikasi |
| --- | --- | --- | --- |
| `invalid_credentials` | 401 | email atau password salah | tampilkan pesan |
| `unauthenticated` | 401 | token tidak ada, salah, kedaluwarsa, atau dicabut | refresh sekali; gagal → ke layar login |
| `refresh_invalid` | 401 | refresh token tidak berlaku (hanya di `POST /auth/refresh`) | hapus token, ke layar login |
| `account_inactive` | 403 | akun dinonaktifkan | hapus token, ke layar login |
| `role_not_allowed` | 403 | role tidak boleh memakai aplikasi | hapus token, tampilkan pesan |
| `station_not_assigned` | 403 | stasiun bukan penugasan user | muat ulang penugasan |
| `forbidden` | 403 | akses ditolak, mis. laporan orang lain | tampilkan pesan |
| `not_found` | 404 | data tidak ada | muat ulang daftar |
| `validation_error` | 422 | isian salah, lihat `errors` | tandai field |
| `report_already_approved` | 422 | laporan yang sudah disetujui tidak bisa direvisi | muat ulang laporan |
| `too_many_requests` | 429 | batas percobaan | tunggu sesuai header `Retry-After` |

Response 5xx, atau 413 saat unggahan terlalu besar, bisa datang **tanpa** bentuk di atas. Tangani
sebagai kegagalan jaringan dan jangan paksa di-parse.

## Pagination

`/assignments`, `/inspections`, `/contracts`, `/notifications` menerima `?page=` dan `?per_page=`
(default 20, maksimum 100; nilai di luar rentang disesuaikan, bukan ditolak). Endpoint daftar
lainnya mengirim seluruh data tanpa `meta`.

## Role

Yang bisa login: `FIELD_VENDOR`, `ADMIN_SSI`, `DIRECTOR_SSI`.

| Data | `FIELD_VENDOR` | Admin / Direktur |
| --- | --- | --- |
| Stasiun | hanya yang ditugaskan ke organisasinya | semua |
| Laporan | hanya kirimannya sendiri | semua |
| Jadwal | hanya organisasinya | semua |
| Kontrak | semua kontrak; titik di dalamnya hanya penugasannya | semua |

## Objek bersama

```ts
Ref<T> = { id: T, name: string }
ApprovalRef = Ref<"PENDING_REVIEW"|"APPROVED"|"REVISION_REQUIRED">
Gps = { latitude: number|null, longitude: number|null, distance_meters: number|null }
```

Objek yang khas untuk satu layar (stasiun, laporan, jadwal, kontrak, notifikasi) ditulis di halaman
layar itu.

## Cek versi aplikasi

`GET /app/version`, **tanpa** token. Query param opsional: `?channel=apk|play` (default `apk`) yang menentukan isi `update_url`.

```json
{ "success": true, "code": "ok", "message": "…",
  "data": { "latest_version": "1.0.0", "latest_build": 1, "min_build": 1,
            "update_url": null, "release_notes": null } }
```

- Build terpasang `< min_build`: wajib update.
- Build terpasang `< latest_build`: tawarkan update.
- Error `422 validation_error` bila nilai `channel` tidak valid.

---

<a id="login"></a>

# Login dan sesi

**Layar**: Layar login, keluar, dan profil  
**Terakhir diperbarui**: `2026-12-17`  
**URL Docs**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/login

**Endpoint pada layar ini:**

- `POST /api/v1/auth/login`
- `POST /api/v1/auth/refresh`
- `POST /api/v1/auth/password`
- `POST /api/v1/auth/logout`
- `GET /api/v1/auth/me`

## Login

`POST /auth/login`, tanpa token. Maksimum **5 percobaan per menit** per email dan IP.

| Field |  |  |
| --- | --- | --- |
| `email` | wajib | format email; username tidak diterima |
| `password` | wajib |  |
| `device_name` | opsional | nama token, mis. model HP |

```bash
curl -X POST {HOST}/api/v1/auth/login \
  -H "Accept: application/json" -H "Content-Type: application/json" \
  -d '{"email":"petugas@contoh.id","password":"rahasia","device_name":"Samsung A15"}'
```

```json
{ "success": true, "code": "authenticated", "message": "…",
  "data": { "token": "12|abc…", "token_type": "Bearer",
            "refresh_token": "9f2c…(64 karakter)", "expires_in": 3600,
            "refresh_expires_in": 2592000,
            "user": { "id": "…", "name": "…", "email": "…", "role_id": "FIELD_VENDOR",
                      "role_name": "Vendor Lapangan", "organization": "PT Contoh",
                      "phone_number": null } } }
```

```ts
User = { id, name, email, role_id, role_name: string|null,
         organization: string|null, phone_number: string|null }
```

- `token`: token akses, berlaku **60 menit** (`expires_in` dalam detik). Kirim sebagai Bearer.

- `refresh_token`: berlaku **30 hari** (`refresh_expires_in`), **sekali pakai**. Dipakai hanya
untuk `POST /auth/refresh`, jangan dikirim ke endpoint lain.

- Simpan keduanya di penyimpanan aman (Keystore/EncryptedSharedPreferences). Angka di atas bisa
berubah dari server; pakai `expires_in` dari response, jangan ditanam di kode.

### Error yang mungkin muncul

| `code` | Kapan | Aplikasi |
| --- | --- | --- |
| `invalid_credentials` (401) | email atau password salah | tampilkan pesan |
| `validation_error` (422) | field kosong atau format salah | tandai field |
| `account_inactive` (403) | akun dinonaktifkan | tampilkan pesan |
| `role_not_allowed` (403) | role bukan vendor lapangan, Admin, atau Direktur (mis. perwakilan V-Green) | tampilkan pesan |
| `too_many_requests` (429) | lebih dari 5 percobaan per menit | tunggu `Retry-After` detik |

## Memperbarui token

`POST /auth/refresh`, **tanpa** Bearer. Maksimum 10 per menit per IP.

```bash
curl -X POST {HOST}/api/v1/auth/refresh \
  -H "Accept: application/json" -H "Content-Type: application/json" \
  -d '{"refresh_token":"9f2c…"}'
```

Response sama persis dengan login (`token`, `token_type`, `refresh_token`, `expires_in`,
`refresh_expires_in`, `user`), `code: authenticated`. **Ganti kedua token yang tersimpan**:
token akses dan refresh token lama langsung tidak berlaku.

Alur yang disarankan:

1. Request mana pun dijawab `401 unauthenticated` → panggil refresh **satu kali**, lalu ulangi
request asalnya dengan token baru.

2. Refresh dijawab 401 → hapus token, ke layar login.

3. Jangan memanggil refresh bersamaan dari beberapa request. Antrekan request yang menunggu
sampai satu refresh selesai.

4. Bila respons refresh hilang (timeout), boleh mengulang dengan refresh token yang sama dalam
**30 detik**. Di luar itu server menganggapnya pencurian dan mencabut sesi.

| `code` | Kapan | Aplikasi |
| --- | --- | --- |
| `refresh_invalid` (401) | refresh token salah, kedaluwarsa, sudah dipakai, atau sesinya dicabut | hapus token, ke layar login |
| `account_inactive` (403) | akun dinonaktifkan | hapus token, ke layar login |
| `role_not_allowed` (403) | role tidak boleh memakai aplikasi | hapus token, tampilkan pesan |
| `validation_error` (422) | `refresh_token` kosong | — |
| `too_many_requests` (429) | lebih dari 10 per menit | tunggu `Retry-After` detik |

### Sesi dan perangkat

- Setiap login membuat **sesi sendiri**. Satu akun boleh aktif di **5 perangkat**; login ke-6
mencabut sesi terlama.

- Sesi seluruh perangkat dicabut bila akun dinonaktifkan, admin mereset kata sandi, atau
pengguna mengganti kata sandinya.

## Lupa kata sandi

Tidak ada API. Tombol "Lupa kata sandi?" menampilkan pesan **"Hubungi admin PT SSI untuk mereset kata sandi."** Admin mereset dari web; reset itu mencabut semua sesi akun tersebut, jadi petugas login ulang dengan kata sandi sementara dari admin.

## Ganti kata sandi sendiri

`POST /auth/password`, dengan token. Maksimum **5 percobaan per menit**. Sesi perangkat ini tetap berlaku; sesi di perangkat lain dicabut.

| Field | | |
| --- | --- | --- |
| `current_password` | wajib | kata sandi saat ini (salah → `422` key `current_password`) |
| `password` | wajib | minimal 8 karakter, harus berbeda dari kata sandi saat ini |
| `password_confirmation` | wajib | harus sama dengan `password` |

Response sukses `200`: `data: null`, `code: password_changed`.

| `code` | Kapan | Aplikasi |
| --- | --- | --- |
| `unauthenticated` (401) | token tidak valid / kedaluwarsa | refresh sekali; gagal → ke layar login |
| `account_inactive` / `role_not_allowed` (403) | akun dinonaktifkan / role tidak diizinkan | hapus token, ke layar login |
| `validation_error` (422) | `current_password` salah atau aturan validasi gagal | tandai field |
| `too_many_requests` (429) | lebih dari 5 percobaan per menit | tunggu `Retry-After` detik |

## Keluar

`POST /auth/logout` dengan token. Body opsional `{ "device_token": "<token FCM>" }` supaya
perangkat itu berhenti terdaftar untuk push. Response `data: null`, `code: logged_out`.
Sesi perangkat ini (token akses dan refresh token) dicabut; perangkat lain tetap login.

## Profil / cek sesi

`GET /auth/me` mengembalikan objek `User`. Pakai untuk memastikan token masih berlaku saat
aplikasi dibuka.

## Sesi berakhir di tengah jalan

Di endpoint **mana pun**:

- `unauthenticated` (401): token kedaluwarsa, dicabut, atau tidak valid. Coba refresh sekali
(lihat **Memperbarui token**); bila gagal, ke layar login.

- `account_inactive` (403): akun dinonaktifkan **setelah** token terbit. Token lama ikut ditolak.
Hapus token dan ke layar login.

---

<a id="penugasan"></a>

# Daftar penugasan

**Layar**: Beranda, daftar stasiun yang ditugaskan  
**Terakhir diperbarui**: `2026-12-11`  
**URL Docs**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/penugasan

**Endpoint pada layar ini:**

- `GET /api/v1/assignments`

## Daftar stasiun penugasan

`GET /assignments`, dengan token. Dipaginasi (`?page=`, `?per_page=`, default 20, maksimum 100).

| Query (opsional) | Isi |
| --- | --- |
| `search` | teks, maks 100 karakter. Cocok sebagian, tanpa beda huruf besar-kecil, pada `code`, `name`, atau nama kota. Kosong atau spasi saja diabaikan |
| `status` | `OPERATIONAL`, `CONSTRUCTION`, atau `ON_HOLD` |

Contoh: `GET /assignments?search=bekasi&status=OPERATIONAL&page=1`.

- `FIELD_VENDOR`: hanya stasiun yang ditugaskan ke **organisasinya**.

- Admin dan Direktur: semua stasiun.

```json
{ "success": true, "code": "ok", "message": "…",
  "data": [ { "id": "…", "code": "VG-BKS-00001", "name": "Stasiun Bekasi 1",
              "facility_type": { "id": "EVCS", "name": "EVCS" },
              "status": { "id": "OPERATIONAL", "name": "Go Live" },
              "coordinates": { "latitude": -6.2383, "longitude": 106.9756 },
              "address": "Jl. …", "province_id": "…", "city_id": "…",
              "province": "Jawa Barat", "city": "Bekasi",
              "power_capacity_kw": 120, "socket_types": "CCS2", "slot_count": 4,
              "operational_hours": "24 jam", "vendor_name": "PT Contoh",
              "landlord_type": { "id": "SWASTA", "name": "Swasta" },
              "latest_inspection": null } ],
  "meta": { "current_page": 1, "per_page": 20, "total": 1, "last_page": 1,
            "status_counts": { "OPERATIONAL": 1, "CONSTRUCTION": 0, "ON_HOLD": 0 } } }
```

```ts
StationRef = {
  id, code, name,
  facility_type: Ref<"EVCS"|"BSS"|"COMBINED">,
  status: Ref<"OPERATIONAL"|"CONSTRUCTION"|"ON_HOLD">,
  coordinates: { latitude: number, longitude: number },
  address, province_id: string|null, city_id: string|null,
  province: string|null, city: string|null
}

StationSummary = StationRef & {
  power_capacity_kw: number|null, socket_types: string|null, slot_count: number,
  operational_hours: string|null, vendor_name: string|null,
  landlord_type: Ref<"SWASTA"|"PEMERINTAH">,
  latest_inspection: { id, stage, approval_status: ApprovalRef,
                       submitted_at: string|null, rejection_reason: string|null } | null
}
```

### Catatan

- 
**`meta.status_counts`** selalu memuat ketiga status (nilai 0 bila kosong). Angkanya mengikuti
`search` tetapi **tidak** mengikuti `status`, jadi chip filter tetap menunjukkan jumlah semua status
saat salah satunya dipilih. Tanpa `search`, pakai angka ini untuk Beranda.

- 
`meta.total` adalah jumlah hasil setelah semua filter.

- 
`landlord_type` juga ikut di `ScheduleStation`, `StationDetail`, dan stasiun di detail kontrak,
karena semuanya turunan `StationSummary`.

- 
**Logika memakai `status.id`**, bukan `status.name`. Nama status adalah label tampilan dan bisa
berganti (lihat halaman Perubahan). Id tetap `OPERATIONAL`, `CONSTRUCTION`, `ON_HOLD`.

- 
`province` dan `city` bernilai `null` untuk stasiun yang belum diberi wilayah.

- 
`latest_inspection` memberi tahu apakah ada laporan yang `REVISION_REQUIRED`. Tampilkan sebagai
penanda di daftar.

- 
Stasiun yang baru ditugaskan memicu notifikasi `station_assigned` (lihat layar Notifikasi).
Muat ulang daftar saat menerimanya.

### Mode offline

Simpan hasilnya lokal dan muat ulang saat ada koneksi. Tidak ada endpoint sinkronisasi khusus.

### Error

Error umum `unauthenticated`, `account_inactive`, `role_not_allowed`, ditambah `422 validation_error`
bila `status` tidak dikenal atau `search` lebih dari 100 karakter (key di `errors`: `status`, `search`).

---

<a id="detail-stasiun"></a>

# Info stasiun

**Layar**: Bottom sheet dari daftar penugasan  
**Terakhir diperbarui**: `2026-12-11`  
**URL Docs**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/detail-stasiun

**Endpoint pada layar ini:**

- `GET /api/v1/stations/{id}`

## Tampilan yang disarankan

Tidak perlu layar terpisah. Tampilkan info stasiun sebagai **bottom sheet** saat stasiun diketuk
di daftar penugasan, atau sebagai **bagian atas form monitoring**. Isinya cukup:

1. Kode, nama, status (`status.id`), alamat, dan tombol **Navigasi** ke Google Maps dari
`latitude`/`longitude`.

2. **Kontak pemilik lahan** (`landlord_name`, `landlord_phone`) dengan tombol telepon atau
WhatsApp. Sembunyikan bila `null`.

3. **Daftar mesin** ringkas: nama, merek, jumlah gun/slot. Daftar ini jadi isian kondisi per
mesin di form.

4. Status laporan terakhir dari `latest_inspection` (sudah ada di daftar penugasan). Bila
`REVISION_REQUIRED`, beri tombol ke **Detail laporan** untuk mengirim revisi.

5. Opsional: riwayat laporan stasiun ini lewat `GET /inspections?station_id=…`
(halaman **Riwayat monitoring**).

Semua data di atas sudah tersedia; tidak ada endpoint tambahan.

## Detail stasiun

`GET /stations/{id}`, dengan token. Panggil sebelum membuka form monitoring: daftar `machines`
dipakai untuk mengisi `machine_conditions` di laporan.

```ts
StationDetail = StationSummary & {          // StationSummary: lihat halaman Daftar penugasan
  status: Ref & { color_code: string|null },
  postal_code: string|null,
  landlord_name: string|null, landlord_phone: string|null,
  machines: Machine[]
}

Machine = { id, name, brand, model_series, serial_number, power_capacity_kw: number|null,
            socket_types, slot_or_gun_count: number, status }
```

### Aturan akses

- Stasiun yang **bukan penugasan** user lapangan → 403 `station_not_assigned`.

- Stasiun tidak ada → 404 `not_found`.

- `landlord_name` dan `landlord_phone` hanya terisi untuk Admin, Direktur, dan vendor yang
ditugaskan ke stasiun itu; selain itu `null`.

> 

`landlord_name` dan `landlord_phone` adalah **data pribadi** pemilik lahan. Jangan tulis ke log
atau laporan crash.

### Catatan

- Logika memakai `status.id`. `status.name` adalah label dan bisa berganti.

- Simpan detail stasiun (beserta mesinnya) untuk mode offline, supaya form monitoring bisa dibuka
tanpa koneksi.

### Error

`station_not_assigned` (403), `not_found` (404), selain error umum.

---

<a id="form-monitoring"></a>

# Form monitoring

**Layar**: Mengisi dan mengirim laporan monitoring beserta 7 foto  
**Terakhir diperbarui**: `2026-12-11`  
**URL Docs**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/form-monitoring

**Endpoint pada layar ini:**

- `GET /api/v1/checklist-slots`
- `POST /api/v1/stations/{id}/inspections`

## Slot foto

`GET /checklist-slots`, **tanpa token**. Ambil daftarnya dari sini, jangan ditanam di kode.

```ts
ChecklistSlot = { id: string, category: string, label: string,
                  description: string|null, is_required: boolean }
```

Saat ini ada tujuh slot, semuanya wajib: `LAHAN_DEPAN`, `LAHAN_SAMPING`, `LAHAN_AKSES`,
`MESIN_DEPAN`, `MESIN_BELAKANG`, `PANEL_DEPAN`, `PANEL_BELAKANG`. Simpan untuk mode offline.

## Kirim laporan

`POST /stations/{id}/inspections` dengan `multipart/form-data`. Hanya untuk stasiun yang
ditugaskan ke user (selain itu 403 `station_not_assigned`). Sukses: HTTP **201**,
`code: inspection_submitted`, `data` berupa `InspectionSummary` (lihat layar Riwayat Monitoring).
Kiriman ulang dengan `client_ref` yang sama: HTTP **200**, `code: inspection_already_submitted`,
`data` laporan yang sudah ada (bentuk sama). Perlakukan keduanya sebagai berhasil.

### Field laporan

| Field | Wajib | Aturan |
| --- | --- | --- |
| `stage` | ya | `INITIAL_SURVEY` | `CONSTRUCTION_PROGRESS` | `COMMISSIONING` | `ROUTINE_PERIODIC` |
| `overall_condition` | tidak | `BAIK` | `CUKUP` | `RUSAK_RINGAN` | `RUSAK_BERAT`. Kosong dianggap `BAIK` |
| `physical_condition` | tidak | teks, maks 2000 |
| `electrical_condition` | tidak | teks, maks 2000 |
| `issues_found[]` | tidak | array teks, tiap item maks 255 |
| `machine_conditions[]` | **ya, bila stasiun punya mesin** | tepat satu item untuk **setiap mesin aktif** di `machines[]` (semua status, termasuk `OFFLINE`). Stasiun tanpa mesin: boleh tidak dikirim |
| `machine_conditions[i][machine_id]` | per item | mesin milik stasiun ini (`machines[].id` dari detail stasiun), tidak boleh ganda |
| `machine_conditions[i][condition]` | per item | empat nilai yang sama dengan `overall_condition` |
| `machine_conditions[i][notes]` | tidak | maks 1000 |
| `latitude`, `longitude` | tidak | posisi petugas saat submit; server menghitung `distance_meters` ke titik stasiun |
| `notes` | tidak | maks 2000 |
| `client_ref` | tidak, tapi kirim selalu | UUID yang dibuat aplikasi **sekali saat form dibuka**, dipakai ulang di setiap percobaan kirim laporan yang sama. Lihat "Mode offline" |
| `schedule_id` | tidak | id jadwal yang dibuka petugas (`GET /schedules`). Dipakai bila jadwal milik organisasi petugas, memuat stasiun ini, dan tanggalnya tidak di masa depan; selain itu diabaikan tanpa error |

Karena `overall_condition` yang kosong menjadi `BAIK`, sebaiknya aplikasi **mewajibkan petugas
memilih** kondisi.

### Field foto, satu set per slot

| Field | Wajib | Aturan |
| --- | --- | --- |
| `photo_<SLOT_ID>` | ya | JPEG, PNG, atau WEBP, maks 10 MB |
| `lat_<SLOT_ID>`, `lng_<SLOT_ID>` | tidak, tapi kirim selalu | lat −12.0 s.d. 7.0, lng 94.0 s.d. 142.0 |
| `taken_at_<SLOT_ID>` | tidak, tapi kirim selalu | waktu foto diambil, UTC |

> 

**Selalu kirim GPS dan waktu tiap foto.** Kalau `lat_`/`lng_` kosong, server memakai
`latitude`/`longitude` laporan, dan kalau itu juga kosong memakai **koordinat stasiun**,
sehingga foto tampak diambil tepat di lokasi. Kalau `taken_at_` kosong, dipakai waktu unggah.

- **Ketujuh slot wajib** lengkap. Kurang satu → 422.

- `photo_url` dan base64 ditolak. Format `photos[i][…]` dipakai form web; aplikasi tidak memakainya.

- **Wajib kompres foto di perangkat** sebelum mengirim: sisi terpanjang ≤ 1920 px, JPEG kualitas
±80, target ≤ 1 MB per foto. Server masih menerima sampai 10 MB, tapi tujuh foto besar membuat
unggahan lambat dan boros kuota. Kompresi biasanya membuang EXIF, jadi GPS dan waktu tetap dikirim
lewat `lat_`/`lng_`/`taken_at_`. Pakai timeout unggah yang longgar.

- **Kondisi per mesin wajib lengkap.** Tampilkan satu kartu per mesin dari `machines[]` pada
`GET /stations/{id}` dan wajibkan petugas memilih kondisi untuk setiap kartu sebelum tombol kirim
aktif. Ambil ulang detail stasiun sebelum membuka form, karena admin bisa menambah atau menghapus mesin.

- Mesin ada di lokasi tetapi tidak ada di daftar: tulis di `notes`, admin yang menambahkan.
Mesin di daftar tetapi tidak ada di lokasi: pilih `RUSAK_BERAT` dan tulis "mesin tidak ada di lokasi"
di `notes` mesin itu.

```bash
curl -X POST {HOST}/api/v1/stations/{ID}/inspections \
  -H "Accept: application/json" -H "Authorization: Bearer {TOKEN}" \
  -F stage=ROUTINE_PERIODIC -F overall_condition=CUKUP \
  -F latitude=-6.2001 -F longitude=106.8166 \
  -F client_ref=6f1c2a9e-3b7d-4c51-9a0e-2d8f4b6c1e73 -F schedule_id={SCHEDULE_ID} \
  -F "issues_found[]=Lampu panel mati" \
  -F "machine_conditions[0][machine_id]={MACHINE_ID}" \
  -F "machine_conditions[0][condition]=BAIK" \
  -F photo_LAHAN_DEPAN=@lahan_depan.jpg \
  -F lat_LAHAN_DEPAN=-6.2001 -F lng_LAHAN_DEPAN=106.8166 \
  -F taken_at_LAHAN_DEPAN=2026-12-07T06:30:00Z
  # …ulangi untuk enam slot lainnya
```

### Error validasi (422 `validation_error`)

Key di `errors`:

| Key | Arti |
| --- | --- |
| `photo_<SLOT_ID>` | berkas slot itu bermasalah (format, ukuran) |
| `photos` | slot kurang atau ganda |
| `machine_conditions` | ada mesin aktif yang belum dinilai; pesan menyebut namanya, mis. "Kondisi mesin belum diisi: DC Fast Charger 02." Ambil ulang detail stasiun |
| `machine_conditions.<i>.<field>` | `machine_id` bukan mesin stasiun ini (termasuk mesin yang sudah dihapus), ganda, atau `condition` di luar empat nilai |
| `client_ref` | bukan UUID, atau sudah dipakai petugas ini untuk stasiun lain |
| `stage`, `overall_condition`, … | field laporan |

### Penting untuk mode offline

- **Kirim ulang dengan aman memakai `client_ref`.** Buat UUID saat form dibuka, simpan bersama draf,
dan kirim ulang dengan nilai yang sama sampai menerima 201 atau 200. Server tidak akan membuat
laporan kedua. Buat UUID **baru** hanya untuk laporan baru. `client_ref` hanya dicocokkan dengan
laporan petugas yang sama.

- **Kirim `schedule_id` bila form dibuka dari jadwal.** Laporan yang baru terkirim beberapa hari
kemudian tetap tercatat di jadwal itu, tanpa batas hari. Tanpa `schedule_id`, server mencocokkan
dari tanggal diterima (WIB), sehingga laporan yang terlambat tercatat di luar jadwal.

- **`submitted_at` tetap waktu server menerima laporan**, bukan waktu foto diambil.

- Submit tetap diterima apa pun hasil pencocokan jadwalnya. `schedule_id` yang dipakai server
terlihat di respons.

### Error

`station_not_assigned` (403), `validation_error` (422), `too_many_requests` (429), selain error
umum. Respons 413 (unggahan terlalu besar) bisa datang tanpa bentuk standar.

---

<a id="riwayat-monitoring"></a>

# Riwayat monitoring

**Layar**: Daftar laporan monitoring yang pernah dikirim  
**Terakhir diperbarui**: `2026-12-11`  
**URL Docs**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/riwayat-monitoring

**Endpoint pada layar ini:**

- `GET /api/v1/inspections`

## Daftar laporan

`GET /inspections`, dengan token. Dipaginasi, **terbaru dulu**.

- `FIELD_VENDOR`: laporan yang dikirim petugas **dari organisasi yang sama** (termasuk kirimannya
sendiri). Petugas tanpa organisasi hanya melihat kirimannya sendiri.

- Admin dan Direktur: semua laporan.

Filter opsional:

| Query | Nilai |
| --- | --- |
| `status` | `PENDING_REVIEW` | `APPROVED` | `REVISION_REQUIRED` |
| `stage` | `INITIAL_SURVEY` | `CONSTRUCTION_PROGRESS` | `COMMISSIONING` | `ROUTINE_PERIODIC` |
| `station_id` | id stasiun |

```ts
InspectionSummary = {
  id, station_id, schedule_id: string|null, client_ref: string|null,
  station_code, station: StationRef,
  stage, overall_condition, approval_status: ApprovalRef,
  photos_count: number, distance_meters: number|null,
  submitted_at: string|null, reviewed_at: string|null, rejection_reason: string|null,
  submitted_by: { id, name } | null,              // pengirim asli, tetap walau revisi dikirim rekan
  schedule: { id, date: "YYYY-MM-DD" } | null,     // jadwal asal; null = di luar jadwal
  first_submitted_at: string|null,                 // kiriman pertama, tidak berubah saat resubmit
}
```

`StationRef` dijelaskan di halaman Daftar penugasan.

### Layar ini dan layar Jadwal

Tampilan per tanggal ("Belum dimonitor", "4 Titik") dibangun dari `GET /schedules` (lihat halaman
Jadwal monitoring), bukan dari endpoint ini. Laporan yang dikirim di luar jadwal
(`schedule_id = null`) tidak muncul di tampilan jadwal; pakai `GET /inspections` kalau perlu
menampilkannya.

### Revisi

Revisi adalah kelanjutan laporan yang sama, bukan laporan baru:

- Laporan yang direvisi lalu dikirim ulang di hari lain **tetap** tampil di tanggal jadwal asalnya,
dengan status terbarunya. Ia tidak mengisi jadwal di hari pengiriman ulang; jadwal hari itu tetap
butuh laporan baru.

- Revisi tidak punya batas waktu.

- Daftar "Perlu revisi" tanpa filter tanggal: `GET /inspections?status=REVISION_REQUIRED`. Jumlah
untuk banner: `meta.total`.

- Rekan satu organisasi boleh membuka dan mengirim ulang revisi. Pengirim asli (`submitted_by`) tetap
tercatat.

### Catatan

- `approval_status.id`: `PENDING_REVIEW` (belum direview), `APPROVED`, `REVISION_REQUIRED`
(isi `rejection_reason` ditampilkan ke petugas).

- `schedule_id = null` berarti laporan dikirim **di luar jadwal**. Nilainya ditetapkan sekali saat
submit pertama dan tidak berubah saat resubmit.

- **Review bersifat monitoring saja.** Laporan yang disetujui atau diminta revisi tidak mengubah
status stasiun.

- Pakai `?station_id=` untuk mengecek apakah laporan sudah terkirim sebelum mengirim ulang setelah
koneksi putus (lihat layar Form Monitoring).

### Error

Hanya error umum.

---

<a id="detail-laporan"></a>

# Detail laporan dan revisi

**Layar**: Melihat satu laporan, fotonya, dan mengirim revisi  
**Terakhir diperbarui**: `2026-12-11`  
**URL Docs**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/detail-laporan

**Endpoint pada layar ini:**

- `GET /api/v1/inspections/{id}`
- `POST /api/v1/inspections/{id}/resubmit`

## Detail laporan

`GET /inspections/{id}`, dengan token. User lapangan boleh membuka laporan petugas **dari
organisasi yang sama** (termasuk miliknya sendiri) dan mengirim ulang revisinya; laporan organisasi
lain → 403 `forbidden`. Petugas tanpa organisasi hanya laporannya sendiri. Tidak ada → 404 `not_found`.

```ts
InspectionDetail = {
  id, schedule_id: string|null, station: StationRef,
  stage, overall_condition,
  physical_condition: string|null, electrical_condition: string|null,
  issues_found: string[],
  machine_conditions: { machine_id: string|null, condition: string|null, notes: string|null }[],
  submission_gps: Gps,
  approval_status: ApprovalRef,
  submitted_at: string|null, reviewed_at: string|null, reviewed_by: string|null,
  notes: string|null, rejection_reason: string|null,
  submitted_by: { id, name } | null,              // pengirim asli, tetap walau revisi dikirim rekan
  schedule: { id, date: "YYYY-MM-DD" } | null,     // jadwal asal; null = di luar jadwal
  first_submitted_at: string|null,                 // kiriman pertama, tidak berubah saat resubmit
  photos: InspectionPhoto[]
}

InspectionPhoto = { id, slot_id, slot_label, photo_url, is_approved: boolean,
                    reviewer_notes: string|null, gps_tag: Gps, taken_at: string|null }
```

### Foto butuh token

`photo_url` dan semua berkas di `/storage/...` **butuh header `Authorization: Bearer <token>`**.
Pasang header itu juga di image loader (Coil, Glide, `cached_network_image`). Tanpa header, gambar
ditolak.

**Belum ada penanda foto mana yang harus diganti.** Semua foto bernilai `is_approved: false` dengan
`reviewer_notes` berisi teks tunggu ("Menunggu verifikasi…") sampai laporan disetujui; saat disetujui
semuanya jadi `true`. Jangan memakai kedua field ini untuk menyorot foto yang salah. Foto yang perlu
diganti hanya disebut di `rejection_reason`.

Saat revisi, tampilkan foto lama di setiap slot (form tidak dimulai kosong). Petugas cukup mengganti
foto yang diminta.

## Kirim revisi

`POST /inspections/{id}/resubmit`, `multipart/form-data`. Field sama dengan layar Form Monitoring,
tetapi **semuanya opsional**. Sukses: `code: inspection_resubmitted`, `data` berupa
`InspectionSummary`.

- Field yang tidak dikirim memakai nilai lama, **kecuali** `latitude`/`longitude`: kirim lagi.

- Kirim hanya foto yang diganti. **Setelah digabung dengan foto lama**, semua slot wajib terisi.

- Laporan `APPROVED` ditolak dengan 422 `report_already_approved`. Muat ulang laporannya.

- `schedule_id` tidak berubah saat resubmit.

- `machine_conditions`: bila dikirim, harus lengkap untuk semua mesin aktif **saat ini**. Bila tidak
dikirim, nilai lama dipakai hanya jika masih lengkap; kalau admin menambah mesin sejak laporan
dikirim, resubmit ditolak 422 `machine_conditions` sampai mesin baru ikut dinilai.

- Kesalahan foto datang sebagai 422 `validation_error` dengan key `photo_<SLOT_ID>` atau `photos`.

### Error

`forbidden` (403), `not_found` (404), `validation_error` (422), `report_already_approved` (422),
selain error umum.

---

<a id="jadwal"></a>

# Jadwal monitoring

**Layar**: Jadwal kunjungan per tanggal dan progres pelaporannya  
**Terakhir diperbarui**: `2026-12-11`  
**URL Docs**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/jadwal

**Endpoint pada layar ini:**

- `GET /api/v1/schedules`

## Jadwal

`GET /schedules`, dengan token. Tanpa pagination.

| Query | Aturan |
| --- | --- |
| `from`, `to` | `YYYY-MM-DD`. Tanpa keduanya: hari ini sampai +6 hari. Kalau hanya satu diisi, rentangnya 7 hari |

Rentang maksimum **31 hari**. Lebih dari itu, atau `from > to`, → 422 `validation_error`.
Urutan: `date`, lalu nama area.

- `FIELD_VENDOR`: hanya jadwal organisasinya.

- Admin dan Direktur: semua jadwal.

```ts
Schedule = {
  id, date: "YYYY-MM-DD", notes: string|null,
  area: { id: string|null, name: string },   // id null kalau area sudah dihapus
  progress: { total: number, reported: number },
  stations: ScheduleStation[]
}

ScheduleStation = StationSummary & {
  scheduled_report: {
    id, approval_status: ApprovalRef,
    submitted_at,                       // kiriman terakhir (berubah saat dikirim ulang)
    first_submitted_at,                 // kiriman pertama, tidak berubah
    reviewed_at: string|null,
    rejection_reason: string|null       // catatan revisi admin
  } | null
}
```

`StationSummary` dijelaskan di halaman Daftar penugasan.

### Cara membaca

- Jadwal = satu tanggal (WIB) + satu organisasi vendor + satu area. Satu vendor boleh punya lebih
dari satu jadwal di tanggal yang sama.

- `scheduled_report` = laporan organisasi itu untuk titik tersebut **di jadwal ini**. `null` berarti
titik itu belum dimonitor. Laporan yang direvisi lalu dikirim ulang di hari lain tetap menempel di
jadwal asalnya; ia tidak mengisi jadwal di hari pengiriman ulang.

- `progress.reported` = jumlah titik yang `scheduled_report`-nya tidak `null`.

- Admin bisa mengubah titik di dalam jadwal. Saat itu terjadi, notifikasi `schedule_assigned`
dikirim (lihat layar Notifikasi); muat ulang jadwal.

- Tidak ada yang melarang mengirim laporan di luar jadwal; laporannya hanya ditandai
`schedule_id: null`.

### Mode offline

Simpan hasilnya untuk **7 hari ke depan**. Tidak ada endpoint sinkronisasi khusus.

### Error

`validation_error` (422) untuk rentang tanggal tidak valid, selain error umum.

## Sesi jadwal per status

`GET /schedule-sessions`, dengan token. Dipakai untuk empat tab di layar Jadwal: **Menunggu**,
**Belum direview**, **Revisi**, **Disetujui**. Satu baris = satu titik di satu jadwal. Dipaginasi.
`GET /schedules` di atas tetap untuk kalender dan mode offline.

| Query | Aturan |
| --- | --- |
| `status` | `WAITING`, `PENDING_REVIEW`, `REVISION_REQUIRED`, `APPROVED`. Kosong = semua. Nilai lain → 422 `validation_error` |
| `search` | kode, nama, atau kota titik |
| `page`, `per_page` | seperti Daftar penugasan (default 20, maksimum 100) |

```ts
ScheduleSession = {
  key: string,                         // "<schedule_id>:<station_id>", unik, cocok untuk key list
  schedule_id: string,
  schedule_date: "YYYY-MM-DD",         // WIB
  vendor_organization: string,
  area_name: string,
  station: StationSummary,
  days_overdue: number | null,         // hanya tab Menunggu; 0 = jadwal hari ini
  report: {                            // null hanya di tab Menunggu
    id, approval_status: ApprovalRef,
    submitted_at, first_submitted_at,
    reviewed_at: string|null,
    rejection_reason: string|null
  } | null
}

meta = { current_page, per_page, total, last_page,
         counts: { all, waiting, pending_review, revision_required, approved } }
```

- `meta.counts` dihitung dari semua baris milik akun, **tidak** terpengaruh `status` dan `search`.
- Tab **Revisi** (`REVISION_REQUIRED`) tidak dibatasi tanggal; tab **Menunggu** (`WAITING`) dibatasi 30 hari ke belakang.
- Urutan: tab Menunggu `days_overdue` menurun, lalu kode titik. Tab lain dan tanpa `status`: `schedule_date` menurun, lalu kode titik.

---

<a id="kontrak"></a>

# Kontrak V-Green

**Layar**: Daftar kontrak dan rekap titiknya (baca saja)  
**Terakhir diperbarui**: `2026-12-11`  
**URL Docs**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/kontrak

**Endpoint pada layar ini:**

- `GET /api/v1/contracts`
- `GET /api/v1/contracts/{id}`

## Daftar kontrak

`GET /contracts`, dengan token. Dipaginasi. Semua user bertoken melihat **semua** kontrak beserta
rekapnya. Urutan: `end_date` naik. Hanya baca.

| Query | Nilai |
| --- | --- |
| `status` | `UPCOMING` | `ACTIVE` | `EXPIRING` | `EXPIRED` |
| `type` | `SWASTA` | `PEMERINTAH` |
| `search` | nomor atau judul kontrak |

Nilai yang tidak dikenal **diabaikan**, bukan ditolak.

```ts
ContractSummary = {
  id, contract_number, title,
  contract_type: "SWASTA"|"PEMERINTAH",
  signed_date: "YYYY-MM-DD"|null, start_date: "YYYY-MM-DD", end_date: "YYYY-MM-DD",
  status: "UPCOMING"|"ACTIVE"|"EXPIRING"|"EXPIRED",   // dihitung server (WIB), sama dengan web
  recap: { total: number, evcs: number, bss: number, combined: number, operational: number },
  agreed: { evcs: number, bss: number }               // jumlah titik disepakati; kontrak lama 0
}
```

## Detail kontrak

`GET /contracts/{id}`. Tidak ada → 404 `not_found`.

```ts
ContractDetail = ContractSummary & { stations: StationSummary[] }   // tanpa pagination
```

`StationSummary` dijelaskan di halaman Daftar penugasan.

### Catatan

- `stations`: Admin dan Direktur menerima semua titik kontrak; **user lapangan hanya titik yang
ditugaskan kepadanya** (boleh `[]`). Karena itu `recap.total` bisa lebih besar dari panjang
`stations`.

- `recap` menghitung **semua** titik kontrak. Titik `COMBINED` ikut dihitung di `evcs` dan `bss`.

- `agreed` adalah target titik di kontrak; `recap` adalah titik yang sudah ada di sistem. Keduanya
bisa berbeda, dan itu wajar.

- **Tidak pernah dikirim:** berkas atau PDF kontrak, catatan kontrak, data pemilik lahan.

### Error

`not_found` (404), selain error umum.

---

<a id="notifikasi"></a>

# Notifikasi dan push

**Layar**: Daftar notifikasi, tanda baca, dan pendaftaran token FCM  
**Terakhir diperbarui**: `2026-12-11`  
**URL Docs**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/notifikasi

**Endpoint pada layar ini:**

- `POST /api/v1/devices`
- `DELETE /api/v1/devices/{id}`
- `GET /api/v1/notifications`
- `POST /api/v1/notifications/{id}/read`
- `POST /api/v1/notifications/read-all`

> 

**Pengiriman push (FCM) belum aktif.** Pendaftaran token sudah jalan, tetapi server belum
mengirim FCM, dan project Firebase belum ditetapkan. Sementara ini ambil notifikasi lewat
`GET /notifications`. Halaman Perubahan akan mencatat saat push aktif.

## Daftarkan token perangkat

`POST /devices`, dengan token.

| Field | Wajib | Aturan |
| --- | --- | --- |
| `token` | ya | token FCM, maks 255 |
| `platform` | ya | `android` | `ios` |
| `device_name` | tidak | maks 100 |

```ts
DeviceToken = { id, token, platform: "android"|"ios", device_name: string|null, last_used_at: string|null }
```

- Panggil **setiap login** dan setiap kali FCM memberi token baru.

- Token yang sama pindah ke user yang terakhir login.

- Simpan `id` dari response: `DELETE /devices/{id}` memakai **id itu, bukan token FCM**.

## Daftar notifikasi

`GET /notifications`, dipaginasi. `meta.unread_count` berisi jumlah yang belum dibaca (untuk
badge).

```ts
Notification = { id, type, title, body, data: object, read_at: string|null, created_at: string }
```

| Aksi | Endpoint | `code` |
| --- | --- | --- |
| Tandai satu dibaca | `POST /notifications/{id}/read` → `Notification` | `notification_read` |
| Tandai semua dibaca | `POST /notifications/read-all` → `null` | `notifications_read_all` |

Notifikasi milik user lain dijawab **404** `not_found`, sama dengan yang tidak ada.

## Jenis notifikasi

| `type` | Saat | Isi `data` selain `type`, `title`, `body` |
| --- | --- | --- |
| `station_assigned` | stasiun ditugaskan ke organisasi | `station_id`, `station_code`, `station_name` |
| `schedule_assigned` | jadwal dibuat atau titiknya berubah | `schedule_id`, `date`, `area_name` |
| `inspection_approved` | laporan disetujui | `station_id`, `station_code`, `station_name`, `report_id`, `approval_status_id`, `rejection_reason` (null) |
| `inspection_revision_required` | laporan perlu revisi | sama, `rejection_reason` terisi |

- **Abaikan `type` yang tidak dikenal.** Jenis baru bisa ditambahkan.

- Persetujuan laporan tidak mengubah status stasiun.

- Saat menerima `station_assigned`, muat ulang daftar penugasan. Saat `schedule_assigned`, muat
ulang jadwal. Saat `inspection_*`, muat ulang riwayat atau detail laporan.

### Error

`not_found` (404), `validation_error` (422), selain error umum.

---

<a id="data-master"></a>

# Data master wilayah

**Layar**: Pilihan provinsi dan kota untuk filter dan tampilan  
**URL Docs**: https://dev.youseemobileled.com/api-docs/331053920967363510639212/data-master

**Endpoint pada layar ini:**

- `GET /api/v1/provinces`
- `GET /api/v1/cities`

## Provinsi dan kota

Keduanya dengan token, **tanpa pagination** dan tanpa `meta`. Datanya kecil, jadi simpan utuh untuk
mode offline.

| Endpoint | `data` |
| --- | --- |
| `GET /provinces` | `Province[]` |
| `GET /cities?province_id=` | `City[]`. Tanpa `province_id`, semua kota dikirim |

```ts
Province = { id, name }
City     = { id, province_id, name, code }       // code: 3 huruf, mis. "JKS"
```

### Catatan

- `StationRef.province_id` dan `city_id` merujuk ke id di sini. Keduanya `null` untuk stasiun yang
belum berwilayah.

- Slot foto (`GET /checklist-slots`) juga data master yang disimpan offline; penjelasannya ada di
layar Form Monitoring.

### Error

Hanya error umum.

---

# Changelog API

## 2026-12-17

- **[BARU]** (Ikhtisar dan aturan umum): Halaman **Uji API (YAML)** (`/openapi`): coba setiap endpoint langsung ke server dari browser, dan unduh kontrak OpenAPI untuk Postman atau generator kode (`docs/openapi.yaml`).
- **[BARU]** (Ikhtisar dan aturan umum, Login dan sesi): `GET /app/version` dan `POST /auth/password` sudah aktif di server dev `https://dev.youseemobileled.com`.

## 2026-12-11

- **[BARU]** (Detail laporan dan revisi, Riwayat monitoring): `InspectionSummary` dan `InspectionDetail` kini memuat `submitted_by: { id, name }`, `schedule: { id, date }`, dan `first_submitted_at`. Tanggal jadwal dan nama pengirim tidak perlu dicari dari endpoint lain.
- **[UBAH]** (Form monitoring, Detail laporan dan revisi): `machine_conditions[]` kini **wajib lengkap**: satu penilaian untuk setiap mesin aktif stasiun (termasuk yang `OFFLINE`), di kirim laporan dan resubmit. Kurang satu mesin → 422 dengan key `machine_conditions` yang menyebut nama mesinnya. Stasiun tanpa mesin tidak terpengaruh.
- **[BARU]** (Form monitoring, Riwayat monitoring): Field `client_ref` (UUID dari aplikasi) di `POST /stations/{id}/inspections`: kiriman ulang laporan yang sama menjawab 200 `inspection_already_submitted` dengan laporan yang sudah ada, tanpa membuat laporan ganda. `InspectionSummary` mendapat `client_ref: string|null`.
- **[BARU]** (Form monitoring, Jadwal monitoring): Field `schedule_id` opsional di `POST /stations/{id}/inspections`: laporan offline yang terlambat terkirim tetap tercatat di jadwal yang dibuka, tanpa batas hari. Tidak valid → diabaikan, laporan tetap diterima.
- **[PERHATIAN]** (Form monitoring, Info stasiun): Kondisi per mesin (`machine_conditions[]`) diisi di form monitoring dan dikirim bersama laporan, bukan di info stasiun. Contoh tampilannya dipindah ke halaman Form monitoring.
- **[PERHATIAN]** (Detail laporan dan revisi): `photos[].is_approved` dan `reviewer_notes` **tidak** menandai foto yang harus diganti: semuanya `false` dengan teks tunggu sampai laporan disetujui. Keterangan lama di halaman ini keliru dan sudah diperbaiki. Foto yang perlu diganti hanya disebut di `rejection_reason`.
- **[PERHATIAN]** (Form monitoring): Foto wajib dikompres di aplikasi sebelum dikirim: sisi terpanjang ≤ 1920 px, JPEG ±80, target ≤ 1 MB per foto. Batas server tetap 10 MB.
- **[BARU]** (Jadwal monitoring, Riwayat monitoring): `scheduled_report` di `GET /schedules` kini memuat `first_submitted_at`, `reviewed_at`, dan `rejection_reason`. Catatan revisi bisa ditampilkan di kartu jadwal tanpa memanggil detail laporan.
- **[UBAH]** (Jadwal monitoring, Riwayat monitoring): Laporan yang direvisi lalu dikirim ulang di hari lain tetap tampil di tanggal jadwal asalnya (sebelumnya kembali jadi "Belum dimonitor"), dan tidak mengisi jadwal di hari pengiriman ulang.
- **[UBAH]** (Riwayat monitoring, Detail laporan dan revisi): Petugas lapangan kini melihat, membuka, dan bisa mengirim ulang laporan rekan **satu organisasi**, bukan hanya laporannya sendiri. Organisasi lain tetap 403. Bentuk respons tidak berubah.
- **[BARU]** (Daftar penugasan): `GET /assignments` menerima `?search=` (kode, nama, kota) dan `?status=`. Tanpa parameter, hasilnya sama seperti sebelumnya.
- **[BARU]** (Daftar penugasan): `meta.status_counts` di `GET /assignments`: jumlah per status dihitung server, untuk Beranda dan chip filter. Hitung dari sini, bukan dari daftar yang dipaginasi.
- **[BARU]** (Daftar penugasan, Jadwal monitoring, Info stasiun, Kontrak V-Green): Field `landlord_type: { id: "SWASTA"|"PEMERINTAH", name }` di `StationSummary` dan semua turunannya, untuk lencana Swasta/Pemerintah.
- **[PERHATIAN]** (Info stasiun): Info stasiun tidak perlu layar terpisah: tampilkan sebagai bottom sheet dari daftar penugasan atau bagian atas form monitoring. Isi yang disarankan ada di halaman ini; endpoint tidak berubah.
- **[BARU]** (Login dan sesi, Ikhtisar dan aturan umum): Refresh token. Login kini mengembalikan `refresh_token`, `expires_in`, dan `refresh_expires_in`; endpoint baru `POST /auth/refresh` menukar refresh token dengan pasangan token baru. Field lama tidak berubah.
- **[PERHATIAN]** (Login dan sesi, Ikhtisar dan aturan umum): Token akses kini kedaluwarsa setelah 60 menit dan refresh token setelah 30 hari (sekali pakai). Tangani `401` dengan refresh sekali lalu ulangi request. Token lama tanpa masa berlaku dicabut; semua pengguna perlu login ulang.
- **[UBAH]** (Login dan sesi): Logout kini juga mencabut refresh token perangkat itu. Ganti kata sandi atau reset oleh admin mencabut sesi di semua perangkat.
- **[BARU]** (Ikhtisar dan aturan umum): Halaman dokumentasi per layar dibuka. Semua perubahan API berikutnya dicatat di sini dan tampil di halaman layar yang terkena.
- **[PERHATIAN]** (Notifikasi dan push): Push FCM belum aktif. Pendaftaran token sudah jalan, tetapi notifikasi baru terbaca lewat `GET /notifications`.

## 2026-12-09

- **[UBAH]** (Daftar penugasan, Info stasiun, Riwayat monitoring, Detail laporan dan revisi, Jadwal monitoring, Kontrak V-Green): Nama status stasiun berganti: `OPERATIONAL` jadi "Go Live", `CONSTRUCTION` jadi "On Progress", `ON_HOLD` jadi "On Hold". Hanya `status.name` yang berubah, `status.id` tetap. Logika aplikasi harus memakai `id`.
- **[BARU]** (Kontrak V-Green): Field `agreed: { evcs, bss }` ditambahkan di `ContractSummary` dan `ContractDetail`. Jumlah titik yang disepakati di kontrak; kontrak lama bernilai 0.

## 2026-12-08

- **[PERHATIAN]** (Ikhtisar dan aturan umum): Bentuk `/api/v1` ditetapkan sebagai kontrak untuk tim Android: `data` tanpa pembungkus, key selalu ada, daftar dipaginasi kecuali data master.
