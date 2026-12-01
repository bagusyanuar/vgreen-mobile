---
name: api-integration
description: >-
  Integrate a real backend endpoint into an existing or new feature in vgreen_mobile,
  updating DTO models, RemoteDataSourceImpl, RepositoryImpl error mapping, MockFlags switch,
  and unit tests. Use when connecting a feature to a REST/HTTP API or switching useMock to false.
---

# API Integration

Connect a feature's data layer to a backend endpoint while keeping `domain/` and `presentation/` untouched and preserving `MockFlags` fallback.

## Step-by-Step Procedure

### 1. Inspect Contract & Update DTO Model + ACL Mapper
- Review the endpoint request/response payload (fields, types, nullability, casing such as `snake_case` vs `camelCase`).
- Update `lib/features/<feature>/data/models/<entity>_model.dart`:
  - Keep it as a pure DTO matching the backend JSON structure (`fromJson` / `toJson`), handling nullable or missing fields safely without force-unwrapping (`!`).
- Update `lib/features/<feature>/data/mappers/<entity>_mapper.dart` (ACL):
  - Translate backend DTO fields, defaults, and raw types/enums into the clean `domain/entities/` class via `toEntity()`.
  - Keep `domain/` and `presentation/` untouched when backend payload shapes or casing change.

### 2. Implement Remote Data Source
- In `lib/features/<feature>/data/datasources/<feature>_remote_datasource.dart`:
  - Implement the HTTP/API call in `<Feature>RemoteDataSourceImpl` using the shared network client in `lib/core/`.
  - Keep `<Feature>MockDataSourceImpl` in `<feature>_mock_datasource.dart` aligned with any interface signature changes.

### 3. Map Errors in Repository Implementation
- In `lib/features/<feature>/data/repositories/<feature>_repository_impl.dart`:
  - Catch network, timeout, parsing, and server exceptions.
  - Convert them into typed `Failure` / `Result` values; never leak raw exceptions or stack traces to `presentation/`.

### 4. Wire Provider & Toggle Mock Flag
- In `lib/features/<feature>/presentation/providers/<feature>_providers.dart`:
  - Verify `<feature>RemoteDataSourceProvider` selects `<Feature>RemoteDataSourceImpl` when `MockFlags.<feature>` is `false`.
- When the backend endpoint is ready for live testing, set `MockFlags.<feature> = false` in `lib/core/config/mock_flags.dart`.

### 5. Add/Update Tests & Verify
- Add unit tests for:
  - `<Entity>Model.fromJson` / `toJson` (valid payload + edge/null cases).
  - `<Entity>Mapper.toEntity()` (ACL field translation, defaults, enum/date conversions).
  - `<Feature>RepositoryImpl` (success mapping + exception-to-`Failure` mapping using a mocked `RemoteDataSource`).
- Run:
  ```bash
  dart format .
  flutter analyze
  flutter test
  ```
