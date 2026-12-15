# Documentation — NovaForge Starter

This folder holds the rules, architectural decisions and process descriptions for NovaForge Starter and for every application created from it. After renaming the template, replace the starter-specific parts of `idea.md` and the feature list in `features.md` with the product's own content; the remaining documents are meant to stay valid as they are.

## Reading order

Before any architectural proposal or implementation, read in this order:

1. [idea.md](idea.md) — product essence: what is built and why.
2. [vision.md](vision.md) — technical vision: layers, bounded contexts, shared packages, stack.
3. [conventions.md](conventions.md) — code conventions with reference examples.
4. [workflow.md](workflow.md) — development process, branches, commits, releases.

Reference material:

| File | Purpose |
|------|---------|
| [architecture/domain_structure.md](architecture/domain_structure.md) | Bounded contexts, their boundaries and interaction rules |
| [glossary.md](glossary.md) | Glossary of architectural and domain terms |
| [features.md](features.md) | Actual behaviour of each feature as implemented |
| [legacy.md](legacy.md) | Known deviations of existing code from the conventions |
| [potential_problems.md](potential_problems.md) | Code that works now but may fail under changed conditions |
| `adr/` | Architecture Decision Records (created with the first ADR) |
| [refactoring/](refactoring/) | Approved refactoring plans |

The changelog format is defined by `CHANGELOG.md` in the repository root.

## Source of truth

The documents describe two different things and must not be mixed. `vision.md`, `conventions.md` and `architecture/domain_structure.md` describe the **target** rules. `features.md` describes the **actual** behaviour of the code. Where the code violates the target rules, the deviation is recorded in `legacy.md` and is never used as an example. Versions of the SDK and dependencies are taken from `pubspec.yaml`; documents that quote versions must be brought in line with it.
