# Potential Problems — NovaForge Starter

Places that work now but may fail when conditions change or in unverified scenarios. Each entry describes the essence, the location in code, the consequences, and how to verify or fix it. A fixed entry is deleted.

Template:

```markdown
## Short title

**Essence.** What can go wrong and under which condition.

**Where.** Class, method and file.

**Consequences.** What the user or the system loses.

**How to verify.** Reproducible steps.

**How to fix.** Preferred solution; the fallback if it is not possible.
```

## Schema upgrade drops all data

**Essence.** `SqlDatabase.migration.onUpgrade` calls `_recreateDb` for any version increase: every table is dropped and created again.

**Where.** `packages/database/lib/src/sql_database.dart`.

**Consequences.** Harmless while the database holds no user data. Once a product stores anything in Drift, the first release that raises `schemaVersion` silently deletes all local data on every device.

**How to verify.** Insert a row, raise `schemaVersion`, restart the app and read the table.

**How to fix.** Before the first table with user data is added, replace the recreate strategy with step-by-step migrations (`stepByStep` from `drift_dev schema steps`) and add migration tests generated with `drift_dev schema generate`.

## `SqlDatabaseSource` ignores a different database

**Essence.** The `SqlDatabaseSource` factory is a singleton (`_instance ??=`): the database passed on later calls is ignored.

**Where.** `packages/database/lib/src/source/sql_database_source.dart`.

**Consequences.** Tests that create a fresh in-memory database per test, or code that recreates the database after logout, keep working with the first, possibly closed, instance.

**How to verify.** Create two `SqlDatabase` instances, pass each to the factory and compare `attachedDatabase`.

**How to fix.** Create `SqlDatabaseSource` once during initialization, store it in `Dependencies` and pass it through constructors; remove the static instance.
