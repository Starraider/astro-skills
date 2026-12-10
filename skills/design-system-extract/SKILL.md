---
name: design-system-extract
description: "Extract the global design system (colors, typography, spacing, radii, shadows, motion, layout widths, breakpoints, themes, fonts, assets) from a React/Tailwind mockup, URL, Stitch design, export, or screenshots; combine available sources. Use for site-wide extraction before components. Do not use for one component, section, or page."
license: CC-BY-4.0
compatibility: "Analysis needs readable mockup resources; URL sources require the internal browser, and Stitch-MCP is optional. Unavailable checks are reported as not-run."
---

# Design System Extract

## Outcome

Produce a sealed, site-wide `DESIGN.md` handoff containing only global design-system values (themes, colors, typography, fonts, spacing, layout widths, breakpoints, radii, shadows, motion, and global assets) combined across all available mockup sources, ready for downstream component-level skills to consume.

Scope boundary: global values only. Never analyze, extract, design, or build a single component, section, or page; route those requests to a component-level skill (after site-wide extraction if no sealed `DESIGN.md` exists).

## Workflow

1. **Enforce scope boundary and inventory available sources.**
   - Confirm the request targets site-wide global design tokens. If the user asks to analyze, extract, or build a single component, section, or page, decline that scope and redirect to a component-level skill (offering global extraction first only if no sealed `DESIGN.md` exists).
   - Inventory all provided sources: React/Tailwind mockup files, live URLs, Stitch project/screen IDs or exports, token/CSS/HTML/Figma exports, and screenshots.
   - Check tool availability: readable local files, internal browser (for URLs), Stitch MCP (optional), and Impeccable (`impeccable-skill` / `npx impeccable`, optional).
   - Check whether `./DESIGN.md` (or the requested output path) already exists; never overwrite an existing `DESIGN.md` without explicit user confirmation.
   - Completion: global-only scope is confirmed, every provided source and optional tool is classified as `available` or `not-run` with reason, and output path overwrite safety is resolved.

2. **Extract global values from every available source.**
   - Follow [Source extraction and reconciliation](references/source-extraction.md) for each available source branch (React/Tailwind mockup, live URL via internal browser, Stitch MCP or Stitch export, design/CSS/token exports, and screenshots).
   - Extract only site-wide values across all 11 domains: themes, colors, typography, fonts, spacing, layout widths, breakpoints, radii, shadows, motion, and global assets.
   - Never fabricate hex values, font files, breakpoint widths, motion curves, or computed styles when a source or tool is unavailable; label screenshot-only estimates `[inferred]` and record skipped checks as `not-run`.
   - Completion: raw global observations with source provenance exist for every available source, and every unavailable source or tool check is recorded as `not-run` with its reason.

3. **Reconcile multi-source values and apply optional Impeccable checks.**
   - Combine sources using deterministic precedence: explicit code/token definitions and live computed browser styles > Stitch structured design systems/HTML exports > static exports > visual screenshot inference. Log every conflict and its resolution explicitly.
   - If Impeccable is available, follow [Impeccable integration](references/impeccable-integration.md) to align `DESIGN.md` structure and optionally run read-only global checks without editing mockup sources or invoking component-level steering commands. If unavailable, record `impeccable` as `not-run`.
   - Completion: unified global token tables, explicit conflict decisions, `[inferred]`/`[unverified]` gap markers, and Impeccable findings (or `not-run` status) are prepared.

4. **Write and seal `DESIGN.md`.**
   - Populate [Sealed DESIGN.md template](templates/DESIGN.md.template) at the target output path (default `./DESIGN.md`).
   - Include all 11 global domains, the Source Inventory & Provenance table, Conflicts/Inferred Values & Open Gaps, Design Health & Impeccable Notes, the Verification & Check Ledger (listing every run and `not-run` check), and the **Handoff Seal** block (`Status: SEALED`, `Scope: Global Design System Only`, and consumer rules forbidding downstream component work from silently redefining global tokens).
   - Completion: target `DESIGN.md` contains all required global domains, explicit provenance and check ledger entries, zero placeholder markers, and a completed `Status: SEALED` handoff block.

5. **Validate the sealed handoff.**
   - Run [Design handoff validator](scripts/validate-design-handoff.py):
     ```bash
     python3 scripts/validate-design-handoff.py <path-to-DESIGN.md> --strict
     ```
   - Summarize extracted global domains, sources combined, conflicts/gaps, checks marked `not-run`, and validation exit status.
   - Completion: `validate-design-handoff.py --strict` exits `0` and the user receives the path to the sealed `DESIGN.md` plus an accurate summary of verified vs. `not-run` checks.

## Safety

- Side effects: writes `DESIGN.md` (and `.impeccable/design.json` only if the user explicitly requests Impeccable sync). Source mockups, URLs, Stitch projects, and exports are treated read-only.
- Never overwrite an existing `DESIGN.md` without explicit user confirmation.
- Never fabricate computed styles, font licenses, breakpoint widths, or motion timings when a source or tool is unavailable; report those checks as `not-run`.
- Never expand into single-component, single-section, or single-page extraction or implementation.
- Never copy credentials, API keys, or secrets from URLs, exports, or config files into `DESIGN.md`.

## Resources

- [Source extraction and reconciliation](references/source-extraction.md)
- [Impeccable integration](references/impeccable-integration.md)
- [Sealed DESIGN.md template](templates/DESIGN.md.template)
- [Design handoff validator](scripts/validate-design-handoff.py)
