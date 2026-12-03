# Dart, Flutter & Clean Architecture Standards

## Architecture & Folder Structure (`lib/`)
Follow **Feature-First Clean Architecture** with strict layer boundaries:

```text
lib/
├── main.dart                  # Minimal entry point (ProviderScope, theme, root router)
├── core/                      # Network client, Failure/Result types, theme, router, constants
├── shared/                    # Reusable UI widgets shared across features
└── features/
    └── <feature_name>/
        ├── domain/            # Pure Dart only (NO Flutter or Riverpod imports)
        │   ├── entities/      # Core business models
        │   ├── repositories/  # Abstract repository interfaces
        │   └── usecases/      # Business logic & orchestration
        ├── data/
        │   ├── datasources/   # Remote API / Local DB sources
        │   ├── models/        # Pure DTOs matching backend JSON (fromJson/toJson)
        │   ├── mappers/       # Anti-Corruption Layer (ACL): Model <-> Domain Entity
        │   └── repositories/  # Concrete implementations of domain repositories
        └── presentation/
            ├── pages/         # Screen-level widgets
            ├── widgets/       # Feature-specific UI components
            └── providers/     # Riverpod providers & Notifier/AsyncNotifier classes
```

### Dependency & Layer Rules
- **Dependency direction**: `presentation` → `domain` ← `data`.
- `domain/` must be **pure Dart** — never import `package:flutter/...`, `package:material_ui/...`, `flutter_riverpod`, `data/`, or `presentation/` inside `domain/`.
- In `presentation/`, `shared/`, and `core/theme/`, import `package:material_ui/material_ui.dart` (not `package:flutter/material.dart`, which is deprecated in Flutter 3.47+).
- Use a **pragmatic UseCase** approach: create a `UseCase` class whenever there is business logic, validation, or multi-repository orchestration; simple pass-throughs may call the `domain` repository interface directly.
- **Anti-Corruption Layer (ACL)**: Keep `data/models/` as pure backend DTOs (`fromJson`/`toJson`) and isolate all field-name translations (e.g., `snake_case` → `camelCase`), default fallbacks, and type/enum conversions inside `data/mappers/`. Backend payload changes must only affect `models/` and `mappers/`, never `domain/` or `presentation/`.
- Map data-layer exceptions into typed `Failure` / `Result` objects at the repository boundary rather than leaking raw exceptions to the UI.

## State Management & DI (Riverpod)
- Use `flutter_riverpod` (`Notifier` / `AsyncNotifier` and `AsyncValue`) for feature state and dependency injection (`DataSource` → `Repository` → `UseCase` → `Notifier`).
- Use `ref.watch` inside `build()` to reactively rebuild UI, and `ref.read` inside event callbacks/handlers.
- Handle `AsyncValue` states (`loading`, `data`, `error`) explicitly in the UI.
- Keep `setState` strictly for ephemeral, widget-local UI state (e.g., tab index, toggle animations), never for shared or async business state.

## Naming Conventions
- **Effective Dart Basics**:
  - Directories & files: `snake_case.dart`
  - Classes / Enums / Typedefs / Extensions: `PascalCase`
  - Variables / Functions / Parameters / Constants: `lowerCamelCase` (avoid `SCREAMING_CAPS`)
- **Clean Architecture & Riverpod Naming** (`features/<feature_name>/`):
  - **Domain Entity**: `<name>.dart` → `class <Name>` (no `Entity` suffix, e.g., `user.dart` → `User`)
  - **Domain Repository Interface**: `<feature>_repository.dart` → `abstract interface class <Feature>Repository`
  - **Domain UseCase**: `<verb>_<noun>_usecase.dart` → `class <Verb><Noun>UseCase` (e.g., `login_usecase.dart` → `LoginUseCase`)
  - **Data Model / DTO**: `<name>_model.dart` → `class <Name>Model`
  - **Data Mapper (ACL)**: `<name>_mapper.dart` → `extension <Name>Mapper on <Name>Model` (or `abstract final class <Name>Mapper`)
  - **Data Source**: `<feature>_remote_datasource.dart` / `<feature>_local_datasource.dart` → `abstract interface class <Feature>RemoteDataSource` & `class <Feature>RemoteDataSourceImpl`; `<feature>_mock_datasource.dart` → `class <Feature>MockDataSourceImpl` (switched via `lib/core/config/mock_flags.dart`)
  - **Data Repository Impl**: `<feature>_repository_impl.dart` → `class <Feature>RepositoryImpl implements <Feature>Repository`
  - **Presentation Page**: `<name>_page.dart` → `class <Name>Page` (use `Page` consistently; do not mix `Screen` or `View`)
  - **Presentation Section / Widget**: `<name>_section.dart` → `class <Name>Section` for page sections; `<descriptive_name>.dart` → `class <DescriptiveName>` for smaller widgets/list items (e.g., `login_form.dart` → `LoginForm`)
  - **Shared UI Kit (`lib/shared/widgets/`)**: `g_<name>.dart` → `class G<Name>` using the `G` prefix (for **Genosys**) on general-purpose UI components to avoid Material name collisions (e.g., `g_text_field.dart` → `GTextField`, `g_password_field.dart` → `GPasswordField`, `g_button.dart` → `GButton`). Layout-specific primitives with distinct names (e.g., `BentoCard`) may keep their descriptive name.
  - **Riverpod Notifier & Providers**: `<name>_notifier.dart` → `class <Name>Notifier`; `<feature>_providers.dart` → `<name>Provider` (e.g., `authProvider`, `authRepositoryProvider`, `loginUseCaseProvider`)

## Widget Best Practices
- **Thin Pages & Section Composition**: Keep `*_page.dart` thin as a page orchestrator (`Scaffold`, `AppBar`, `SafeArea`, `AsyncValue` state handling, and assembling sections). Extract page sections (header, Bento grid, lists, forms) into dedicated `presentation/widgets/<name>_section.dart` classes (or `presentation/widgets/sections/` when a feature grows large) so page files stay concise and readable.
- Prefer `const` constructors and `const` widgets wherever possible to optimize rebuilds.
- Extract large widget trees into separate `StatelessWidget` / `StatefulWidget` (`ConsumerWidget` / `ConsumerStatefulWidget`) classes; avoid helper methods like `Widget _buildSomething()`.
- Always accept `super.key` on new widgets.

## Lifecycle & Async Safety
- Always dispose `TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode`, and `StreamSubscription` inside `dispose()`.
- Check `if (!mounted) return;` (or `if (!context.mounted) return;`) before using `BuildContext` or calling `setState` across `await` gaps.

## Null Safety & Debug Noise
- Avoid the `!` (bang) operator unless guaranteed non-null; prefer `?.`, `??`, or pattern matching.
- Do not leave `print()` statements in production code (use `debugPrint` or a logger only when needed for debugging).
