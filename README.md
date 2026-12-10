# astro-skills

A portable [Agent Plugins 1.0.0](https://agent-plugins.org/specification) package containing two Agent Skills for building and refining Astro websites. It includes no MCP servers and no client-specific extensions.

## Included skills

| Skill | Summary | Details |
| --- | --- | --- |
| `astro-project` | Scaffolds and configures a new Astro project with React, Tailwind CSS v4, shadcn/ui, and Markdown blog Content Collections. | [README](skills/astro-project/README.md) · [SKILL.md](skills/astro-project/SKILL.md) |
| `impeccable-skill` | Installs, configures, and guides Impeccable (`impeccable.style`) workflows for website UI design, context files, Live Mode, and deterministic `detect` checks. | [README](skills/impeccable-skill/README.md) · [SKILL.md](skills/impeccable-skill/SKILL.md) |

Recommended flow: scaffold a new site with `astro-project`, then establish design context and refine the UI with `impeccable-skill`.

## Installation

### Agent Plugin installation

For clients that support Agent Plugins 1.0.0 (VS Code, Cursor, Codex, GitHub Copilot), follow [plugin-installation.md](plugin-installation.md).

### Individual skill installation

For clients without Agent Plugins 1.0.0 support (or when installing a single skill), copy or symlink the desired directory under `skills/` using the client-specific paths documented in each skill's README:

- [Installing `astro-project`](skills/astro-project/README.md#installation)
- [Installing `impeccable-skill`](skills/impeccable-skill/README.md#installation)

## Validation

Validate the Agent Plugin manifest and package structure:

```bash
python3 /Users/svenkalbhenn/.agents/skills/new-plugin/scripts/validate_agent_plugin.py . --strict
```

Validate each included Agent Skill with `skills-ref`:

```bash
skills-ref validate skills/astro-project
skills-ref validate skills/impeccable-skill
```

## License

Licensed under the Creative Commons Attribution 4.0 International Public License; see [LICENSE](LICENSE).
