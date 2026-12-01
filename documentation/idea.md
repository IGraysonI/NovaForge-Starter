# Product Idea — NovaForge Starter

> This file describes the template itself. An application created from the template replaces it with its own product idea, keeping the same sections: Essence, Problem, Solution, Target Audience, Value.

## Essence

NovaForge Starter is a production-ready template for cross-platform Flutter applications. It ships with an opinionated layered architecture, a Dart workspace of shared packages (database, HTTP client, analytics, localization, UI kit) and ready infrastructure for initialization, error handling, logging, routing, settings and developer tools. Key architectural choices are already made, so a new project starts with feature work instead of plumbing.

The template is based on [sizzle_starter](https://github.com/hawkkiller/sizzle_starter) and integrates packages from the [PlugFox](https://plugfox.dev/packages/) ecosystem (`control`, `octopus`, `l`, `platform_info`).

## Problem

Every new Flutter project repeats the same setup: dependency injection, an initialization sequence, a database layer, error capture, logging, theming, localization and a place for debug tooling. Done ad hoc, this setup differs between projects, mixes layers and produces business logic scattered across widgets and repositories. Without written conventions, every developer and every AI assistant reproduces whatever pattern they find first, including the wrong ones.

## Solution

The template provides:

- **Layered architecture** — a strict call chain `Widget → Controller → Repository → DataSource → DAO → Drift` with business logic concentrated in controllers.
- **Initialization pipeline** — named, ordered steps that build the `Dependencies` container, with progress reporting and a dedicated error screen.
- **Shared packages** — `database` (Drift + DAO facade), `client` (Dio-based HTTP client), `analytics`, `localization` (sheety_localization), `ui` (design tokens and base widgets).
- **Application settings** — theme, seed colour, locale and text scale, persisted and applied app-wide through `ApplicationSettingsScope`.
- **Routing** — declarative navigation on Octopus with guards.
- **Developer tools** — a developer screen with application info, logs, database viewer and cache inspection.
- **Cross-platform** — Android, iOS, Windows, macOS, Linux and Web.
- **Documentation and process** — this folder: conventions, workflow, ADR and refactoring records.

## Target Audience

Flutter developers and small teams starting a new product that must reach production, and AI coding assistants working in such projects that need explicit, verifiable rules.

## Value

A new project gets a working, consistent foundation on day one. The same structure across projects lowers onboarding cost and makes code review checkable against written rules: layering, context boundaries and naming are verified, not debated.
