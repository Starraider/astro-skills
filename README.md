# astro-skills

A portable [Agent Plugins 1.0.0](https://agent-plugins.org/specification) package containing four Agent Skills for extracting global design systems, extracting Astro + React website architectures, scaffolding Astro websites, and refining website UI design. It includes no MCP servers and no client-specific extensions.

## Included skills

| Skill | Summary | Details |
| --- | --- | --- |
| `design-system-extract` | Extracts site-wide global design tokens (colors, typography, spacing, radii, shadows, motion, layout widths, breakpoints, themes, fonts, assets) into a sealed `DESIGN.md` handoff. | [README](skills/design-system-extract/README.md) · [SKILL.md](skills/design-system-extract/SKILL.md) |
| `astro-architecture-extract` | Extracts the Astro + React website architecture (pages/routes, layouts, static `.astro` vs. React islands, Content Layer collections, and multilanguage/i18n support) into a sealed `ARCHITECTURE.md` handoff. | [README](skills/astro-architecture-extract/README.md) · [SKILL.md](skills/astro-architecture-extract/SKILL.md) |
| `astro-project` | Scaffolds and configures a new Astro project with React, Tailwind CSS v4, shadcn/ui, and Markdown blog Content Collections. | [README](skills/astro-project/README.md) · [SKILL.md](skills/astro-project/SKILL.md) |
| `impeccable-skill` | Installs, configures, and guides Impeccable (`impeccable.style`) workflows for website UI design, context files, Live Mode, and deterministic `detect` checks. | [README](skills/impeccable-skill/README.md) · [SKILL.md](skills/impeccable-skill/SKILL.md) |

Recommended flow: extract your global design system into a sealed `DESIGN.md` with `design-system-extract`, extract your pages, React islands, Content Collections, and multilanguage plan into a sealed `ARCHITECTURE.md` with `astro-architecture-extract`, scaffold a new site with `astro-project`, and refine or audit the UI against those handoffs with `impeccable-skill`.

## Installation

### Agent Plugin installation

For clients that support Agent Plugins 1.0.0 (VS Code, Cursor, Codex, GitHub Copilot), follow [plugin-installation.md](plugin-installation.md).

### Individual skill installation

For clients without Agent Plugins 1.0.0 support (or when installing a single skill), copy or symlink the desired directory under `skills/` using the client-specific paths documented in each skill's README:

- [Installing `design-system-extract`](skills/design-system-extract/README.md#installation)
- [Installing `astro-architecture-extract`](skills/astro-architecture-extract/README.md#installation)
- [Installing `astro-project`](skills/astro-project/README.md#installation)
- [Installing `impeccable-skill`](skills/impeccable-skill/README.md#installation)

## Validation

Validate the Agent Plugin manifest and package structure:

```bash
python3 /Users/svenkalbhenn/.agents/skills/new-plugin/scripts/validate_agent_plugin.py . --strict
```

Validate each included Agent Skill with `skills-ref`:

```bash
skills-ref validate skills/design-system-extract
skills-ref validate skills/astro-architecture-extract
skills-ref validate skills/astro-project
skills-ref validate skills/impeccable-skill
```

## License

Licensed under the Creative Commons Attribution 4.0 International Public License; see [LICENSE](LICENSE).
