---
name: astro-architecture-extract
description: "Extract the architecture (pages, React components, content collections and multilanguage support) from a React/Tailwind mockup, URL, Stitch design, export, or screenshots; combine available sources into a sealed ARCHITECTURE.md handoff for building an Astro + React website. Use before scaffolding or implementing pages/components. Do not use for global design tokens (use design-system-extract), scaffolding code (use astro-project), or building individual components."
license: CC-BY-4.0
compatibility: "Analysis needs readable mockup resources; URL sources require the internal browser, and Stitch-MCP is optional. Unavailable checks are reported as not-run."
---

# Astro Architecture Extract

## Outcome

Produce a sealed, site-wide `ARCHITECTURE.md` handoff specifying the Astro + React website architecture (site and rendering strategy, pages/routes/layouts, static Astro vs. interactive React islands with hydration directives, Astro Content Collections and schemas, multilanguage/i18n plan, navigation/forms/integrations, and build order) combined across all available mockup sources.

Scope boundary: architecture handoff only. Never extract global visual design tokens (use `design-system-extract`), scaffold or modify Astro project code (use `astro-project`), or implement individual components or pages.

## Workflow

1. **Enforce scope boundary and inventory available sources.**
   - Confirm the request targets site-level Astro + React architecture. Redirect pure global visual-token requests to `design-system-extract`, project scaffolding to `astro-project`, and single-component implementation out of scope.
   - Inventory all provided sources (React/Tailwind mockup files, live URLs, Stitch project/screen IDs or exports, sitemaps/wireframes/HTML/CMS exports, screenshots) and any existing `DESIGN.md`, `PRODUCT.md`, or `.impeccable/` metadata.
   - Check tool availability: readable local files, internal browser (for URLs), Stitch MCP (optional), and Impeccable (`impeccable-skill` / `npx impeccable`, optional).
   - Check whether `./ARCHITECTURE.md` (or the requested output path) already exists; never overwrite an existing `ARCHITECTURE.md` without explicit user confirmation.
   - Completion: site-level Astro + React architecture scope is confirmed, every source and optional tool is classified as `available` or `not-run` with reason, and output overwrite safety is resolved.

2. **Extract architectural signals from every available source.**
   - Follow [Source extraction and reconciliation](references/source-extraction.md) for each available branch (React/Tailwind mockup, live URL via internal browser, Stitch MCP or Stitch export, static exports, and screenshots).
   - Extract routes and page archetypes, shared layouts/chrome, static vs. interactive UI components, repeated structured or editorial content types, forms/search/integrations, and language/locale signals.
   - Never fabricate runtime behavior, API endpoints, CMS schemas, or locale coverage when a source or tool is unavailable; label pixel-only deductions `[inferred]`, non-observable internals `[unverified]`, and skipped checks `not-run`.
   - Completion: raw architectural observations with source provenance exist for every available source, and every unavailable source or tool check is recorded as `not-run` with its reason.

3. **Map findings to Astro + React architecture and apply optional Impeccable checks.**
   - Follow [Astro and React architecture mapping rules](references/astro-mapping-rules.md) to classify every UI block as zero-JS `.astro` vs. hydrated `.tsx` React island (with explicit `client:*` directives and single-island boundaries for compound `shadcn/ui` primitives), design Astro Content Layer API collections (`src/content.config.ts`, `glob`/`file` loaders, `astro/zod`, `entry.id`, `render(entry)` — never legacy `src/content/config.ts` or `post.slug`), and specify multilanguage/i18n support (Astro `i18n` config, locale routing, localized content/UI dictionaries, RTL/`hreflang`, or explicit single-language rationale).
   - Reconcile multi-source conflicts using deterministic precedence: readable code/router/schema definitions & live browser DOM > Stitch screens/downloaded HTML > static exports > screenshot inference. Log every conflict explicitly.
   - If Impeccable is available, follow [Impeccable integration](references/impeccable-integration.md) for read-only structural/context checks without editing source files or running steering commands; otherwise record `impeccable` as `not-run`.
   - Completion: mapped routes, Astro/React component inventory, Content Layer schemas, i18n strategy, logged conflicts, and Impeccable findings (or `not-run` status) are prepared.

4. **Write and seal `ARCHITECTURE.md`.**
   - Populate [Sealed ARCHITECTURE.md template](templates/ARCHITECTURE.md.template) at the target output path (default `./ARCHITECTURE.md`).
   - Include all 7 architectural sections, Source Inventory & Provenance, Conflicts/Inferred Decisions & Open Gaps, Architecture Health & Impeccable Notes, the Verification & Check Ledger (listing every run and `not-run` check), and the **Handoff Seal** block (`Status: SEALED`, `Scope: Astro + React Website Architecture Only`, and consumer contract).
   - Completion: target `ARCHITECTURE.md` contains all required sections, explicit provenance and check ledger entries, zero unresolved template placeholders or draft markers, and a completed `Status: SEALED` handoff block.

5. **Validate the sealed handoff.**
   - Run [Architecture handoff validator](scripts/validate-architecture-handoff.py):
     ```bash
     python3 scripts/validate-architecture-handoff.py <path-to-ARCHITECTURE.md> --strict
     ```
   - Summarize extracted pages/routes, Astro vs. React islands, Content Collections, multilanguage recommendation, sources combined, conflicts/gaps, checks marked `not-run`, and validation exit status.
   - Completion: `validate-architecture-handoff.py --strict` exits `0` and the user receives the path to the sealed `ARCHITECTURE.md` plus an accurate summary of verified vs. `not-run` checks.

## Safety

- Side effects: writes `ARCHITECTURE.md` only. Source mockups, URLs, Stitch projects, exports, `DESIGN.md`, `PRODUCT.md`, and `.impeccable/*` are treated read-only; no project scaffolding or code generation is performed.
- Never overwrite an existing `ARCHITECTURE.md` without explicit user confirmation.
- Never fabricate runtime APIs, auth flows, CMS bindings, or locale routes when a source or tool is unavailable; report those checks as `not-run`.
- Never copy credentials, API keys, or secrets from URLs, exports, or config files into `ARCHITECTURE.md`.

## Resources

- [Source extraction and reconciliation](references/source-extraction.md)
- [Astro and React architecture mapping rules](references/astro-mapping-rules.md)
- [Impeccable integration](references/impeccable-integration.md)
- [Sealed ARCHITECTURE.md template](templates/ARCHITECTURE.md.template)
- [Architecture handoff validator](scripts/validate-architecture-handoff.py)
