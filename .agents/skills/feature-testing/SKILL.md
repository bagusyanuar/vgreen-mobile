---
name: feature-testing
description: >-
  Write and run unit and widget tests for a feature across domain, data, and presentation layers
  using ProviderContainer and ProviderScope overrides. Use when adding tests for a feature or
  verifying UI states (loading, data, empty, error).
---

# Feature Testing

Write comprehensive unit and widget tests for a feature under `test/features/<feature_name>/`, mirroring `lib/features/<feature_name>/`.

## Step-by-Step Procedure

### 1. Domain Layer Unit Tests
- Location: `test/features/<feature>/domain/usecases/<usecase>_test.dart`
- Mock `<Feature>Repository` (using a fake/mock implementation of the `abstract interface class`).
- Test:
  - Happy path returning expected `Result` / entity.
  - Failure/validation edge cases.

### 2. Data Layer Unit Tests
- Location: `test/features/<feature>/data/models/<model>_test.dart`, `.../mappers/<entity>_mapper_test.dart`, and `.../repositories/<feature>_repository_impl_test.dart`
- Test:
  - `Model.fromJson` and `toJson` (backend payload parsing and null safety).
  - `Mapper.toEntity()` (ACL field translation, defaults, and type/enum conversions).
  - `RepositoryImpl` returning success when data source succeeds and typed `Failure` when data source throws.

### 3. Presentation Layer Tests (Riverpod + Widget)
- **Notifier tests** (`test/features/<feature>/presentation/providers/<feature>_notifier_test.dart`):
  - Use `ProviderContainer(overrides: [...])` and `addTearDown(container.dispose)`.
  - Verify initial, loading, data, and error states.
- **Widget tests** (`test/features/<feature>/presentation/pages/<feature>_page_test.dart`):
  - Wrap `<Feature>Page` in `ProviderScope(overrides: [...])` + `MaterialApp`.
  - Verify **loading**, **data**, **empty**, and **error** UI states and key user interactions (taps, form input).

### 4. Execute & Verify
Run:
```bash
dart format .
flutter analyze
flutter test test/features/<feature>/
flutter test
```
Ensure all tests pass with zero skipped or relaxed assertions.
