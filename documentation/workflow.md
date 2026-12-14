# Workflow — NovaForge Starter

## Feature Development Phases

### 1. Planning and Discussion

Before implementation, clarify the requirements: identify the feature's bounded context and its dependencies on other contexts, discuss changes to the domain model, and propose one concrete solution with explicit boundaries of responsibility. Avoid solutions where one feature grows into half of the application.

**Outcome:** the solution is agreed upon or needs further work. Implementation does not start without agreement.

### 2. Architectural Design

If the feature requires a significant architectural change, record the decision in `documentation/adr/NNNN-{name}.md` using the template in `adr/README.md`: context, decision, consequences.

If refactoring is planned as part of the implementation, record the plan in `documentation/refactoring/{name}.md` using the template in `refactoring/README.md`. Refactoring does not start without approval.

### 3. Implementation

Create layers in this order:

1. **Model** — domain models of the feature (if needed)
2. **Data** — DAO and table (if needed), DataSource, Repository
3. **Controller** — state and business logic
4. **Widget** — screens and components
5. **Wiring** — dependencies in `Dependencies` and an initialization step, route in `Routes`, strings in `localization`

Strict adherence to the chain `Widget → Controller → Repository → DataSource → DAO → Drift`. Layers are never skipped.

When touching a file listed in `legacy.md`, bring it in line with the conventions if this does not inflate the task; otherwise record a plan in `refactoring/`.

### 4. Testing

Cover with tests in order of priority:

1. **Controller** — business logic (unit tests)
2. **Data** — Repository, DataSource, DAO (unit tests; Drift in memory)
3. **Widget** — critical UI scenarios (widget tests)

A fixed defect gets a regression test (`*_regression_test.dart`).
A feature is complete only when its Control and DataSource are covered by tests. A bug fix starts with a test that reproduces the bug. A change in behaviour updates the affected tests in the same commit; a refactoring leaves existing tests passing without changes to their expectations. Repositories that only delegate to the DataSource are not tested.

Test doubles and layout follow `documentation/adr/2026-12-09-testing-strategy.md`.

### 5. Code Review

Review criteria: compliance with the architecture (layering, context boundaries, coupling); compliance with `conventions.md` (structure, naming, imports); tests for critical logic; error handling translated into state; disposal of controllers, subscriptions and streams; performance; comments on non-trivial logic; documentation updated.

### 6. Merging

After approval: CI passes (analysis, tests, formatting), `CHANGELOG.md` in the repository root is updated in the `[Unreleased]` section, and a pull request is merged into `main`.

## Updating Documentation

| Change | Update |
|--------|--------|
| Tech stack or strategy | `vision.md`, new ADR in `adr/` |
| Bounded contexts or their dependencies | `architecture/domain_structure.md` |
| Behaviour of a feature | its section in `features.md` |
| Workflow or code rules | `workflow.md`, `conventions.md` |
| New domain term | `fmcg_terms.md` |
| Discovered deviation from the conventions | `legacy.md` |
| Discovered risk in working code | `potential_problems.md` |

A deviation or risk that has been fixed is removed from `legacy.md` or `potential_problems.md` in the same change.

## Branching

Branch names: `feature/{feature-name}`, `fix/{issue-name}`, `refactor/{refactor-name}`, `docs/{doc-name}`, `chore/{name}`. Words are separated with hyphens: `feature/task-reminders`, `fix/settings-locale-reset`, `refactor/database-layer`, `docs/workflow`.

## Commits

Format:

```
<type>: <subject>

<body>
```

Types: `feat` — new functionality; `fix` — bug fix; `refactor` — restructuring without behaviour change; `docs` — documentation; `test` — tests; `style` — formatting only; `chore` — build, dependencies, configuration.

The subject is written in English, starts with a verb in the imperative mood, is at most 50 characters long and has no trailing period. The body explains why, not what.

```
feat: add task completion toggle
fix: restore locale after settings reset
refactor: move settings storage into data source
docs: describe initialization steps
```

## Releases

The application version in `app/pubspec.yaml` follows `MAJOR.MINOR.PATCH+BUILD`: `MAJOR` for incompatible changes, `MINOR` for backward-compatible features, `PATCH` for fixes, `BUILD` incremented for every store upload.

Release process:

1. Update the version in `app/pubspec.yaml`.
2. Move `[Unreleased]` entries in `CHANGELOG.md` into a new version section.
3. Merge into `main` and create the tag `v{MAJOR}.{MINOR}.{PATCH}`.
4. Build with the standard commands without configuration files (for example `flutter build appbundle --release`, `flutter build ipa --release`); production values come from `defaultValue` of compile-time flags.

## Localization

Strings live in the `localization` package and are generated by `sheety_localization` from a Google Sheet into ARB files (`packages/localization/lib/src/l10n/`) and Dart classes (`packages/localization/lib/src/generated/`).

When adding UI strings:

1. Add the key and translations for every supported language to the project's localization sheet. Keys are camelCase and grouped by feature.
2. Run the generator from `packages/localization`:
   ```bash
   dart pub global run sheety_localization:generate \
     --credentials=credentials.json \
     --sheet=<SHEET_ID> \
     --lib=lib \
     --arb=src/l10n \
     --gen=src/generated \
     --prefix=app \
     --format
   ```
   `credentials.json` is a service account key; it is never committed.
3. Commit the ARB files and the generated files.

Code generation inside workspace packages is run per package; `scripts/bootstrap.bash` does it for every package that depends on `build_runner`.

## Code Analysis and Formatting

Scripts in `scripts/` cover the routine:

| Script | Action |
|--------|--------|
| `bootstrap.bash` | `flutter pub get` and `build_runner` in every package that needs it |
| `analyze.bash` | `flutter analyze` over the workspace |
| `format.bash` | `dart format` over `lib` and `test` of every package |
| `test.bash` | tests of every package that has a `test/` folder |
| `clean.bash` | `flutter clean` |

Before every commit run analysis and formatting. All errors and warnings must be fixed. Generated files (`*.g.dart`) are formatted by their generator and are not edited by hand.
