# Code Conventions — NovaForge Starter

Base context: `documentation/idea.md` and `documentation/vision.md`. Only the examples in this document are reference patterns. Code listed in `legacy.md` is never used as an example.

## Dart Rules

Follow [Effective Dart](https://dart.dev/effective-dart). Line length is 120 characters (`formatter.page_width: 120` in `analysis_options.yaml`), trailing commas are preserved. Strict analysis is enabled (`strict-casts`, `strict-raw-types`, `strict-inference`); the code must pass `dart analyze` without errors or warnings.

## General Principles

**SOLID** — design principles for flexible and maintainable code.

**YAGNI** — do not add functionality until it is necessary.

**KISS** — a simple solution is preferable to a sophisticated one. Clarity matters more than brevity. No premature optimization.

**No Freezed** — plain Dart classes, `@immutable` where needed, hand-written `sealed` states.

**No Use Cases** — business logic lives exclusively in controllers.

## Architectural Discipline

Strict layer chain: `Widget → Controller → Repository → DataSource → DAO → Drift`. Skipping layers and direct calls across layers are forbidden.

Widget is responsible for rendering and user events. Controller is responsible for business rules and orchestration. Repository is responsible for scenario-level operations of the feature. DataSource is responsible for a data source and model conversion. DAO and Drift are responsible for queries and storage.

Typical violations to reject in review: a widget calling a repository; a repository reaching a DAO through the DataSource's internals; filtering, sorting or validation rules in a repository instead of a controller; a controller talking to a plugin (permissions, geolocation, file system) directly instead of through a DataSource.

## DDD and Boundaries

High cohesion inside a context, low coupling between contexts. The owning context keeps its commands, invariants and lifecycle. Another context is consumed only through its contract. A shared reference is acceptable only for a stable, read-mostly layer interpreted identically by all consumers.

## Documents

When the product has documents (orders, reports, requests and similar entities with a lifecycle), the common document contract is limited to lifecycle and content operations. Rules specific to a document type stay in its owning context. Infrastructure details (cascade deletion, files, transport) are encapsulated in the data/source implementations and never raised into the domain contract.

## Feature Structure

Each feature lives in `app/lib/src/feature/{feature_name}`:

```
{feature_name}/
├── controller/         # StateController and its state (part file)
├── data/
│   ├── repository/     # Repository interface and implementation
│   └── source/         # DataSource interfaces and implementations
├── enum/               # Enums owned by the feature
├── model/              # Domain models of the feature
└── widget/             # Screens and UI components
```

Folders that a feature does not need are not created. Application-wide infrastructure lives in `app/lib/src/common/{controller,extensions,model,router,util,widget}`.

A widget that shows data of another context inside its own screen is placed in `widget/` of the consuming feature, while the model and controller are taken from the owning context.

### Enums

Each enum lives in its own file in the `enum/` folder of the feature that owns it: `feature/{feature_name}/enum/{enum_name}.dart`. Enums of shared modules follow the same rule: `common/{module}/enum/{enum_name}.dart`. Enums are not declared inside model, controller or widget files. An enum used by several features stays in the feature that defines its meaning and moves to a shared location only when it becomes a stable application-wide contract.

### Model

Plain immutable Dart classes. Equality, `copyWith` and JSON conversion are written by hand or generated with `json_serializable`. A typed collection is named with the plural of the model (`Tasks` for a list of `Task`) when it carries its own behaviour; otherwise use `List<Task>`.

```dart
@immutable
final class Task {
  const Task({required this.id, required this.title, this.completedAt});

  final String id;
  final String title;
  final DateTime? completedAt; // null — the task is not completed

  bool get isCompleted => completedAt != null;
}
```

### Repository

Scenario-level operations of the feature. Declared as an `abstract interface class` with a `final class …Impl`, so controllers depend on the contract and tests can substitute it. Combines several DataSources and hides infrastructure. Accessing another context's DataSource is acceptable only for reading reference data.

```dart
abstract interface class TasksRepository {
  Future<List<Task>> getTasks();

  Future<void> createTask(Task task);
}

final class TasksRepositoryImpl implements TasksRepository {
  const TasksRepositoryImpl({required TasksLocalDataSource localDataSource}) : _localDataSource = localDataSource;

  final TasksLocalDataSource _localDataSource;

  @override
  Future<List<Task>> getTasks() => _localDataSource.fetchTasks();

  @override
  Future<void> createTask(Task task) => _localDataSource.insertTask(task);
}
```

### DataSource

One source of data — Drift, HTTP API, SharedPreferences or a platform channel — and conversion between storage/transport models and domain models. A Drift data source works with DAOs through `SqlDatabaseSource`; an API data source works through `packages/client`; plugins (permissions, location, files) are wrapped in a DataSource as well.

```dart
abstract interface class TasksLocalDataSource {
  Future<List<Task>> fetchTasks();

  Future<void> insertTask(Task task);
}

final class TasksLocalDataSourceImpl implements TasksLocalDataSource {
  const TasksLocalDataSourceImpl({required SqlDatabaseSource databaseSource}) : _databaseSource = databaseSource;

  final SqlDatabaseSource _databaseSource;

  @override
  Future<List<Task>> fetchTasks() async {
    final rows = await _databaseSource.dao<TasksDao>().getAll();
    return rows.map(TaskMapper.fromRow).toList(growable: false);
  }

  @override
  Future<void> insertTask(Task task) => _databaseSource.insert(TaskMapper.toCompanion(task));
}
```

Every table registered in `SqlDatabase` must have its DAO registered in `SqlDatabaseSource`; this is asserted in debug mode.

### Controller

State management and business logic of the feature. Extends `StateController<S>` from `control`; the state extends `StateBase<S>` from `common/controller/state_base.dart`. The state lives in a separate file connected with `part`. Asynchronous work runs inside `handle()`, which catches errors and passes them to the `error` callback, where they are translated into state.

**State:**

```dart
part of 'tasks_controller.dart';

sealed class TasksState extends _$TasksStateBase {
  const TasksState({required super.tasks, required super.message});

  const factory TasksState.idle({required List<Task> tasks, String message, String? error}) = TasksState$Idle;

  const factory TasksState.processing({required List<Task> tasks, String message}) = TasksState$Processing;
}

final class TasksState$Idle extends TasksState {
  const TasksState$Idle({required super.tasks, super.message = 'Idling', this.error});

  @override
  final String? error;
}

final class TasksState$Processing extends TasksState {
  const TasksState$Processing({required super.tasks, super.message = 'Processing'});

  @override
  String? get error => null;
}

// _$TasksStateBase extends StateBase<TasksState>: common fields (tasks),
// map / maybeMap / mapOrNull, copyWith and toString.
// See ApplicationSettingsState for the full base class.
```

**Controller:**

```dart
part 'tasks_state.dart';

final class TasksController extends StateController<TasksState> with SequentialControllerHandler {
  TasksController({
    required TasksRepository tasksRepository,
    super.initialState = const TasksState.idle(tasks: []),
  }) : _tasksRepository = tasksRepository;

  final TasksRepository _tasksRepository;

  void fetchTasks() => handle(
    () async {
      setState(TasksState.processing(tasks: state.tasks, message: 'Fetching tasks'));
      final tasks = await _tasksRepository.getTasks();
      setState(TasksState.idle(tasks: tasks, message: 'Tasks fetched'));
    },
    error: (error, _) async => setState(
      TasksState.idle(
        tasks: state.tasks,
        error: kDebugMode ? 'Failed to fetch tasks: $error' : 'Failed to fetch tasks',
        message: 'Failed to fetch tasks',
      ),
    ),
  );
}
```

**Key points:**

- The controller receives repositories through the constructor and never touches DataSources or DAOs.
- Before an asynchronous operation the state becomes `processing`, after it `idle`; on error `idle` with `error` set.
- A new state carries unchanged fields over from the current `state`.
- The concurrency handler is chosen explicitly: `SequentialControllerHandler` queues calls (use when operations read and update shared state, so a slow call cannot overwrite a newer result); `DroppableControllerHandler` ignores new calls while one is in progress (use for repeated taps on the same action); `ConcurrentControllerHandler` runs calls in parallel (only for independent operations). A non-obvious choice is justified with a comment.

### Widget

Screens and UI components. An application-wide controller is taken from `Dependencies.of(context)` or from its scope; a controller bound to a screen is created in `initState` and disposed in `dispose` by the widget that created it. State changes are listened to with `StateConsumer`. A presentational widget receives ready data through constructor parameters and knows nothing about controllers. Local UI state (current page, animation, focus) stays in the widget's `State`.

**Owner of the controller — a screen:**

```dart
class _TasksScreenState extends State<TasksScreen> {
  late final TasksController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TasksController(tasksRepository: Dependencies.of(context).tasksRepository)..fetchTasks();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(Sheet1Localization.of(context).tasks)),
    body: StateConsumer<TasksController, TasksState>(
      controller: _controller,
      builder: (context, state, _) => state.tasks.isEmpty
          ? NoDataWidget(text: Sheet1Localization.of(context).noTasks, onPressed: _controller.fetchTasks)
          : TasksList(tasks: state.tasks, onRefresh: _controller.fetchTasks),
    ),
  );
}
```

**Presentational widget:**

```dart
class TasksList extends StatelessWidget {
  const TasksList({required this.tasks, required this.onRefresh, super.key});

  final List<Task> tasks;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () async => onRefresh(),
    child: ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) => ListTile(title: Text(tasks[index].title)),
    ),
  );
}
```

User-visible strings come from the `localization` package, spacing and sizes from `ui` tokens; hard-coded strings are allowed only in the developer feature.

## Naming

- **Classes:** PascalCase (`Task`, `TasksController`, `TasksRepository`).
- **Interface and implementation:** `TasksRepository` / `TasksRepositoryImpl`, `TasksLocalDataSource` / `TasksLocalDataSourceImpl`.
- **State variants:** `{Name}State${Variant}` (`TasksState$Idle`, `TasksState$Processing`); private base `_${Name}StateBase`.
- **Typed collections:** plural of the model (`Tasks` for `Task`).
- **Variables, methods:** camelCase (`fetchTasks`, `isCompleted`).
- **Constants:** camelCase (`maxTaskCount`).
- **Private members:** `_privateMember`.
- **Files:** snake_case, one public class per file, the file named after it (`tasks_controller.dart`, `tasks_local_data_source.dart`).
- **Generated entry points:** `$`-prefixed top-level functions (`$initializeApp`, `$initializeDependencies`).

## Comments

Code must be self-documenting. Comments only for non-trivial business logic, for why something is done this way (not what is done), and for `TODO`, `FIXME`, `NOTE`. Public API of shared packages is documented with `///` and `{@template}` / `{@macro}`. Comments are written in English.

```dart
// Calls read and update the shared task list.
// Sequential handling prevents a slow request from overwriting a newer result.
final class TasksController extends StateController<TasksState> with SequentialControllerHandler {
```

## Imports

Order (enforced by `directives_ordering`):

1. `dart:`
2. `package:` in alphabetical order, including `package:flutter` and the app's own `package:novaforge_starter/...`
3. `part` directives

Files inside `lib/` are imported with package imports only; relative imports are forbidden (`always_use_package_imports: error`). A shared package is imported through its public library (`package:database/database.dart`), never through `src/`.

```dart
import 'dart:async';

import 'package:control/control.dart';
import 'package:flutter/foundation.dart';
import 'package:novaforge_starter/src/common/controller/state_base.dart';
import 'package:novaforge_starter/src/feature/tasks/data/repository/tasks_repository.dart';

part 'tasks_state.dart';
```

## Null Safety

Full null safety. Use `?` and `!` only when logically justified; avoid `!` in production code and prefer pattern matching or `??`.

```dart
final String id;            // never null
final DateTime? completedAt; // null — not completed

bool get isOverdue => completedAt == null && (deadline?.isBefore(DateTime.now()) ?? false);
```

## Configuration

Compile-time values are read with `String.fromEnvironment` / `bool.fromEnvironment` and must have a working production `defaultValue`. Secrets and credentials files are never committed.

## Testing

Unit and widget tests live in `app/test/` with the same structure as `app/lib/src/`. Integration tests live in `app/integration_test/`, package tests in `packages/<name>/test/`. Cover with tests:
- Business logic (Control)
- Repository (only when it contains logic beyond delegating to the DataSource) and DataSource
- Critical UI scenarios

Each layer is tested against the layer directly below it: Control and Repository with `mocktail` mocks of the lower interface, DataSource and DAO with a real database over in-memory Drift. Tests verify with `expect` and never use `print`. Rationale and setup: `documentation/adr/2026-12-09-testing-strategy.md`.

```
app/test/
└── feature/
    └── tasks/
        ├── controller/
        │   └── tasks_controller_test.dart
        └── data/
            ├── repository/
            │   └── tasks_repository_test.dart
            └── source/
                └── tasks_local_data_source_regression_test.dart
```

## Legacy Deviations

Code that does not follow these conventions is listed in `documentation/legacy.md`. It is not used as an example and is not reproduced in new code.

## Decisions and Refactoring

Architectural decisions are recorded in `documentation/adr/`. Refactoring plans are recorded in `documentation/refactoring/`. Every architectural change must be verifiable against the layers, the context boundaries and its effect on coupling.
