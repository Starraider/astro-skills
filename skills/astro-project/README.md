# astro-project

Scaffold and configure a new Astro project using official Astro getting-started practices with React, Tailwind CSS v4, shadcn/ui, and Markdown blog Content Collections.

## What this skill solves

Setting up a modern Astro site with React islands, Tailwind CSS v4, shadcn/ui, and type-safe Markdown blog collections requires stitching together several moving parts (`create astro`, `@astrojs/react`, `@tailwindcss/vite`, `tsconfig.json` `@/*` path aliases, `shadcn@latest init` with `rsc: false`, and Astro's `src/content.config.ts` Content Layer API). This skill prevents common misconfigurations—such as using deprecated `@astrojs/tailwind`, legacy `src/content/config.ts`, `post.slug`, or splitting compound shadcn primitives across Astro islands—and verifies the final build.

## Use when

- Creating a new Astro website or personal/project blog from scratch using React and shadcn/ui as the default frontend stack.
- Setting up Astro Content Collections (`src/content.config.ts`) for Markdown blog posts alongside `/blog` and `/blog/[id]` static routes.
- **Not for:** migrating legacy Astro projects, configuring non-React frameworks (Vue, Svelte, Solid), writing editorial blog prose, or implementing general features in an already-configured Astro codebase.

## Expected outputs

- A configured Astro project with `astro.config.mjs` (`@astrojs/react` + `@tailwindcss/vite`), strict `tsconfig.json` (`@/*` alias + `react-jsx`), and `src/layouts/Layout.astro`.
- Initialized `shadcn/ui` (`components.json` with `"rsc": false`, `src/lib/utils.ts`, Tailwind v4 theme variables in global CSS, and starter UI components).
- A working Markdown blog via Content Collections (`src/content.config.ts`, `src/content/blog/hello-world.md`, `src/pages/blog/index.astro`, and `src/pages/blog/[id].astro`).
- Verification output from `scripts/verify-astro-project.sh` including `astro sync` and production build status.

## Context requirements

- **Runtime:** Node.js `>=22.12.0` (or `^24.0.0`) for Astro v6+, plus `pnpm`, `npm`, `yarn`, or `bun`.
- **Network access:** Needed to run `create astro@latest`, install npm dependencies, and fetch `shadcn@latest` registry templates/components.
- **Target path:** An empty or new directory path (non-empty directories require explicit user confirmation).

## Installation

Copy or symlink `skills/astro-project/` into the discovery path used by your client:

| Client | Project path | User / global path |
| --- | --- | --- |
| Claude Code | `.claude/skills/astro-project/` | `~/.claude/skills/astro-project/` |
| Codex | `.agents/skills/astro-project/` | `~/.agents/skills/astro-project/` |
| Cursor | `.cursor/skills/astro-project/` or `.agents/skills/astro-project/` | `~/.cursor/skills/astro-project/` or `~/.agents/skills/astro-project/` |
| Antigravity | `.agents/skills/astro-project/` | `~/.gemini/config/skills/astro-project/` (IDE) |
| OpenCode | `.opencode/skills/astro-project/`, `.agents/skills/astro-project/`, or `.claude/skills/astro-project/` | `~/.config/opencode/skills/astro-project/`, `~/.agents/skills/astro-project/`, or `~/.claude/skills/astro-project/` |
| Qoder | `.qoder/skills/astro-project/` | `~/.qoder/skills/astro-project/` |

## Example prompts

- "Create a new Astro project with a Markdown blog in `./my-site` using pnpm, React, Tailwind CSS, and shadcn/ui."
- "Set up a fresh Astro website with Content Collections for `/blog` posts and add shadcn `button` and `card` components."
- "Bootstrap an Astro + React + shadcn/ui starter in `./portfolio` using npm, including a draft-aware blog and an interactive Dialog island."
- "Initialize a new Astro blog project in `./docs-blog` and verify that `astro sync` and the production build pass."

## Validation

Run the portable skill validator across all supported clients:

```bash
/Users/svenkalbhenn/.gemini/config/skills/new-skill/scripts/validate-skill.sh \
  skills/astro-project \
  --clients claude,codex,cursor,antigravity,opencode,qoder \
  --strict-portable
```

After generating a project with the skill, verify the generated Astro workspace:

```bash
skills/astro-project/scripts/verify-astro-project.sh /path/to/new-astro-project
```

For client discovery, confirm `astro-project` appears in `/skills` (Codex, Qoder) or ask your assistant which skills are available in the workspace.

## Related skills

- [design-system-extract](../design-system-extract/SKILL.md) — Use before building components to extract global design tokens from a mockup, URL, Stitch design, export, or screenshots into a sealed `DESIGN.md`.
- [astro-architecture-extract](../astro-architecture-extract/SKILL.md) — Use before scaffolding to extract pages, layouts, Astro vs. React islands, Content Collections, and multilanguage support into a sealed `ARCHITECTURE.md` handoff.
- [impeccable-skill](../impeccable-skill/SKILL.md) — Use after scaffolding an Astro site with `astro-project` to install Impeccable, initialize `PRODUCT.md`/`DESIGN.md`, and refine or audit the UI.

## License

Licensed under the Creative Commons Attribution 4.0 International Public License; see [LICENSE](../../LICENSE).
