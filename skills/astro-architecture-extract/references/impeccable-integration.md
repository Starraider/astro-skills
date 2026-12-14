# Impeccable Integration (Optional)

Optional workflow for enriching website architecture extraction when Impeccable (`impeccable-skill` or the `npx impeccable` CLI) is available.

## 1. Detect availability

Check whether Impeccable is present in the workspace or harness without installing anything unprompted:

- Skill directories: `.claude/skills/impeccable`, `.agents/skills/impeccable`, `.cursor/skills/impeccable`, `.opencode/skills/impeccable`, `.qoder/skills/impeccable`, `~/.gemini/config/skills/impeccable`, `vendor/impeccable`, or the sibling `impeccable-skill` in this plugin.
- Workspace metadata: `PRODUCT.md`, `DESIGN.md`, `.impeccable/config.json`, or `.impeccable/design.json`.
- CLI availability: `command -v node` and `command -v npx`, plus whether `npx impeccable --version` works in the environment.

If none of these are usable (for example, Impeccable is not installed and offline/sandbox limits prevent `npx impeccable`), record `impeccable` as `not-run` in the Verification & Check Ledger with the exact reason and continue cleanly. Do not install Impeccable on your own.

## 2. Read-only architectural enrichment when available

When Impeccable is available:

1. **Consume existing context files read-only:**
   - Read `./PRODUCT.md` (audience, product purpose, primary user flows) if present to align route hierarchy, CTA priorities, and content collection structure with product intent.
   - Read `./DESIGN.md` or `.impeccable/design.json` if present to cross-check global breakpoints, theme toggles (e.g., dark mode island requirement), and asset/icon systems without duplicating visual token tables inside `ARCHITECTURE.md`.
2. **Gather layout and structural findings (`npx impeccable detect`):**
   - When readable local mockup source files or a live URL are in scope and `npx impeccable` is executable, run read-only layout checks:
     ```bash
     npx impeccable detect --json --scope layout <local-src-or-url>
     ```
   - When a live URL is in scope, optionally check mobile layout constraints as well:
     ```bash
     npx impeccable detect --json --scope layout --viewport 390x844 <url>
     ```
   - Interpret exit codes strictly:
     - `0`: clean scan (note any layout advisories relevant to Astro layouts/islands).
     - `2`: primary findings detected (record layout/overflow/responsiveness/structural findings that affect page shells, responsive navigation islands, or component boundaries in `## Architecture Health & Impeccable Notes`).
     - `1`: scan failure (report failure reason in the Verification & Check Ledger without fabricating findings).
3. **Preserve scope and read-only safety:**
   - Do **not** run code-mutating or steering Impeccable commands (`/impeccable live`, `bolder`, `quieter`, `distill`, `colorize`, `typeset`, `layout`, `polish`, `harden`, `adapt`, `generate`, `init`, `document`) during extraction.
   - Do **not** create or modify `PRODUCT.md`, `DESIGN.md`, or `.impeccable/*` during `astro-architecture-extract`.

## 3. Reporting in `ARCHITECTURE.md`

- Summarize Impeccable status in the Handoff Header (`Used (read-only context/detect)` or `not-run (<reason>)`).
- Record layout/structural advisories (e.g., mobile overflow requiring a responsive drawer island, missing landmark structure in base layout, or `PRODUCT.md` user-journey alignment notes) in `## Architecture Health & Impeccable Notes`.
- Record the exact outcome in `## Verification & Check Ledger` under `impeccable` (`pass`, `warn`, `not-run`, or `fail`).
