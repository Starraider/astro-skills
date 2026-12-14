# astro-architecture-extract

Extract the architecture (pages, React components, content collections and multilanguage support) from a React/Tailwind mockup, URL, Stitch design, export, or screenshots; combine available sources into a sealed `ARCHITECTURE.md` handoff for building an Astro + React website.

## What this skill solves

Jumping straight from a React mockup, Stitch design, live URL, or screenshot set into Astro scaffolding leads to over-hydrated React islands, broken compound `shadcn/ui` primitives across `.astro` boundaries, legacy Content Collection patterns, and bolted-on multilanguage routing. This skill combines all available mockup sources using clear precedence rules, marks inferred or unavailable details honestly (`[inferred]`, `[unverified]`, `not-run`), optionally reads `DESIGN.md`/`PRODUCT.md` and runs read-only Impeccable layout checks (`impeccable-skill`), and produces a sealed `ARCHITECTURE.md` blueprint ready for `astro-project` and implementation.

## Use when

- Planning the full Astro + React architecture (rendering mode, layouts, pages/routes, static `.astro` vs. interactive `.tsx` islands with `client:*` directives, Content Layer collections, and multilanguage/i18n support) before scaffolding or coding.
- Combining multiple mockup inputs—such as a React/Tailwind codebase, live URL, Stitch project/export, sitemap/CMS/Figma exports, and screenshots—into one canonical, sealed `ARCHITECTURE.md`.
- **Not for:** extracting global visual design tokens (`design-system-extract`), scaffolding and installing an Astro project (`astro-project`), or writing/refining individual UI components (`impeccable-skill`).

## Expected outputs

- A sealed `ARCHITECTURE.md` covering Site Overview & Rendering Strategy, Pages/Routes & Layouts, Astro & React Components/Islands, Content Collections & Data Model, Multilanguage & i18n Support, Navigation/Forms & Integrations, and Recommended Directory Structure & Build Order.
- Source Inventory & Provenance, Conflicts/Inferred Decisions & Open Gaps, Architecture Health & Impeccable Notes, a Verification & Check Ledger (`pass`/`warn`/`not-run`/`fail`), and a `Status: SEALED` Handoff Seal block.
- Validation output from `scripts/validate-architecture-handoff.py --strict`.

## Context requirements

- **Mockup resources:** At least one readable architecture source (React/Tailwind files, HTML/sitemap/CMS/Figma exports, screenshots, live URL, or Stitch design).
- **URL sources:** Require the internal browser (or browser subagent); unavailable or blocked URL checks are reported as `not-run` rather than bypassed or guessed.
- **Stitch MCP (optional):** Used when configured to inspect project screens and download screen HTML/screenshots via `download_file`; falls back to local exports or reports `not-run` if unavailable.
- **Impeccable (optional):** Uses `impeccable-skill` / `npx impeccable` read-only for `PRODUCT.md`/`DESIGN.md` context alignment and `detect --scope layout` checks when available; reported as `not-run` if unavailable.

## Installation

Copy or symlink `skills/astro-architecture-extract/` into the discovery path used by your client:

| Client | Project path | User / global path |
| --- | --- | --- |
| Claude Code | `.claude/skills/astro-architecture-extract/` | `~/.claude/skills/astro-architecture-extract/` |
| Codex | `.agents/skills/astro-architecture-extract/` | `~/.agents/skills/astro-architecture-extract/` |
| Cursor | `.cursor/skills/astro-architecture-extract/` or `.agents/skills/astro-architecture-extract/` | `~/.cursor/skills/astro-architecture-extract/` or `~/.agents/skills/astro-architecture-extract/` |
| Antigravity | `.agents/skills/astro-architecture-extract/` | `~/.gemini/config/skills/astro-architecture-extract/` (IDE) |
| OpenCode | `.opencode/skills/astro-architecture-extract/`, `.agents/skills/astro-architecture-extract/`, or `.claude/skills/astro-architecture-extract/` | `~/.config/opencode/skills/astro-architecture-extract/`, `~/.agents/skills/astro-architecture-extract/`, or `~/.claude/skills/astro-architecture-extract/` |
| Qoder | `.qoder/skills/astro-architecture-extract/` | `~/.qoder/skills/astro-architecture-extract/` |

## Example prompts

- "Extract the Astro + React website architecture from our React/Tailwind mockup in `./mockup`, the live staging URL `https://staging.example.com`, and mobile/desktop screenshots into a sealed `ARCHITECTURE.md`, using Impeccable checks if available."
- "We have a Stitch HTML/screenshot export in `./stitch-export/` and no Stitch MCP, internal browser, or Impeccable CLI. Produce a sealed `ARCHITECTURE.md` with pages, React islands, Content Collections, and i18n needs, marking unavailable checks as `not-run`."
- "Analyze our English and German marketing site screenshots and `./sitemap.xml` to plan Astro `i18n` routing, Content Layer collections in `src/content.config.ts`, and `shadcn/ui` React islands in `ARCHITECTURE.md`."
- "Extract our brand colors, typography scale, and spacing tokens from `./mockup` and scaffold a new Astro project with a PricingTable component." *(Boundary check: routes global visual tokens to `design-system-extract`, project scaffolding to `astro-project`, and individual component implementation out of `astro-architecture-extract`.)*

## Validation

Run the portable skill validator across all supported clients:

```bash
/Users/svenkalbhenn/.gemini/config/skills/new-skill/scripts/validate-skill.sh \
  skills/astro-architecture-extract \
  --clients claude,codex,cursor,antigravity,opencode,qoder \
  --strict-portable
```

Validate with the open Agent Skills CLI:

```bash
skills-ref validate skills/astro-architecture-extract
```

Validate a generated `ARCHITECTURE.md` handoff:

```bash
python3 skills/astro-architecture-extract/scripts/validate-architecture-handoff.py ARCHITECTURE.md --strict
```

For client discovery, confirm `astro-architecture-extract` appears in `/skills` (Codex, Qoder) or ask your assistant which skills are available in the workspace.

## Related skills

- [design-system-extract](../design-system-extract/SKILL.md) — Use alongside or beforehand to extract global visual tokens (colors, typography, spacing, radii, shadows, motion, breakpoints, assets) into a sealed `DESIGN.md`.
- [astro-project](../astro-project/SKILL.md) — Scaffolds the new Astro + React + Tailwind CSS v4 + shadcn/ui project described by `ARCHITECTURE.md`.
- [impeccable-skill](../impeccable-skill/SKILL.md) — Optional companion for `PRODUCT.md`/`DESIGN.md` context, read-only layout `detect` advisories during extraction, and downstream UI refinement after scaffolding.

## License

Licensed under the Creative Commons Attribution 4.0 International Public License; see [LICENSE](../../LICENSE).
