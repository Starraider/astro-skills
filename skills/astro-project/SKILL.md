---
name: astro-project
description: "Scaffold and configure a new Astro project using official Astro getting-started practices with React, Tailwind CSS v4, shadcn/ui, and Markdown blog Content Collections. Use when creating a new Astro website or blog with React and shadcn/ui as the default UI stack. Do not use for migrating legacy Astro sites, adding non-React frameworks (Vue/Svelte/Solid), writing blog article prose, or general feature work in an already-configured Astro project."
license: CC-BY-4.0
compatibility: "Requires Node.js >=22.12.0 (Astro v6+) or a supported LTS release, npm/pnpm/yarn/bun, and network access for package installation and shadcn registry fetches."
---

# Astro Project

## Outcome

Produce a clean, type-checked, build-verified Astro project configured with strict TypeScript, React (`@astrojs/react`), Tailwind CSS v4 (`@tailwindcss/vite`), initialized `shadcn/ui` (`@/*` aliases and a starter UI component), and a working Markdown blog powered by Astro's Content Layer API (`src/content.config.ts`). This skill covers new project installation and baseline setup; it does not cover legacy Astro migrations, non-React UI frameworks, or editorial article writing.

## Workflow

1. **Resolve inputs and verify prerequisites.**
   - Extract the target directory, package manager (`pnpm`, `npm`, `yarn`, or `bun`; default to the user's stated tool or `pnpm` if installed, otherwise `npm`), git initialization preference, and any requested shadcn style, base color, or extra UI components. Ask only when a material choice is ambiguous.
   - Check `node -v`: Astro v6 requires Node.js `>=22.12.0` or `^24.0.0` (odd-numbered versions like v23 are unsupported). If Node does not meet the minimum requirement, stop and report the version constraint before scaffolding.
   - Check whether the target directory already exists and is non-empty. Never overwrite or delete existing files without explicit user confirmation.
   - Completion: Node.js compatibility is verified, target directory and package manager are settled, and no non-empty directory will be overwritten unprompted.

2. **Scaffold Astro with React and Tailwind CSS v4.**
   - Follow [Astro, React, and shadcn/ui setup](references/astro-react-shadcn.md) using the official `create astro@latest` CLI (`https://docs.astro.build/en/getting-started/`).
   - Configure strict TypeScript (`astro/tsconfigs/strict`), `@astrojs/react`, and Tailwind CSS v4 (`tailwindcss` and `@tailwindcss/vite`; never the deprecated `@astrojs/tailwind` integration).
   - Ensure `astro.config.mjs` registers `react()` in `integrations` and `tailwindcss()` in `vite.plugins`, and `src/layouts/Layout.astro` imports `../styles/global.css` (matching the global stylesheet path) and accepts `title` and optional `description` props.
   - Completion: dependencies install cleanly, `astro.config.mjs` enables React and `@tailwindcss/vite`, and `src/layouts/Layout.astro` imports the global Tailwind stylesheet.

3. **Configure path aliases and initialize shadcn/ui.**
   - Update `tsconfig.json` with `"jsx": "react-jsx"`, `"jsxImportSource": "react"`, `"baseUrl": "."`, and `"paths": { "@/*": ["./src/*"] }`.
   - Run `shadcn@latest init` via the project's package manager runner and verify `components.json` sets `"rsc": false`, `"tsx": true`, `"tailwind.config": ""`, and points `"tailwind.css"` to the actual global CSS file.
   - Add a starter component (`button` by default, plus any user-requested components) and render a sample link/action on `src/pages/index.astro`. Keep static elements zero-JS (no `client:*` directive), and wrap interactive or compound shadcn primitives inside a single `.tsx` React island with `client:load`, `client:visible`, or `client:idle`. See [Astro, React, and shadcn/ui setup](references/astro-react-shadcn.md).
   - Completion: `components.json`, `src/lib/utils.ts`, and `src/components/ui/button.tsx` exist, shadcn theme tokens are present in the global CSS file, and `@/*` imports resolve without errors.

4. **Configure Markdown blog Content Collections and routes.**
   - Follow [Content Collections blog setup](references/content-collections-blog.md) using Astro's Content Layer API (never legacy `src/content/config.ts`, `legacy.collections`, `post.slug`, or `post.render()`).
   - Copy and adapt [templates/content.config.ts](templates/content.config.ts) to `src/content.config.ts` (importing `defineCollection` from `astro:content`, `glob` from `astro/loaders`, and `z` from `astro/zod`), [templates/hello-world.md](templates/hello-world.md) to `src/content/blog/hello-world.md`, [templates/blog-index.astro](templates/blog-index.astro) to `src/pages/blog/index.astro`, and [templates/blog-post.astro](templates/blog-post.astro) to `src/pages/blog/[id].astro`.
   - Run `astro sync` so `.astro/types.d.ts` reflects the `blog` collection schema.
   - Completion: `src/content.config.ts`, at least one schema-valid Markdown post in `src/content/blog/`, `/blog`, and `/blog/[id]` routes exist, and `astro sync` completes cleanly.

5. **Verify the project.**
   - Run [scripts/verify-astro-project.sh](scripts/verify-astro-project.sh) against the new project directory to validate configuration, Content Collections, React/shadcn setup, `astro sync`, `astro check` (when installed), and the production build.
   - Summarize created paths, installed versions, verification output, and the command to launch the dev server (`<pm> run dev`).
   - Completion: `verify-astro-project.sh` exits `0` with a passing production build, or any environmental blocker (such as offline registry access or unsupported Node version) is reported verbatim with command output.

## Safety

- Side effects: creates project files, installs packages from npm and the shadcn/ui registry, and optionally initializes a Git repository.
- Never overwrite, clear, or modify an existing non-empty directory without explicit confirmation from the user.
- Never install deprecated `@astrojs/tailwind`, legacy `src/content/config.ts`, or write credentials or secrets into project files.

## Resources

- [Astro, React, and shadcn/ui setup](references/astro-react-shadcn.md)
- [Content Collections blog setup](references/content-collections-blog.md)
- [Blog collection config template](templates/content.config.ts)
- [Blog index page template](templates/blog-index.astro)
- [Blog post page template](templates/blog-post.astro)
- [Sample Markdown post template](templates/hello-world.md)
- [Project verification script](scripts/verify-astro-project.sh)
