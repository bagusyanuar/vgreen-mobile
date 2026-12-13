---
name: api-integration
description: >-
  Integrate a real backend endpoint into an existing or new feature in vgreen_mobile,
  updating DTO models, RemoteDataSourceImpl, RepositoryImpl error mapping, MockFlags switch,
  and unit tests. Use when connecting a feature to a REST/HTTP API or switching useMock to false.
---

# API Integration

Connect a feature's data layer to a backend endpoint while keeping `domain/` and `presentation/` untouched and preserving `MockFlags` fallback.

## Backend Reference (V-Green SSI)

- **Primary contract (Single Source of Truth):** `docs/api-reference.md` (`/api/v1`, synced from `https://dev.youseemobileled.com/api-docs/331053920967363510639212`, updated `2026-12-11`).
- **Gap log (required before touching `domain/` or `presentation/`):** `docs/gaps/<endpoint>.md` (index in `docs/gaps/README.md`).
- **Dev hosts:** `http://127.0.0.1:8000/api/v1` (local) / `http://10.0.2.2:8000/api/v1` (Android emulator), configured via `--dart-define=API_BASE_URL=...`.

### Response Envelope & Error Contract

- **Success:** `{ "success": true, "code": "ok", "message": "...", "data": <object|array> }`
- **Paginated (`?page=&per_page=`, default 20, max 100):** adds `"meta": { "current_page", "per_page", "total", "last_page" }` (plus `"status_counts"` on `/assignments` and `"unread_count"` on `/notifications`).
- **Error:** `{ "success": false, "code": "<error_code>", "message": "...", "data": null, "errors"?: { "<field>": ["..."] } }`
- **Key error `code` values:**
  - `invalid_credentials` (401), `unauthenticated` (401 → attempt single refresh, otherwise clear token & redirect to login), `refresh_invalid` (401 → clear token & redirect to login)
  - `account_inactive` (403 → clear token & redirect to login), `role_not_allowed` (403 → clear token & show error)
  - `station_not_assigned` (403), `forbidden` (403), `not_found` (404)
  - `validation_error` (422), `report_already_approved` (422), `too_many_requests` (429, check `Retry-After`)
- **Core network check (before first live integration):** Ensure `lib/core/network/api_response.dart`, `dio_client.dart`, `auth_interceptor.dart`, and `http_error_mapper.dart` match the Laravel envelope and refresh flow above (`meta.current_page`/`per_page`/`last_page`, top-level `code`, `errors` map `Map<String, List<String>>`, single-flight token refresh).

### Available `/api/v1` Endpoints

- **Public (no token):**
  - `POST /auth/login` (`email`, `password`, `device_name?`) → `{ token, token_type, refresh_token, expires_in, refresh_expires_in, user }`, `code: "authenticated"`
  - `POST /auth/refresh` (`refresh_token`) → `{ token, token_type, refresh_token, expires_in, refresh_expires_in, user }`, `code: "authenticated"`
  - `GET /checklist-slots` → `ChecklistSlot[]` (7 required photo angles; do not hardcode)
- **Auth (`auth:sanctum` + `mobile.api.role`: `FIELD_VENDOR`, `ADMIN_SSI`, `DIRECTOR_SSI`):**
  - `POST /auth/logout` (`device_token?`) → `null`, `code: "logged_out"`
  - `GET /auth/me` → `User`
- **Regions:**
  - `GET /provinces` → `Province[]`
  - `GET /cities?province_id=` → `City[]`
- **Assignments, Schedules, Contracts & Stations:**
  - `GET /assignments?search=&status=` → `StationSummary[]` + `meta` (`status_counts`)
  - `GET /stations/{id}` → `StationDetail` (includes `machines[]`, `landlord_type`, `landlord_name`, `landlord_phone`, `latest_inspection`)
  - `GET /schedules?from=&to=` → `Schedule[]` (`YYYY-MM-DD` WIB, defaults to today..+6d, max 31d)
  - `GET /contracts?status=&type=&search=` → `ContractSummary[]` + `meta`
  - `GET /contracts/{id}` → `ContractDetail` (stations role-scoped for `FIELD_VENDOR`)
- **Inspections (UI label: "Monitoring"):**
  - `GET /inspections?status=&stage=&station_id=` → `InspectionSummary[]` + `meta`
  - `GET /inspections/{id}` → `InspectionDetail` (includes `photos[]`, `submitted_by`, `schedule`, `first_submitted_at`)
  - `POST /stations/{id}/inspections` (`multipart/form-data`, includes `client_ref`, `schedule_id?`, `machine_conditions[]`) → `InspectionSummary` (HTTP 201 `inspection_submitted` or HTTP 200 `inspection_already_submitted`)
  - `POST /inspections/{id}/resubmit` (`multipart/form-data`, includes `machine_conditions[]`) → `InspectionSummary` (`code: "inspection_resubmitted"`)
- **Devices & Notifications:**
  - `POST /devices` (`token`, `platform`: `android|ios`, `device_name?`) → `DeviceToken`, `code: "device_registered"`
  - `DELETE /devices/{id}` → `null`, `code: "device_removed"`
  - `GET /notifications` → `Notification[]` + `meta` (`unread_count`)
  - `POST /notifications/{id}/read` → `Notification`, `code: "notification_read"`
  - `POST /notifications/read-all` → `null`, `code: "notifications_read_all"`

### Integration Rules Specific to V-Green SSI

