# impeccable-skill

Install, configure, and use Impeccable (`impeccable.style`) to create or improve website UI design across AI coding harnesses.

## What this skill solves

Installing and getting the most out of Impeccable (`https://impeccable.style/`) involves several coordinated pieces: choosing the right CLI flags (`npx impeccable install`, `link`, `update`) for your coding harness, keeping product intent (`PRODUCT.md`) separate from visual system tokens (`DESIGN.md`), selecting targeted design commands instead of vague styling prompts, iterating visually in Live Mode, and interpreting `npx impeccable detect` exit codes and scoped ignores without disabling quality guardrails. This skill turns those workflows into a predictable step-by-step process.

## Use when

- Installing, linking (via Git submodule), or updating Impeccable for Claude Code, Cursor, Codex, Antigravity, OpenCode, Gemini CLI, GitHub Copilot, or other supported harnesses.
- Initializing `PRODUCT.md` and `DESIGN.md` context files before building or redesigning a web interface.
- Creating a new website UI, auditing or polishing an existing site, or iterating visually in Live Mode (`/impeccable live`).
- Setting up deterministic UI checks (`npx impeccable detect`), CI annotations/SARIF output, edit hooks, or scoped brand-value ignores.
- **Not for:** scaffolding a brand-new Astro + React + Tailwind + shadcn/ui project from scratch (use `astro-project`), backend/API/database engineering, editorial blog writing, or modifying the upstream Impeccable repository itself.

## Expected outputs

- Impeccable installed or linked in the selected AI harness discovery path(s) with matching hook configuration.
- Project context files (`./PRODUCT.md`, `./DESIGN.md`, and `.impeccable/design.json`) tailored to the codebase.
- Targeted UI design improvements, P0–P3 audit remediation, or Live Mode variant edits aligned with the project's visual system.
- Deterministic check results from `scripts/verify-impeccable-setup.sh` and `npx impeccable detect`.

## Context requirements

- **Runtime:** Node.js and `npx` (plus network access when running `npx impeccable install`, `update`, or uncached `detect`).
- **Browser (optional):** Local Chrome, Chromium, or Edge when scanning live HTTP(S) URLs with `npx impeccable detect <url>`, or a running local dev server for `/impeccable live`.
- **Target project:** A web project directory and the user's target AI coding harness(es) and install scope (`project` or `global`).

## Installation

Copy or symlink `skills/impeccable-skill/` into the discovery path used by your client:

| Client | Project path | User / global path |
| --- | --- | --- |
| Claude Code | `.claude/skills/impeccable-skill/` | `~/.claude/skills/impeccable-skill/` |
| Codex | `.agents/skills/impeccable-skill/` | `~/.agents/skills/impeccable-skill/` |
| Cursor | `.cursor/skills/impeccable-skill/` or `.agents/skills/impeccable-skill/` | `~/.cursor/skills/impeccable-skill/` or `~/.agents/skills/impeccable-skill/` |
| Antigravity | `.agents/skills/impeccable-skill/` | `~/.gemini/config/skills/impeccable-skill/` (IDE) |
| OpenCode | `.opencode/skills/impeccable-skill/`, `.agents/skills/impeccable-skill/`, or `.claude/skills/impeccable-skill/` | `~/.config/opencode/skills/impeccable-skill/`, `~/.agents/skills/impeccable-skill/`, or `~/.claude/skills/impeccable-skill/` |
| Qoder | `.qoder/skills/impeccable-skill/` | `~/.qoder/skills/impeccable-skill/` |

## Example prompts

- "Install Impeccable in this repo for Claude Code and Cursor with project scope, then walk me through creating `PRODUCT.md` and `DESIGN.md`."
- "Our Astro landing page looks like generic AI slop—use Impeccable to audit what is wrong and refine typography, color, and layout."
- "Set up `/impeccable live` against our local dev server so I can compare hero variations and save the winner."
- "Add `npx impeccable detect` to GitHub Actions with SARIF output and exempt our intentional brand font `Inter` without turning off the rule for other fonts."

## Validation

Run the portable skill validator across all supported clients:

```bash
/Users/svenkalbhenn/.gemini/config/skills/new-skill/scripts/validate-skill.sh \
  skills/impeccable-skill \
  --clients claude,codex,cursor,antigravity,opencode,qoder \
  --strict-portable
```

Verify an Impeccable-configured project directory (and optionally run `detect`):

```bash
skills/impeccable-skill/scripts/verify-impeccable-setup.sh /path/to/web-project
skills/impeccable-skill/scripts/verify-impeccable-setup.sh --detect-target src /path/to/web-project
```

For client discovery, confirm `impeccable-skill` appears in `/skills` (Codex, Qoder) or ask your assistant which skills are available in the workspace.

## Related skills

- [design-system-extract](../design-system-extract/SKILL.md) — Use beforehand to extract a site-wide global design system from mockups, URLs, Stitch designs, exports, or screenshots into a sealed `DESIGN.md` handoff.
- [astro-architecture-extract](../astro-architecture-extract/SKILL.md) — Use beforehand to extract the Astro + React website architecture (pages, islands, Content Collections, multilanguage support) into a sealed `ARCHITECTURE.md` handoff.
- [astro-project](../astro-project/SKILL.md) — Use `astro-project` first when scaffolding a new Astro + React + Tailwind CSS v4 + shadcn/ui site from scratch, then use `impeccable-skill` to set up Impeccable and craft or refine the design.

## License

Licensed under the Creative Commons Attribution 4.0 International Public License; see [LICENSE](../../LICENSE).
