# design-system-extract

Extract the global design system (colors, typography, spacing, radii, shadows, motion, layout widths, breakpoints, themes, fonts, assets) from a React/Tailwind mockup, URL, Stitch design, export, or screenshots; combine available sources. Use for site-wide extraction before components. Do not use for one component, section, or page.

## What this skill solves

Design tokens and global visual rules are often scattered across Tailwind configs, CSS variables, live rendered pages, Stitch designs, static token exports, and screenshots. Skipping a unified global pass before building individual UI parts leads to drifted colors, mismatched radii, broken typography scales, and duplicated overrides. This skill combines every available source using clear precedence rules, marks inferred or unavailable values honestly (`[inferred]`, `not-run`), optionally enriches checks with Impeccable (`impeccable-skill`), and produces a sealed `DESIGN.md` handoff ready for downstream component-level work.

## Use when

- Extracting site-wide global design tokens and visual rules before designing or building components, sections, or pages.
- Combining multiple mockup inputs—such as a React/Tailwind codebase, live URL, Stitch project/export, CSS/token exports, and screenshots—into one canonical, sealed `DESIGN.md`.
- **Not for:** analyzing, extracting, designing, or building a single component, section, or page (use a component-level skill after global extraction).

## Expected outputs

- A sealed `DESIGN.md` covering all 11 global domains (themes, colors, typography, fonts, spacing, layout widths, breakpoints, radii, shadows, motion, and global assets).
- Source Inventory & Provenance, Conflicts/Inferred Values & Open Gaps, Design Health & Impeccable Notes, a Verification & Check Ledger (`pass`/`warn`/`not-run`/`fail`), and a `Status: SEALED` Handoff Seal block.
- Validation output from `scripts/validate-design-handoff.py --strict`.

## Context requirements

- **Mockup resources:** At least one readable global source (React/Tailwind files, CSS/token/HTML exports, screenshots, live URL, or Stitch design).
- **URL sources:** Require the internal browser (or browser subagent); unavailable or blocked URL checks are reported as `not-run` rather than bypassed or guessed.
- **Stitch MCP (optional):** Used when configured to inspect project design systems and screen artifacts via `download_file`; falls back to exports or reports `not-run` if unavailable.
- **Impeccable (optional):** Uses `impeccable-skill` / `npx impeccable` read-only for `DESIGN.md` alignment and global `detect` advisories when available; reported as `not-run` if unavailable.

## Installation

Copy or symlink `skills/design-system-extract/` into the discovery path used by your client:

| Client | Project path | User / global path |
| --- | --- | --- |
| Claude Code | `.claude/skills/design-system-extract/` | `~/.claude/skills/design-system-extract/` |
| Codex | `.agents/skills/design-system-extract/` | `~/.agents/skills/design-system-extract/` |
| Cursor | `.cursor/skills/design-system-extract/` or `.agents/skills/design-system-extract/` | `~/.cursor/skills/design-system-extract/` or `~/.agents/skills/design-system-extract/` |
| Antigravity | `.agents/skills/design-system-extract/` | `~/.gemini/config/skills/design-system-extract/` (IDE) |
| OpenCode | `.opencode/skills/design-system-extract/`, `.agents/skills/design-system-extract/`, or `.claude/skills/design-system-extract/` | `~/.config/opencode/skills/design-system-extract/`, `~/.agents/skills/design-system-extract/`, or `~/.claude/skills/design-system-extract/` |
| Qoder | `.qoder/skills/design-system-extract/` | `~/.qoder/skills/design-system-extract/` |

## Example prompts

- "Extract the global design system from our React/Tailwind mockup in `./mockup`, the live staging URL `https://staging.example.com`, and our dark-mode screenshots into a sealed `DESIGN.md`, and include Impeccable checks if available."
- "We have a Stitch project export (`./stitch-export/`) and desktop/mobile screenshots, without Stitch MCP or a browser. Extract all global tokens into `DESIGN.md` and mark unavailable checks as `not-run`."
- "Read `./tokens.json` and `./src/styles/global.css` to build a site-wide `DESIGN.md` covering themes, colors, typography, fonts, spacing, layout widths, breakpoints, radii, shadows, motion, and global assets before we start building components."
- "Analyze this React mockup and build our PricingTable component and Hero section in Astro." *(Boundary check: routes single-component and single-section requests to a component-level skill instead of running component work inside `design-system-extract`.)*

## Validation

Run the portable skill validator across all supported clients:

```bash
/Users/svenkalbhenn/.gemini/config/skills/new-skill/scripts/validate-skill.sh \
  skills/design-system-extract \
  --clients claude,codex,cursor,antigravity,opencode,qoder \
  --strict-portable
```

Validate with the open Agent Skills CLI:

```bash
skills-ref validate skills/design-system-extract
```

Validate a generated `DESIGN.md` handoff:

```bash
python3 skills/design-system-extract/scripts/validate-design-handoff.py DESIGN.md --strict
```

For client discovery, confirm `design-system-extract` appears in `/skills` (Codex, Qoder) or ask your assistant which skills are available in the workspace.

## Related skills

- [astro-architecture-extract](../astro-architecture-extract/SKILL.md) — Use alongside `design-system-extract` to extract pages, layouts, Astro vs. React islands, Content Collections, and multilanguage support into a sealed `ARCHITECTURE.md` handoff.
- [impeccable-skill](../impeccable-skill/SKILL.md) — Optional companion for `DESIGN.md` conventions and deterministic global `npx impeccable detect` checks, as well as downstream UI refinement after extraction.
- [astro-project](../astro-project/SKILL.md) — Scaffolds a new Astro + React + Tailwind CSS v4 + shadcn/ui project where the extracted `DESIGN.md` tokens can be applied.

## License

Licensed under the Creative Commons Attribution 4.0 International Public License; see [LICENSE](../../LICENSE).
