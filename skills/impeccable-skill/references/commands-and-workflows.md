# Commands and Design Workflows

Reference for choosing and sequencing Impeccable commands (`https://impeccable.style/docs/`) when building a new website or improving an existing interface.

> Replace `/impeccable` with `$impeccable` when using Codex / Codex CLI.

## Command vocabulary

### Setup and systematizing

| Command | Purpose | When to run |
| --- | --- | --- |
| `/impeccable init` | Generate `./PRODUCT.md` from codebase scan and targeted questions | First run in any project |
| `/impeccable document` | Capture existing tokens, typography, colors, and component rules into `./DESIGN.md` and `.impeccable/design.json` | When an existing UI or design system already exists |
| `/impeccable extract` | Pull repeated CSS or component patterns into reusable design tokens | When duplicated styles accumulate across pages |
| `/impeccable hooks` | Manage automatic design hooks (`on`, `off`, `status`, `ignore-rule`, `ignore-file`, `ignore-value`, `reset`) | When tuning real-time detector feedback |

### Creating and planning

| Command | Purpose | When to run |
| --- | --- | --- |
| `/impeccable <goal>` | General entry point to create a new page or reshape an existing interface | Any open-ended design request |
| `/impeccable shape` | Plan information architecture, UX flows, and mockups before writing code | Before building a complex new page or multi-step flow |
| `/impeccable craft` | Deprecated alias for general new-work requests | Prefer `/impeccable <goal>` or `/impeccable shape` instead |

### Evaluating quality and UX

| Command | Purpose | When to run |
| --- | --- | --- |
| `/impeccable audit` | Technical, accessibility, responsiveness, and design-system check ranked P0 (blocking) to P3 (polish) | Before redesigning or before shipping |
| `/impeccable critique` | Scored UX evaluation against usability heuristics and information architecture ranked P0–P3 | When a page feels confusing or lacks clear hierarchy |

### Steering and refining visuals

| Command | Purpose | When to run |
| --- | --- | --- |
| `/impeccable bolder` | Give timid, generic UI stronger visual presence and contrast | Page looks flat or cookie-cutter |
| `/impeccable quieter` | Calm down overly loud, dense, or visually competing UI | Too many accents, borders, or competing badges |
| `/impeccable distill` | Strip unnecessary visual elements and reduce cognitive load | Interface feels bloated or cluttered |
| `/impeccable colorize` | Apply purposeful color hierarchy for actions and semantic states | Page looks washed-out or arbitrarily colored |
| `/impeccable typeset` | Fix font pairing, type scale, hierarchy, measure, and vertical rhythm | Headings, body, and metadata lack contrast or rhythm |
| `/impeccable layout` | Fix grid structure, spacing scale, alignment, and visual grouping | Elements feel cramped, misaligned, or card-in-card heavy |
| `/impeccable animate` | Add restrained, meaningful transitions and interaction feedback | State changes feel abrupt or lifeless |
| `/impeccable delight` | Add high-craft micro-interactions and memorable details | Core layout is solid and needs polish |
| `/impeccable overdrive` | Implement advanced visual effects (shaders, spring physics, scroll-driven motion) | Hero showcases or expressive marketing pages |

### Hardening, copy, and shipping

| Command | Purpose | When to run |
| --- | --- | --- |
| `/impeccable clarify` | Tighten unclear UX microcopy, labels, headings, and empty/error messages | Copy is wordy, vague, or inconsistent |
| `/impeccable adapt` | Make layouts resilient across mobile, tablet, and desktop viewports | Layouts break or crowd on narrow/wide screens |
| `/impeccable harden` | Fix edge cases: long text clipping, overflow, i18n, loading, empty, and error states | Before production launch |
| `/impeccable optimize` | Improve rendering, asset loading, and heavy layout/animation performance | Page feels sluggish or fails Core Web Vitals checks |
| `/impeccable onboard` | Design first-run experiences, empty states, and progressive onboarding | New users face blank screens or unclear setup |
| `/impeccable polish` | Final pre-ship pass cleaning spacing, alignment, states, and AI "tells" | Last step before running `detect` and merging |

### Live browser iteration and variants

| Command | Purpose | When to run |
| --- | --- | --- |
| `/impeccable live` | Open interactive browser overlay on a running dev server to pick elements, preview variants, or steer page-wide | Visual iteration on a running Astro, Vite, Next.js, SvelteKit, Nuxt, or HTML site |
| `/impeccable generate` | Generate alternative variations of a target component or section | Exploring visual options for a hero, pricing table, or card |

## Symptom-to-command cheat sheet

- **Generic "AI slop" look (overused fonts, default gradients, identical cards):** `/impeccable document` -> `/impeccable audit` -> `/impeccable bolder` + `/impeccable typeset` + `/impeccable colorize`
- **Cluttered or noisy dashboard/landing page:** `/impeccable critique` -> `/impeccable distill` or `/impeccable quieter` -> `/impeccable layout`
- **Broken mobile views, long-string overflow, missing error states:** `/impeccable adapt` -> `/impeccable harden`
- **Confusing CTAs, form labels, or error messages:** `/impeccable clarify`
- **Ready to ship:** `/impeccable polish` -> `npx impeccable detect <src>`

## End-to-end recipes

### Recipe 1: Create a new website or page

1. Ensure the project skeleton exists (for a new Astro + React + Tailwind + shadcn/ui site, scaffold it first with `astro-project`).
2. Run `/impeccable init` to create `./PRODUCT.md`.
3. Run `/impeccable shape <page or flow>` to plan layout and decide between comp-led mockups or code-led implementation.
4. Build the page with `/impeccable <goal>`, then lock established tokens with `/impeccable document`.
5. Run `/impeccable adapt`, `/impeccable harden`, and `/impeccable polish`, then verify with `npx impeccable detect src/`.

### Recipe 2: Improve an existing website

1. Run `/impeccable init` (if `./PRODUCT.md` is missing) and `/impeccable document` (to record the current `./DESIGN.md` so edits stay on-brand).
2. Run `/impeccable audit` and `/impeccable critique`; address P0 and P1 findings first.
3. Apply focused steering commands (`layout`, `typeset`, `colorize`, `clarify`, `bolder`, or `quieter`) rather than vague "make it pop" prompts.
4. Run `/impeccable polish` and finish with `npx impeccable detect src/`.

### Recipe 3: Iterate visually in Live Mode

1. Start your local development server (Vite, Astro, Next.js, SvelteKit, Nuxt, or plain HTML).
2. Run `/impeccable live` in your agent chat.
3. Choose one of two modes in the browser overlay:
   - **Pick:** Click a specific element, describe the change or pick a direction (such as `bolder`, `quieter`, `layout`, or `typeset`), cycle through generated in-place variations (default 3), and click **Accept** (writes cleanly to source and removes preview code) or **Discard**.
   - **Steer:** Describe a page-wide direction (for example, clarifying key information across the page) without isolating a single element.
4. Re-run `npx impeccable detect` after accepting changes.
