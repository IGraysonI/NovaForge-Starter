# Features — NovaForge Starter

> This file describes how each feature (`app/lib/src/feature/<feature>`) actually works: purpose, composition, entry points, lifecycle, storage, links to other contexts and UI. It reflects the current behaviour of the code, not the target; target rules are in `conventions.md` and `vision.md`.
>
> A feature's section is added or updated whenever its behaviour changes. If a feature has legacy deviations, they are briefly listed at the end of its section under "Legacy" with a reference to `legacy.md`, where they are described in detail.

## initialization

**Purpose.** Bring the application from `main()` to the first frame with all application-wide dependencies created.

**Composition.** `initialization.dart` (`$initializeApp`), `initialize_dependencies.dart` (`$initializeDependencies` and `_initializationSteps`), `platform/` (platform pre-initialization for VM and web), `app_migrator.dart` (migration between app versions, currently not called).

**Lifecycle.** `main()` runs inside `appZone` and loads the library lazily (`deferred as`). `$initializeApp` defers the first frame, installs `PlatformDispatcher.onError` and `FlutterError.onError` handlers that forward to `ErrorUtil`, then runs `$initializeDependencies` with a 7-minute timeout. Steps run in declaration order; each one reports progress and is logged. On success `Dependencies` are injected above `UiBreakpointScope → ApplicationSettingsScope → NoAnimationScope → Application`. On failure `ApplicationError` is shown and the error is logged. The first frame is allowed in `finally`, in both cases. Repeated calls while initialization is running return the same future.

**Steps.** Platform pre-initialization; app metadata from `Pubspec` and `platform_info`; `ControllerObserver` registration; shared preferences; `SqlDatabase.defaults()`; application settings controller (defaults written on first launch). Steps for analytics, app open, remote config, settings restore, database shrinking and log collection are declared as placeholders.

### Legacy

Placeholder steps report progress without doing work — see `legacy.md`, section "initialization".

## settings

**Purpose.** Application-wide user preferences: theme mode, seed colour, locale and text scale.

**Composition.** `ApplicationSettingsController` and `ApplicationSettingsState` (`controller/`); `ApplicationSettingsRepository`, `ApplicationSettingsDatasource`, `ThemeModeCodec` (`data/`); `ApplicationSettings`, `ApplicationTheme` (`model/`); `ApplicationSettingsScope`, `SettingsScreen`, `SettingsButton` (`widget/`).

**Storage.** SharedPreferences, keys `settings.themeMode`, `settings.seedColor`, `settings.locale.languageCode`, `settings.locale.countryCode`, `settings.textScale`, written through typed `PersistedEntry` wrappers. The theme is restored only when both mode and seed colour are present.

**Lifecycle.** Created during initialization; if nothing is stored, `ApplicationSettings.defaultSettings` is written and used. `ApplicationSettingsScope` takes the controller from `Dependencies`, listens to it with `StateConsumer` and exposes settings to the tree. Updates go through `updateApplicationSettings` with `DroppableControllerHandler`: a second update while one is in progress is ignored.

### Legacy

Flat `data/` folder, naming typos and controller disposal by a non-owner — see `legacy.md`, section "settings".

## home

**Purpose.** Root screen of the navigation stack. `HomeGuard` guarantees that `home` is the first and only home route. A placeholder to be replaced by the product's main screen.

### Legacy

Builds its own `MaterialApp` — see `legacy.md`, section "home".

## developer

**Purpose.** Diagnostics for developers and testers.

**Composition.** `DeveloperScreen` with sections: application (info, licenses, dependencies, dev dependencies, logs), navigation (reset), database (Drift viewer, clear), cache (view and clear SharedPreferences), useful links (placeholders to fill per project). `DeveloperButton` opens it; `LogsDialog` shows the log buffer.

**Rule.** Strings are hard-coded in English; the screen is not localized.
