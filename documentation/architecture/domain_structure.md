# Domain Structure — NovaForge Starter

Goal: a simple DDD structure with explicit boundaries and minimal complexity.

## Structure

- `app/lib/src/feature/{context}` — one bounded context per business capability. Internal layout is defined in `conventions.md` (`controller/`, `data/repository/`, `data/source/`, `enum/`, `model/`, `widget/`).
- `app/lib/src/common/` — application infrastructure that belongs to no context: `Dependencies`, `StateBase`, router, utilities, root widgets.
- `packages/` — shared packages with stable, domain-independent contracts (see `vision.md`).

Inside a context, `model/` holds aggregates, value objects and their invariants; `data/repository/` the contract through which the controller and other contexts access the data; the controller the domain rules that do not belong to a single entity. Domain errors and rejection reasons are modelled explicitly (an enum or a sealed class in `model/`), not as strings.

## Boundary Rules

1. **One owner.** Data and the rules governing it belong to exactly one context.
2. **Contracts only.** Another context is consumed through its repository interface or controller, never through its data sources or internal models.
3. **One-way dependencies.** If A depends on B, B does not depend on A. A cycle means the boundary is drawn wrong.
4. **Shared reference data.** Read-only reference data may be shared if all consumers interpret it identically. Write logic and lifecycle always stay with the owner.
5. **Separate context criterion.** Logic with its own lifecycle, its own write commands or specific invariants is a separate context.

## Documents

The common contract covers lifecycle and content operations only. Type-specific rules stay in the owning context. Data/source details (cascade deletion, files, transport) are not raised into the domain contract.

## Current Contexts

### initialization

**Path:** `app/lib/src/feature/initialization`

**Responsibility:** startup sequence. Runs named steps that build `Dependencies`, reports progress, platform pre-initialization (`*_vm.dart` / `*_js.dart`), migration between app versions (`AppMigrator`).

**Entry points:** `$initializeApp`, `$initializeDependencies`.

**Dependencies:** creates the dependencies of all other contexts; nothing depends on it except `main.dart`.

---

### settings

**Path:** `app/lib/src/feature/settings`

**Responsibility:** application-wide user preferences: theme mode, seed colour, locale, text scale.

**Core entities:** `ApplicationSettings`, `ApplicationTheme`.

**Repository contract:**

```dart
abstract interface class ApplicationSettingsRepository {
  Future<void> setApplicationSettings(ApplicationSettings applicationSettings);

  Future<ApplicationSettings?> getApplicationSettings();
}
```

**Storage:** SharedPreferences through `ApplicationSettingsDatasource`.

**Entry points:** `ApplicationSettingsController`, `ApplicationSettingsScope` (`settingsOf`, `controllerOf`), `SettingsScreen`.

---

### home

**Path:** `app/lib/src/feature/home`

**Responsibility:** the root screen of the navigation stack (`HomeGuard` keeps it first and unique). Replaced by the product's main screen.

---

### developer

**Path:** `app/lib/src/feature/developer`

**Responsibility:** debugging tools: application and dependency information, logs, navigation reset, database viewer and cleanup, SharedPreferences inspection, useful links.

**Rule:** reads other contexts and infrastructure for diagnostics only; no context depends on it. Must not be reachable in release builds for end users.

## Interaction Diagram

```
┌──────────────────────────────────────────────────────────────┐
│ main.dart → appZone → initialization → Dependencies.inject   │
├──────────────────────────────────────────────────────────────┤
│ ApplicationSettingsScope → Application → Octopus (Routes)    │
├──────────────┬──────────────┬──────────────┬─────────────────┤
│ home         │ settings     │ developer    │ {new context}   │  Widget
│              │ Controller   │              │ Controller      │  Controller
│              │ Repository   │              │ Repository      │  Repository
│              │ DataSource   │              │ DataSource      │  DataSource
├──────────────┴──────┬───────┴──────────────┴─────────────────┤
│ shared_preferences  │ packages: database · client · analytics │
│                     │           localization · ui             │
└─────────────────────┴─────────────────────────────────────────┘
```

## Adding a Context

1. Create `app/lib/src/feature/{context}` with only the folders it needs.
2. Define the repository contract and the controller as entry points for the rest of the application.
3. Register application-wide dependencies in `Dependencies` and `_initializationSteps`; register tables and DAOs in `packages/database`.
4. Add routes to `Routes`.
5. Describe the context in this file (path, responsibility, entities, contract, dependencies) and its behaviour in `features.md`.
6. Move logic into `packages/` only if it is domain-independent or contains platform code.
