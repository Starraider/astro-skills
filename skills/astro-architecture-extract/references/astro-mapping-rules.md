# Astro and React Architecture Mapping Rules

Rules for translating extracted mockup/source signals into an idiomatic Astro v6+ and React architecture aligned with `astro-project`.

## 1. Rendering Strategy (SSG vs. On-Demand SSR)

- **Default to static (`output: 'static'`):** Recommend full static site generation (SSG) for marketing sites, portfolios, documentation, blogs, and catalog sites whose content is known at build time.
- **Targeted on-demand SSR (`export const prerender = false`):** Recommend adding an Astro server adapter (`@astrojs/node`, `@astrojs/vercel`, `@astrojs/cloudflare`, etc.) and opting specific routes out of prerendering **only** when observed features require server execution at request time:
  - Authenticated user sessions, dashboards, or gated routes.
  - Server-side form mutations or Astro Actions (`src/actions/index.ts`) that cannot rely purely on static third-party form endpoints.
  - Dynamic server-backed search, personalization, or runtime `Accept-Language` header redirects.
- If a source implies backend behavior without observable endpoints (for example, a screenshot of a contact form or login button), mark the server mechanism `[unverified]` and state both the static-friendly option (external endpoint/static form) and the SSR/Action option.

## 2. Astro Components (`.astro`) vs. React Islands (`.tsx`)

- **Default to zero-JS `.astro` components:** Map static layouts, headers/footers without client state, hero sections, feature grids, static cards, pricing displays without toggles, and prose wrappers to `.astro` components. Static `shadcn/ui` styling (such as `buttonVariants` on an `<a>` tag or a non-interactive `<Badge>`) does not require client JavaScript.
- **Use React `.tsx` islands only for client interactivity:** Map components with stateful interactions (`useState`, `useEffect`, keyboard-driven menus, modals, drawers, tabs, carousels, client-side filtering/search, interactive calculators, complex client-validated forms, theme or client-side locale switchers) to `.tsx` components under `src/components/`.
- **Assign an explicit hydration directive to every React island:**
  - `client:load`: immediately interactive above-the-fold UI (mobile nav drawer/sheet, header search dialog, hero interactive switcher).
  - `client:visible`: interactive sections below the fold (pricing billing toggle, FAQ accordion, carousel, interactive contact/newsletter form).
  - `client:idle`: non-urgent progressive enhancements (cookie consent banner, chat launcher, feedback widget).
  - `client:media="(max-width: 767px)"`: viewport-exclusive islands (mobile-only navigation drawer).
  - `client:only="react"`: strictly browser-only widgets that rely on `window`/`document` during initial render and cannot SSR.
- **Compound `shadcn/ui` single-island rule:** Never split compound Radix/shadcn primitives (`Dialog`, `DropdownMenu`, `Sheet`, `Popover`, `Tabs`, `Select`, `Accordion`, `NavigationMenu`) across `.astro` markup or separate islands. Wrap the entire compound component in one `.tsx` file (e.g., `src/components/MobileNavSheet.tsx`) and hydrate that wrapper once.
- **Cross-island state:** Prefer URL query parameters (e.g., `?category=design` or `?page=2`) or server-rendered Astro props over global client state. Recommend Nano Stores (`nanostores` + `@nanostores/react`) only when two or more independent React islands genuinely share reactive client state (e.g., a header cart counter and a slide-over cart drawer).

## 3. Astro Content Collections (Content Layer API)

Follow Astro v5 / v6+ Content Layer conventions strictly:

- **Config & APIs:** Always specify `src/content.config.ts` importing `defineCollection` from `astro:content`, `glob` or `file` from `astro/loaders`, and `z` from `astro/zod`. Query with `getCollection()` / `getEntry()`, identify entries with `entry.id`, and render Markdown/MDX bodies via `const { Content, headings } = await render(entry)` imported from `astro:content`.
- **Forbidden legacy patterns:** Never recommend `src/content/config.ts`, `legacy.collections`, `type: 'content'`/`type: 'data'`, `post.slug`, or `post.render()`.
- **When to use a collection vs. plain `.astro` pages:**
  - **Markdown / MDX `glob` collection:** Long-form editorial entries sharing a template and schema (blog posts, docs pages, case studies, changelog entries, legal/policy pages). Include `draft: z.boolean().default(false)` for publishable editorial collections, filtered in production via `import.meta.env.PROD ? !data.draft : true`.
  - **JSON / YAML `file` or `glob` collection:** Structured repeating datasets (FAQs, team members, testimonials, pricing plans, navigation items, partners/logos).
  - **Plain `.astro` pages:** Unique, bespoke marketing pages (Home, About, custom Landing pages) with distinct section compositions.
- **Schema notes:** Remember that Astro v6 uses Zod 4 internally (`z.coerce.date()`, `z.boolean().default(false)`, and `image()` helper inside `schema: ({ image }) => ...` for local optimized assets). Always include `astro sync` in the build/verification checklist.

## 4. Multilanguage & i18n Support

Classify every analyzed site explicitly into one of three tiers:

1. **`multilanguage`:** Multiple languages, locale-prefixed URLs (`/en/`, `/de/`), `<link rel="alternate" hreflang>`, or a language switcher were observed in the mockup/URL/Stitch screens/exports, OR explicitly requested by the user.
2. **`single-language (i18n-ready)`:** Only one language is observed in the source, but the user requested future multi-language readiness or clean localization seams.
3. **`single-language`:** Only one language is observed and no multilanguage requirement is indicated (document the single `<html lang="...">` locale and omit unnecessary i18n routing complexity).

When classifying as `multilanguage` (or `single-language (i18n-ready)`):

- **Astro `i18n` config (`astro.config.mjs`):** Specify `locales` (e.g., `['en', 'de']`), `defaultLocale`, `routing.prefixDefaultLocale` (`false` for `/...` + `/de/...`, or `true` when all locales carry prefixes including `/en/...`), and `fallback` mappings if partial translations are expected.
- **Route structure:** Define mirrored routes under `src/pages/<locale>/...` or `src/pages/[locale]/...` (with shared layout props receiving `lang` and `dir`) using Astro's `getRelativeLocaleUrl(locale, path)` helper for internal links.
- **Content Collections localization:** Organize localized entries under `src/content/<collection>/<locale>/...` (or explicit `locale` frontmatter + `translationKey`) and filter queries by `entry.id.startsWith(`${locale}/`)` while stripping the locale prefix when generating `[id]` route params.
- **UI string dictionaries:** Centralize shared chrome/label strings (nav items, buttons, form errors, dates, footer links) in typed modules (`src/i18n/ui.ts` + `useTranslations(locale)` helper) passed down as props to `.astro` components and React islands.
- **Language switcher & SEO:** Specify how the switcher preserves the user's current page across locales (via route/translationKey map with fallback to the target locale home), sets `<html lang={locale} dir={dir}>` (explicitly noting `rtl` support if Arabic/Hebrew/Persian/Urdu locales exist), and emits `<link rel="alternate" hreflang="...">` + `<link rel="canonical">` tags in `Layout.astro`.
