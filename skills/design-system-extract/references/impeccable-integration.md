# Impeccable Integration (Optional)

Optional workflow for enriching global design-system extraction when Impeccable (`impeccable-skill` or the `npx impeccable` CLI) is available.

## 1. Detect availability

Check whether Impeccable is present in the workspace or harness without installing anything unprompted:

- Skill directories: `.claude/skills/impeccable`, `.agents/skills/impeccable`, `.cursor/skills/impeccable`, `.opencode/skills/impeccable`, `.qoder/skills/impeccable`, `~/.gemini/config/skills/impeccable`, `vendor/impeccable`, or the sibling `impeccable-skill` in this plugin.
- Workspace metadata: `.impeccable/design.json`, `.impeccable/config.json`, or an existing `PRODUCT.md`.
- CLI availability: `command -v node` and `command -v npx`, plus whether `npx impeccable --version` works in the environment.

If none of these are usable (for example, Impeccable is not installed and offline/sandbox limits prevent `npx impeccable`), record `impeccable` as `not-run` in the Verification & Check Ledger with the exact reason and continue cleanly. Do not install Impeccable on your own.

## 2. Read-only global enrichment when available

When Impeccable is available:

1. **Align `DESIGN.md` format for downstream compatibility:**
   - Ensure `DESIGN.md` clearly separates visual tokens (colors, typography, fonts, spacing, layout, radii, shadows, motion) from product copy/business context (`PRODUCT.md`) so downstream Impeccable workflows (`/impeccable audit`, `/impeccable polish`, `npx impeccable detect`) can consume `./DESIGN.md` directly.
   - If `.impeccable/design.json` already exists in the project, read it as an input source and reconcile any differences with code/browser/Stitch sources.
2. **Gather global deterministic findings (`npx impeccable detect`):**
   - When readable local mockup source files or a live URL are in scope, run read-only global checks:
     ```bash
     npx impeccable detect --json --scope type,color,layout <local-src-or-url>
     ```
   - Interpret exit codes strictly:
     - `0`: clean scan (still inspect advisories if relevant to global tokens).
     - `2`: primary findings detected (record site-wide token/typography/contrast/layout findings in `## Design Health & Impeccable Notes`).
     - `1`: scan failure (report failure reason in the Verification & Check Ledger without fabricating findings).
   - If the project uses `/impeccable document` signals, inspect them read-only or ask before overwriting an existing `./DESIGN.md`.
3. **Preserve scope and read-only safety:**
   - Do **not** run component-level steering or code-mutating commands (`/impeccable live`, `bolder`, `quieter`, `distill`, `colorize`, `typeset`, `layout`, `polish`, `harden`, `adapt`, `generate`) during extraction.
   - Do **not** write `.impeccable/design.json` unless the user explicitly asks to initialize or sync `.impeccable/` metadata.

## 3. Reporting in `DESIGN.md`

- Summarize Impeccable status in the Handoff Header (`Used (read-only detect)` or `not-run (<reason>)`).
- Record global advisories (e.g., overused default font flags, contrast warnings on semantic surface/text pairs, inconsistent scale steps) in `## Design Health & Impeccable Notes`.
- Record the exact outcome in `## Verification & Check Ledger` under `impeccable` (`pass`, `warn`, `not-run`, or `fail`).