- **ACL-First & Gap-Logging Rule:** Resolve JSON key/casing/shape differences strictly inside `data/models/` (DTOs), `data/mappers/` (ACL), and `data/datasources/`. Keep `domain/` and `presentation/` locked and untouched. If a functional or contract gap requires changing `domain/` or `presentation/` (or awaits backend clarification), record it per endpoint in `docs/gaps/<endpoint>.md` (and update `docs/gaps/README.md`) first before editing `domain/` or `presentation/`.
- **Access + single-use refresh tokens:** Access token expires after 60 minutes (`expires_in` seconds); single-use `refresh_token` expires after 30 days (`refresh_expires_in`). On `401 unauthenticated`, queue concurrent requests and call `POST /auth/refresh` once; replace both tokens immediately. On refresh timeout, retry with the same `refresh_token` within 30s before treating as expired; on `401 refresh_invalid` or `403 account_inactive`/`role_not_allowed`, clear tokens and redirect to login.
- **UUID string IDs & snake_case:** Entity `id` values are UUID strings (except slot IDs like `LAHAN_DEPAN`); timestamps are ISO 8601 UTC (`Schedule.date` and contract dates are `YYYY-MM-DD` WIB).
- **Protected media (`/storage/...`):** `photo_url` requires `Authorization: Bearer <token>` on image requests.
- **Inspection multipart upload:** Use `photo_<SLOT_ID>`, `lat_<SLOT_ID>`, `lng_<SLOT_ID>`, `taken_at_<SLOT_ID>` (UTC); compress images before upload (longest side ≤ 1920 px, JPEG ~80, target ≤ 1 MB) and use generous timeouts. Always send `client_ref` (per-form UUID) for idempotency and complete `machine_conditions[]` for all active machines (including `OFFLINE`). `photo_url`/base64 inputs are rejected.
- **FCM push not active yet:** `POST /devices` stores tokens, but server push delivery is not enabled; poll `GET /notifications` for updates.
- **PII:** Never log or send `landlord_name` / `landlord_phone` to crash reports.

## Step-by-Step Procedure

### 1. Inspect Contract, Log Gaps, & Update DTO Model + ACL Mapper
- Check the exact schema in `docs/api-reference.md` for request/response fields, types, nullability, and `snake_case` keys.
- Audit against existing `domain/entities/` and `presentation/`: if any functional gap exists (missing fields required by UI, new mandatory request fields not collected by UI, missing session/lifecycle wiring), log it in `docs/gaps/<endpoint>.md` (and `docs/gaps/README.md`) first.
- Update `lib/features/<feature>/data/models/<entity>_model.dart`:
  - Keep it as a pure DTO matching the backend JSON structure (`fromJson` / `toJson`), handling nullable or missing fields safely without force-unwrapping (`!`).
- Update `lib/features/<feature>/data/mappers/<entity>_mapper.dart` (ACL):
  - Translate backend DTO fields, defaults, and raw types/enums into the clean `domain/entities/` class via `toEntity()`.
  - Keep `domain/` and `presentation/` untouched when backend payload shapes or casing change.

### 2. Implement Remote Data Source
- In `lib/features/<feature>/data/datasources/<feature>_remote_datasource.dart`:
  - Implement the HTTP/API call in `<Feature>RemoteDataSourceImpl` using `ApiClient` (`lib/core/network/dio_client.dart`).
  - If a public endpoint (`/auth/login`, `/checklist-slots`) needs to bypass `Authorization` explicitly when a token exists, expose `Options` or use `AuthInterceptor.skipAuthKey` via `Dio`.
  - Keep `<Feature>MockDataSourceImpl` in `<feature>_mock_datasource.dart` aligned with any interface signature changes.

### 3. Map Errors in Repository Implementation
- In `lib/features/<feature>/data/repositories/<feature>_repository_impl.dart`:
  - Catch network, timeout, parsing, and server exceptions (`HttpErrorMapper.toFailure`).
  - Convert them into typed `Failure` / `Result` values; never leak raw exceptions or stack traces to `presentation/`.

### 4. Wire Provider & Toggle Mock Flag
- In `lib/features/<feature>/presentation/providers/<feature>_providers.dart`:
  - Verify `<feature>RemoteDataSourceProvider` selects `<Feature>RemoteDataSourceImpl` when `MockFlags.<feature>` is `false`.
- `MockFlags` switches may be granular per data source/use case (e.g., `MockFlags.stations` independent of `MockFlags.dashboard`) so individual dashboard widgets or flows can go live without waiting for the whole screen.
- When the backend endpoint is ready for live testing, set `MockFlags.<feature> = false` in `lib/core/config/mock_flags.dart`.

### 5. Add/Update Tests & Verify
- Add unit tests for:
  - `<Entity>Model.fromJson` / `toJson` (valid payload + edge/null cases).
  - `<Entity>Mapper.toEntity()` (ACL field translation, defaults, enum/date conversions).
  - `<Feature>RepositoryImpl` (success mapping + exception-to-`Failure` mapping using a mocked `RemoteDataSource`).
- **Widget test isolation when flipping `MockFlags.<feature> = false`:** Ensure every widget test that renders the feature—including root/parent pages such as `test/widget_test.dart`, `login_page_test.dart`, or `dashboard_page_test.dart`—overrides `<feature>RemoteDataSourceProvider` with `<Feature>MockDataSourceImpl`, otherwise `TestWidgetsFlutterBinding` returns HTTP 400 on unmocked requests.
- Run:
  ```bash
  dart format .
  flutter analyze
  flutter test
  ```
