# Technical Vision — NovaForge Starter

## Architectural Principles

### Layered Architecture

The application follows a strict layered call chain:

```
Widget (UI) → Controller (business logic) → Repository → DataSource → DAO → Drift (database)
```

| Layer | Responsibility |
|-------|----------------|
| **Widget** | Rendering and user events. Local UI state only (animations, current tab, text field focus). |
| **Controller** | Business rules, orchestration of repository calls, feature state. The only place for business logic. |
| **Repository** | Scenario-level data operations of the feature. Combines several DataSources and hides infrastructure details. |
| **DataSource** | A single source of data (Drift, HTTP API, SharedPreferences, platform channel) and conversion between transport/storage models and domain models. |
| **DAO** | Queries to one table or a closely related group of tables. |
| **Drift** | ORM over SQLite: tables, schema, migrations. |

Layers are never skipped. Direct calls across layers are forbidden. Use Cases are not used; Freezed is not used.

A DataSource is not limited to Drift. Settings, for example, are stored in SharedPreferences, and an API source uses `packages/client`. In such cases the chain ends at the DataSource: `Widget → Controller → Repository → DataSource → SharedPreferences`.

### DDD — Domain Driven Design

The application is organized around bounded contexts, one per business capability, in `app/lib/src/feature/{context}`. Each context owns its models, repository, data sources and controllers and depends on other contexts minimally. High cohesion inside a context, low coupling between contexts.

The owning context keeps its write commands, invariants and lifecycle. Another context consumes it only through its contract (repository interface or controller), never through its internal models or data sources. If a piece of logic has its own lifecycle, its own write commands or specific invariants, it is a separate bounded context, not a shared reference. Details are in `architecture/domain_structure.md`.

### Shared Packages

Shared packages hold only stable contracts that are truly application-wide or independent of the domain. They live in `packages/` and are members of the Dart workspace declared in the root `pubspec.yaml`.

| Package | Purpose |
|---------|---------|
| **database** | Drift database `SqlDatabase`, tables, DAOs, `SqlDatabaseSource` facade (`dao<T>()`, generic CRUD with call tracing) |
| **client** | HTTP client on Dio: base client, API path builder, interceptors (token, language), client exceptions |
| **analytics** | Event model and categories, reporter, navigator observer, event history and developer screen |
| **localization** | ARB files and generated classes from `sheety_localization` |
| **ui** | Design tokens, breakpoints, constants and base widgets (cards, spacing, separators, empty state) |

A package must not import the application or another package's internals. Feature-specific logic is never added to a shared package. A package is extracted from the app only when it contains platform code or is independent of the domain.

## Technology Stack

| Area | Technology |
|------|-----------|
| **Framework** | Flutter ≥ 3.29.3 |
| **Language** | Dart ≥ 3.8 (workspace root ≥ 3.7) |
| **Database** | SQLite via Drift (`drift_flutter`, web via `sqlite3.wasm`) |
| **Key-value storage** | shared_preferences (`PersistedEntry` wrappers) |
| **State management** | `control` (`StateController`, `StateConsumer`) |
| **Routing** | Octopus |
| **HTTP** | Dio (`packages/client`) |
| **Localization** | flutter_localizations + intl + sheety_localization |
| **Logging** | `l` + `ErrorUtil` |
| **Desktop** | window_manager, win32 |

Exact versions are defined by `pubspec.yaml` files; this table must be brought in line with them when they change.

## Platforms

Mobile: Android, iOS. Desktop: Windows, macOS, Linux. Web: supported (platform-specific code is split into `*_vm.dart` and `*_js.dart` with conditional imports).

## Initialization

`main.dart` runs the app inside `appZone`, which captures all errors and logs. The `initialization` feature runs `$initializeDependencies`: an ordered map of named steps, each receiving the `Dependencies` container and filling one of its fields. Progress is reported per step; a failing step is logged with its name and aborts initialization, after which `ApplicationError` is shown instead of the app.

A new application-wide dependency is added as a `late final` field in `Dependencies` and a new named step in `_initializationSteps`. Widgets obtain dependencies with `Dependencies.of(context)`.

## Error Handling

All uncaught errors are captured by `appZone` (`runZonedGuarded` + `l.capture`) and logged. `ErrorUtil` is the single entry point for logging errors and reporting them to an external service (platform-specific implementations for VM and web). Controllers handle expected errors inside `handle(..., error: ...)` and translate them into state; they never let an exception reach a widget.

## Application State

Application-wide user preferences (theme, seed colour, locale, text scale) are managed by `ApplicationSettingsController`, restored during initialization (defaults are written on first launch) and exposed to the widget tree by `ApplicationSettingsScope` (`settingsOf`, `controllerOf`).

## Configuration

Compile-time configuration is passed with `--dart-define`. Every compile-time flag must have a working production value as its `defaultValue` in code: a release build without any flags must produce a working application. A flag that requires explicit passing in release builds is not allowed.
