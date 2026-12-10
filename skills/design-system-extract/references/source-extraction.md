# Source Extraction and Reconciliation

Branch-specific extraction instructions for global design-system values across supported sources. Extract only site-wide primitives across the 11 domains (themes, colors, typography, fonts, spacing, layout widths, breakpoints, radii, shadows, motion, and global assets).

## 1. React / Tailwind mockup or codebase

Inspect project configuration and global style entry points read-only:

- **Tailwind config and presets:** `tailwind.config.{js,cjs,mjs,ts}` for `theme`, `extend`, `colors`, `fontFamily`, `fontSize`, `spacing`, `screens`, `borderRadius`, `boxShadow`, `transitionDuration`, `transitionTimingFunction`, `keyframes`, and `container`.
- **Tailwind v4 CSS-first tokens:** `src/styles/global.css`, `src/index.css`, `app.css`, or `styles/*.css` for `@theme`, `@theme inline`, `@custom-variant dark`, and `@utility` container rules.
- **CSS custom properties & themes:** `:root`, `.dark`, `[data-theme="..."]`, and `@media (prefers-color-scheme: dark)` blocks; capture semantic tokens (`--background`, `--foreground`, `--primary`, `--radius`, etc.) and any `components.json` (`shadcn/ui` style/baseColor/cssVariables).
- **Fonts:** `@font-face` declarations, `@fontsource/*` imports, `next/font` or Astro `<Font>` / `<link>` tags in root layouts (`Layout.astro`, `index.html`, `_app.tsx`, `layout.tsx`), weights, and `font-display`.
- **Layout widths & breakpoints:** Global container classes (`max-w-*`, `container`, section horizontal padding conventions, prose measure classes) and custom media queries.
- **Motion:** Global transition utility defaults, CSS `@keyframes`, `prefers-reduced-motion` rules, and shared motion token constants (e.g., `src/lib/motion.ts` or Framer Motion theme config) if used site-wide.
- **Global assets:** `public/` and `src/assets/` for favicons, manifest icons, light/dark logos/wordmarks, brand illustrations, and icon library dependencies (`lucide-react`, `@heroicons/react`, custom SVG sprite).

Boundary check: ignore one-off component styles or page-specific hacks unless repeated across multiple surfaces as an unmistakable site-wide primitive.

## 2. Live URL (requires internal browser)

Use the internal browser (or browser subagent) to inspect live computed values without modifying the site:

- **Viewports:** Inspect at desktop (`1280x800` or `1440x900`), tablet (`768x1024`), and mobile (`390x844`) to verify responsive typography, container widths, gutters, and breakpoints.
- **Root & global selectors:** Read computed styles (`getComputedStyle`) on `html`, `body`, `main`, headings (`h1`–`h6`), `p`, `a`, and baseline form/button controls (global defaults only, not component layout anatomy).
- **CSS variables & modes:** Dump `:root` custom properties from accessible stylesheets (`document.styleSheets` where same-origin) and test dark/light mode toggles (`.dark`, `data-theme`, `prefers-color-scheme`).
- **Fonts:** Query `document.fonts` for loaded `family`, `weight`, `style`, `status`, and stylesheet `<link>` / `@font-face` sources.
- **Radii, shadows, motion, assets:** Capture site-wide card/input/pill radii, elevation shadows, CSS `transition-duration` / `transition-timing-function`, favicons, and header/footer logo asset URLs.

Unavailability or block rule:
- If no internal browser tool is available, or if the URL fails to load, requires authentication you do not hold, or presents a CAPTCHA / anti-bot gate, do **not** bypass it with `curl`, scraping workarounds, or guessed values. Record `browser-computed` as `not-run` with the exact reason.

## 3. Stitch design (Stitch MCP optional, or Stitch export)

### When Stitch MCP is available

1. Identify the target project (`get_project` or `list_projects`).
2. Read project-level design systems via `list_design_systems`.
3. Inspect multiple screens via `list_screens` and `get_screen` to separate global tokens from screen-specific layouts.
4. Download screen HTML or screenshot artifacts with `download_file` using `html_code.name` or `screenshot.name` (`projects/{project}/files/{file}`). Never fetch raw `download_url` links directly with HTTP tools because they require credentials and return a JSON wrapper.
5. Extract Tailwind/CSS variables, `<link>` font tags, color palette, typography scale, spacing/container rules, radii, shadows, and asset URLs across screens.

### When Stitch MCP is unavailable

- Inspect any user-provided Stitch HTML/CSS/screenshot exports on disk.
- Record `stitch-mcp` as `not-run` in the Verification & Check Ledger with the reason (e.g., "Stitch MCP server not configured or unavailable in this session").

## 4. Exports (token JSON, CSS/SCSS/HTML, style guides)

- Parse W3C Design Tokens (`*.tokens.json`), Style Dictionary JSON, Figma variable/style exports, Tailwind preset JS/TS files, CSS/SCSS variable sheets, or exported HTML/style-guide specs.
- Preserve original token names alongside resolved values (hex/oklch/hsl, `rem` + `px` at root `16px` or observed root `font-size`).

## 5. Screenshots (visual inspection)

When screenshots are the primary or supplementary source:

- Compare multiple screens/states (desktop + mobile, light + dark) to confirm which colors, font pairings, surface elevations, radii, and spacing rhythms are truly global.
- Label **every** value estimated solely from pixels as `[inferred]` (for example, `#0F172A [inferred]`, `16px [inferred]`).
- Mark non-observable technical details (`@font-face` files/licenses, exact CSS variable names, exact breakpoint pixel thresholds, `cubic-bezier` motion curves, `prefers-reduced-motion` rules) as `[unverified]` and note the unavailable checks as `not-run`.

## 6. Multi-source combination & conflict resolution

Combine all inspected sources into one canonical set of global tokens using this precedence order:

1. **Authoritative code/token definitions & live computed browser styles** (tie-break: live computed styles win for rendered reality; code tokens win for intended semantic naming—record both if they diverge).
2. **Stitch structured design system & downloaded Stitch HTML/CSS**.
3. **Static exports & exported style guides**.
4. **Visual screenshot inference** (`[inferred]`).

Conflict & ledger rules:
- Never silently pick one value when two authoritative sources disagree. Record each conflict in `## Conflicts, Inferred Values & Open Gaps` with the area, conflicting values per source, winning value, and rationale.
- Account for every source/check category in `## Verification & Check Ledger` (`code-tokens`, `browser-computed`, `stitch-mcp`, `exports`, `screenshots-visual`, `impeccable`, `handoff-seal-validation`) using statuses `pass`, `warn`, `not-run`, or `fail`.
