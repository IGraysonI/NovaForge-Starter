# NovaForge Starter

NovaForge Starter is a structured, production-ready template for Flutter projects. It comes with a pragmatic layered architecture, reliable dependencies management, packages for logging, error reporting, analytics, database, built for projects where key architectural choices are already made.

## Template

This template is built on top of [sizzle_starter](https://github.com/hawkkiller/sizzle_starter) by Michael Lazebny
Unlike sizzle_starter, this version reflects a personal opinionated structure rather than a generalized starter.

Additionally, the template integrates several packages from the [PlugFox](https://plugfox.dev/packages/) ecosystem, which offer high-quality, modular tools tailored for production-level Flutter development.


## Get started

Replace project name, description and organization (run from the repository root):

```bash
dart run app/tools/rename_project.dart --name="project" --organization="tld.domain" --description="My project description"
```

## Adapt the documentation

The `documentation/` folder and `.claude/CLAUDE.md` are the rules that developers and AI assistants follow in every project built from this template. The rename script processes only source and configuration files and skips Markdown and dot-folders, so the documentation keeps describing NovaForge Starter until it is updated by hand.

Rewrite with your product's content:

| File | What to change |
|------|----------------|
| `.claude/CLAUDE.md` | Project name in the title and the "About the Project" section. |
| `documentation/idea.md` | Replace the whole file with your product idea, keeping the sections Essence, Problem, Solution, Target Audience, Value. |
| `documentation/glossary.md` | Fill the "Domain Terms" section with your product's terms; they define the names of models, repositories and controllers. The architectural terms stay. |
| `documentation/features.md` | Replace the `home` section once the placeholder screen is replaced, and add a section for every product feature. |
| `documentation/architecture/domain_structure.md` | Add your bounded contexts to "Current Contexts" and the interaction diagram; replace or remove `home`. |
| `CHANGELOG.md` | Project name in the introduction; remove the "Example use" block. |
| `ROADMAP.md` | Fill with your product's roadmap. |

Rename only, content stays valid: the project name in the `# … — NovaForge Starter` heading of every file in `documentation/`, and the package name `novaforge_starter` in the import examples of `documentation/conventions.md`.

Keep as they are: `documentation/vision.md`, `documentation/conventions.md`, `documentation/workflow.md`, `documentation/README.md` and `documentation/refactoring/README.md`. Change them only when your project deliberately departs from the template's architecture or process, and record such a decision as an ADR in `documentation/adr/`. `documentation/legacy.md` and `documentation/potential_problems.md` describe the code inherited from the template and stay until the listed issues are fixed; delete an entry together with its fix.