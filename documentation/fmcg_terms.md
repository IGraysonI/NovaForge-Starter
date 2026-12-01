# Terminology — NovaForge Starter

A short glossary for consistent naming in models, contracts and discussions. The first section is architectural and stays valid for every project created from the template. The second section is filled by the product: names of models, repositories and controllers are taken from it.

## Architectural Terms

- **Bounded context** — a self-contained business capability in `feature/{context}` that owns its data, rules and lifecycle.
- **Owning context** — the context that holds the write commands and invariants of a piece of data.
- **Contract** — the public interface of a context (repository interface, controller) through which others consume it.
- **Shared reference** — read-only data interpreted identically by all consumers and therefore allowed to be shared.
- **Widget** — UI layer: rendering and user events.
- **Controller** — a `StateController` from the `control` package; holds feature state and all business logic.
- **State** — an immutable sealed class derived from `StateBase` with variants `idle` and `processing`; `error` is a field of `idle`.
- **Handler** — the concurrency policy of a controller: sequential, droppable or concurrent.
- **Repository** — scenario-level data operations of a feature over one or more data sources.
- **DataSource** — access to one source of data (Drift, API, SharedPreferences, plugin) and model conversion.
- **DAO** — Data Access Object: queries to one Drift table.
- **Dependencies** — the container of application-wide services built during initialization and provided through `InheritedDependencies`.
- **Initialization step** — a named entry in `_initializationSteps` that fills one field of `Dependencies`.
- **Scope** — an `InheritedWidget`-based widget that exposes a controller or data to its subtree (`ApplicationSettingsScope`).
- **Guard** — an Octopus hook that validates or corrects navigation state (`HomeGuard`).
- **Legacy deviation** — existing code that violates the conventions; listed in `legacy.md`, never copied.
- **ADR** — Architecture Decision Record in `adr/`.

## Abbreviations

| Abbreviation | Meaning |
|--------------|---------|
| ADR | Architecture Decision Record |
| DAO | Data Access Object |
| DDD | Domain-Driven Design |
| DI | Dependency Injection |
| KISS | Keep It Simple, Stupid |
| ORM | Object-Relational Mapping |
| SOLID | Five object-oriented design principles |
| YAGNI | You Aren't Gonna Need It |

## Domain Terms

> Filled by the product. One entry per term used in code; the English term is the name used in identifiers.

Template:

```markdown
- **Term** — definition in one or two sentences. Related: other terms. Example: usage in the product.
```
