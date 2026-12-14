# Source Extraction and Reconciliation

Branch-specific extraction instructions for website architecture across supported sources. Extract structural signals for pages, layouts, Astro vs. React components, Content Collections, navigation/forms/integrations, and multilanguage/i18n support. Leave global visual tokens (colors, fonts, radii, shadows) to `design-system-extract`.

## 1. React / Tailwind mockup or codebase

Inspect project structure and routing entry points read-only:

- **Routing & pages:** `App.tsx`, `src/routes/**`, `src/pages/**`, `src/app/**`, React Router (`createBrowserRouter`, `<Route>`), TanStack Router, Next.js App/Pages Router, or Astro routes; capture path patterns, dynamic params (`[slug]`, `:id`), nested layouts, redirects, and 404/error views.
- **Layouts & shared chrome:** root shells, headers, navbars, sidebars, footers, announcement bars, and auth/dashboard wrappers.
- **Component interactivity signals:** inspect each component for `useState`, `useEffect`, `useReducer`, `useRef`, `useContext`, event handlers (`onClick`, `onChange`, `onSubmit`), browser APIs (`window`, `localStorage`, `IntersectionObserver`), third-party stateful libraries, and `shadcn/ui`/Radix/Headless UI imports (`Dialog`, `Sheet`, `DropdownMenu`, `Tabs`, `Select`, `Accordion`) to separate static `.astro` candidates from interactive `.tsx` islands.
- **Data & repeated content:** inspect mock data arrays (`src/data/*.ts`, `*.json`), Markdown/MDX folders, CMS queries, or TypeScript interfaces for blog posts, docs, case studies, products, team members, testimonials, FAQs, or pricing tiers that map to Astro Content Collections.
- **Forms, search & integrations:** inspect `<form>` handlers, validation schemas (Zod/React Hook Form), search/filter state, newsletter/contact endpoints, analytics scripts, and map/chart/media embeds.
- **Multilanguage / i18n signals:** check `i18next`/`react-i18next`, `next-intl`, `astro:i18n`, locale JSON dictionaries (`locales/`, `messages/`), language switcher components, URL locale prefixes (`/en/`, `/de/`), `<html lang>` / `dir="rtl"` handling, and localized data fields.

## 2. Live URL (requires internal browser)

Use the internal browser (or browser subagent) to inspect live routes and DOM structure without modifying the site:

- **Viewports:** inspect at desktop (`1280x800` or `1440x900`) and mobile (`390x844`) to detect responsive navigation swaps (desktop nav vs. mobile sheet/drawer), layout shifts, and mobile-only interactive controls.
- **Routes & page archetypes:** catalog navigation links, footer links, breadcrumbs, pagination, and representative detail pages (landing, listing, detail/article, contact/form, legal, 404).
- **Interactive widgets:** identify modals, drawers, tabs, accordions, carousels, client-side filters/search, theme toggles, and form validation states that require React islands.
- **Repeated content patterns:** identify structured lists/cards (articles, docs, catalog items, FAQs, team bios) suitable for Content Collections.
- **Language & locale signals:** inspect `<html lang>` and `dir`, `<link rel="alternate" hreflang="...">`, `<link rel="canonical">`, and visible language switcher links or locale-prefixed URLs.

Unavailability or block rule:
- If no internal browser tool is available, or if the URL fails to load, requires authentication you do not hold, or presents a CAPTCHA / anti-bot gate, do **not** bypass it with `curl`, scraping workarounds, or guessed routes. Record `browser-inspection` as `not-run` with the exact reason.

## 3. Stitch design (Stitch MCP optional, or Stitch export)

### When Stitch MCP is available

1. Identify the target project (`get_project` or `list_projects`).
2. List screens via `list_screens` and inspect screen metadata with `get_screen`.
3. Download screen HTML or screenshot artifacts with `download_file` using `html_code.name` or `screenshot.name` (`projects/{project}/files/{file}`). Never fetch raw `download_url` links directly with HTTP tools because they require credentials and return a JSON wrapper.
4. Across screens, map unique screens to Astro pages/layouts, shared header/footer chrome, interactive patterns (tabs, drawers, modals, filters), repeating card grids to Content Collections, and any multi-language screen variants or language switchers.

### When Stitch MCP is unavailable

- Inspect any user-provided Stitch HTML/screenshot exports on disk.
- Record `stitch-mcp` as `not-run` in the Verification & Check Ledger with the reason (e.g., "Stitch MCP server not configured or unavailable in this session").

## 4. Exports (sitemaps, wireframes, HTML/Figma/CMS schema exports)

- Parse exported sitemaps (`sitemap.xml`, CSV/Markdown route lists), wireframe specs, Figma frame trees/exports, HTML exports, or CMS schema files (`schema.json`, GraphQL/Contentful/Sanity definitions).
- Extract page hierarchy, URL patterns, reusable section/component names, content entity fields/relations, and supported locales.

## 5. Screenshots (visual inspection)

When screenshots are the primary or supplementary source:

- Compare multiple screens and viewports (desktop + mobile) to distinguish shared page chrome/layouts from page-specific sections, static blocks from interactive controls (tabs, dropdowns, modals, filters, drawers), and repeating content cards from one-off copy.
- Check visible UI copy, navigation menus, and header/footer language selectors for multilanguage clues.
- Label **every** structural deduction derived solely from pixels as `[inferred]` (for example, `PricingTierToggle [inferred: interactive island]`, `/blog/[id] [inferred]`).
- Mark non-observable internals (exact API endpoints, form backend handlers, auth/session requirements, full CMS field types, hidden locales, or URL slug conventions) as `[unverified]` and record unavailable source checks as `not-run`.

## 6. Multi-source combination & conflict resolution

Combine all inspected sources into one canonical Astro + React architecture using this precedence order:

1. **Readable codebase/router/schema definitions & live browser DOM/routes** (tie-break: live DOM wins for rendered routes and observable client interactions; code wins for intended component boundaries, data schemas, and internal state—record both if they diverge).
2. **Stitch screens & downloaded Stitch HTML**.
3. **Static exports (sitemaps, wireframes, Figma/CMS schema exports)**.
4. **Visual screenshot inference** (`[inferred]`).

Conflict & ledger rules:
- Never silently drop a conflict between sources (e.g., mockup code has a `/pricing` route missing from live nav, or screenshots show a language switcher absent from code). Record each conflict in `## Conflicts, Inferred Decisions & Open Gaps` with the area, conflicting sources, chosen resolution, and rationale.
- Account for every check category in `## Verification & Check Ledger` (`code-structure`, `browser-inspection`, `stitch-mcp`, `exports`, `screenshots-visual`, `impeccable`, `handoff-seal-validation`) using statuses `pass`, `warn`, `not-run`, or `fail`.
