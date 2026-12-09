# Legacy Deviations — NovaForge Starter

> Any discrepancy noticed between the code and the documentation (`conventions.md`, `vision.md`, `architecture/domain_structure.md` and others) is recorded in this file: what does not comply, where it is, and how it should be according to the conventions.

The entries below are places in the existing code that do not comply with `documentation/conventions.md`. This is **legacy**: it is not a pattern, is not used as an example and is not reproduced in new code. When an affected file is changed, the code is brought in line with the conventions if this does not inflate the task; otherwise a plan is recorded in `documentation/refactoring/`. A fixed entry is deleted.

Entries are grouped by feature (`app/lib/src/feature/<feature>`). Deviations affecting several features or code outside `feature/` are collected under "General". A new entry goes into its feature's section; the section is created if missing. If the feature is described in `features.md`, its legacy items are briefly mentioned at the end of its description with a reference to this file.

## General

**Scripts out of sync with the workspace.** `scripts/format.bash` formats with `--line-length 100`, while `analysis_options.yaml` sets 120, and searches `app core feature`, so `packages/` is never formatted. `scripts/clean.bash` iterates over `core` and `feature`, which do not exist. Both must work over `app` and `packages/*` and use the formatter settings from `analysis_options.yaml`.

**Stale analyzer excludes.** `analysis_options.yaml` excludes `lib/src/common/constants/pubspec.yaml.g.dart` and `lib/src/common/localization/generated/**`; the actual generated file is `lib/src/constants/pubspec.yaml.g.dart`. Excludes must match real paths.

**Non-English comments.** `packages/database` (`sql_database_source.dart`, `base_dao.dart`), `packages/analytics` (`analytics_event_categories.dart`, `analytics_reporter.dart`, `json_beutifier.dart`) and `packages/ui` (`no_data_widget.dart`) contain comments in Russian. Comments are written in English.

**File name typo.** `packages/analytics/lib/src/widget/json_beutifier.dart` — should be `json_beautifier.dart`.

**No application tests.** `app/test/` does not exist. Tests for `ApplicationSettingsController` and the settings data layer are the first to add.

## initialization

**Placeholder steps.** `_initializationSteps` contains no-op steps ('Initializing analytics', 'Log app open', 'Get remote config', 'Restore settings') and steps whose body is commented out ('Shrink database', 'Collect logs'). They inflate progress and log output. A step is declared only when it does work; planned work is tracked as a `TODO` next to the related code.

## settings

**Flat `data/` folder.** Repository and data source lie directly in `data/` instead of `data/repository/` and `data/source/`.

**Naming.** `ApplicationSettingsDatasource` should be `ApplicationSettingsDataSource`. The state variants `ApplicationSettingState$Idle`, `ApplicationSettingState$Processing` and the base `_$ApplicationSettingStateBase` lack the plural `s` of `ApplicationSettingsState`. The constructor parameter `applicaitonSettingsRepository` of `ApplicationSettingsController` is misspelled. `toString` writes `SettingState(` and concatenates fields without separators.

**Controller disposed by a non-owner.** `ApplicationSettingsScope.dispose` disposes `ApplicationSettingsController`, which is created during initialization and owned by `Dependencies`. A controller is disposed by whoever created it.

## home

**Nested `MaterialApp`.** `HomeScreen` builds its own `MaterialApp` inside a route of the root application, which detaches it from the root theme, localization delegates and navigator. The screen must return a `Scaffold`.
