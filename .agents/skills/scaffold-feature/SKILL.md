---
name: scaffold-feature
description: >-
  Scaffold a new feature in vgreen_mobile following Feature-First Clean Architecture,
  Riverpod DI/state management, per-feature MockFlags switching, and mirrored unit/widget tests.
  Use when creating a new feature module under lib/features/.
---

# Scaffold Feature

Create a complete, consistent feature module under `lib/features/<feature_name>/` and its mirrored test directory under `test/features/<feature_name>/`.

## Prerequisites
Before scaffolding:
1. Confirm the `<feature_name>` in `snake_case` (e.g., `user_profile`, `order_history`).
2. Confirm whether `flutter_riverpod` is installed in `pubspec.yaml`; if not, add it and run `flutter pub get`.
3. Ensure `lib/core/config/mock_flags.dart` exists (create it if missing with per-feature `static const bool` flags).

## Step-by-Step Procedure

### 1. Create `domain/` (Pure Dart Only)
Do not import `package:flutter/...` or `flutter_riverpod` in `domain/`.
- `domain/entities/<entity>.dart`:
  - Define `class <Entity>` with `const` constructor, `final` fields, and value equality if needed.
- `domain/repositories/<feature>_repository.dart`:
  - Define `abstract interface class <Feature>Repository` returning `Future<Result<...>>` (or typed failure/result).
- `domain/usecases/<verb>_<noun>_usecase.dart` (when business logic/orchestration is needed):
  - Define `class <Verb><Noun>UseCase` taking `<Feature>Repository` via constructor and exposing `Future<Result<...>> call(...)`.

### 2. Create `data/`
- `data/models/<entity>_model.dart`:
  - Define `class <Entity>Model` as a pure DTO matching the backend JSON contract (`fromJson`, `toJson`), without domain mapping logic.
- `data/mappers/<entity>_mapper.dart`:
  - Implement the **Anti-Corruption Layer (ACL)** (`extension <Entity>Mapper on <Entity>Model` or `abstract final class <Entity>Mapper`) with `toEntity()` handling field-name translation, safe defaults, and type/enum conversion.
- `data/datasources/<feature>_remote_datasource.dart`:
  - Define `abstract interface class <Feature>RemoteDataSource` and `class <Feature>RemoteDataSourceImpl implements <Feature>RemoteDataSource`.
- `data/datasources/<feature>_mock_datasource.dart`:
  - Define `class <Feature>MockDataSourceImpl implements <Feature>RemoteDataSource` returning realistic dummy models (with a short `Future.delayed` to simulate network latency).
- `data/repositories/<feature>_repository_impl.dart`:
  - Define `class <Feature>RepositoryImpl implements <Feature>Repository` mapping models to entities via the ACL mapper and catching data-layer exceptions into typed `Failure` / `Result`.

### 3. Wire Mock Flag & Riverpod Providers
- Add `static const bool <feature> = true;` in `lib/core/config/mock_flags.dart`.
- Create `presentation/providers/<feature>_providers.dart`:
  - Wire `<feature>RemoteDataSourceProvider` switching between `<Feature>MockDataSourceImpl` and `<Feature>RemoteDataSourceImpl` based on `MockFlags.<feature>`.
  - Wire `<feature>RepositoryProvider`, any `<verb><Noun>UseCaseProvider`, and `<feature>Provider` (`NotifierProvider` / `AsyncNotifierProvider`).
- Create `presentation/providers/<feature>_notifier.dart`:
  - Implement `<Feature>Notifier extends AsyncNotifier<...>` (or `Notifier`).

### 4. Create `presentation/` UI (Thin Page + Section Widgets)
- `presentation/pages/<feature>_page.dart`:
  - Keep `<Feature>Page` thin as an orchestrator (`Scaffold`, `AppBar`, `SafeArea`, scrollable container) that watches `AsyncValue` (`loading`, `data`, `error`, `empty`) and assembles section widgets.
  - Wrap layouts safely (`SafeArea`, `Expanded`/`Flexible`, scrollable containers) to prevent Android overflow.
- `presentation/widgets/<section_name>_section.dart` & `<widget_name>.dart`:
  - Split distinct page sections (headers, Bento grids, lists, forms) and list items into dedicated `StatelessWidget` / `ConsumerWidget` classes instead of writing large trees directly inside `<Feature>Page`.

### 5. Create Mirrored Tests & Verify
- Add at least:
  - `test/features/<feature>/data/mappers/<entity>_mapper_test.dart`
  - `test/features/<feature>/data/repositories/<feature>_repository_impl_test.dart`
  - `test/features/<feature>/presentation/pages/<feature>_page_test.dart` (using `ProviderScope(overrides: [...])`)
- Run:
  ```bash
  dart format .
  flutter analyze
  flutter test
  ```
