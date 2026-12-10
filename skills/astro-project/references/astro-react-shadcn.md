# Astro, React, and shadcn/ui Setup

Reference for scaffolding a new Astro project with React, Tailwind CSS v4, and shadcn/ui based on the official [Astro Getting Started guide](https://docs.astro.build/en/getting-started/) and [shadcn/ui Astro installation guide](https://ui.shadcn.com/docs/installation/astro).

## 1. Prerequisites

- **Node.js:** Astro v6 requires **Node.js `>=22.12.0` or `^24.0.0`** (Node 18, Node 20, and odd-numbered releases such as v23 are unsupported). Check with `node -v`. Consider adding `.nvmrc` (`22.12.0`) to the project root for CI/hosting parity.
- **Package manager:** `pnpm`, `npm`, `yarn`, or `bun`. Use one consistently across `create astro`, `astro add`, `shadcn`, and build scripts.

## 2. Non-Interactive Project Scaffolding

Use `create astro@latest` with explicit flags so setup stays deterministic:

```bash
# pnpm
pnpm create astro@latest my-app --template minimal --install --add react --git --yes

# npm (note the required `--` before CLI flags)
npm create astro@latest my-app -- --template minimal --install --add react --git --yes

# yarn
yarn create astro my-app --template minimal --install --add react --git --yes

# bun
bun create astro@latest my-app --template minimal --install --add react --git --yes
```

If creating inside an empty existing directory, pass `.` as the target name and confirm the directory is empty first.

## 3. Install Tailwind CSS v4 (Vite Plugin)

Modern Astro + Tailwind v4 uses `@tailwindcss/vite` instead of the deprecated `@astrojs/tailwind` integration:

```bash
# pnpm / npm / yarn / bun
pnpm add tailwindcss @tailwindcss/vite
# or: npm install tailwindcss @tailwindcss/vite
```

Register both `react()` and `tailwindcss()` in `astro.config.mjs`:

```js
// @ts-check
import { defineConfig } from "astro/config";
import react from "@astrojs/react";
import tailwindcss from "@tailwindcss/vite";

// https://astro.build/config
export default defineConfig({
  integrations: [react()],
  vite: {
    plugins: [tailwindcss()],
  },
});
```

## 4. Configure `tsconfig.json` and Base Layout

Add React JSX settings and the `@/*` path alias required by shadcn/ui to `tsconfig.json`:

```json
{
  "extends": "astro/tsconfigs/strict",
  "include": [".astro/types.d.ts", "**/*"],
  "exclude": ["dist"],
  "compilerOptions": {
    "jsx": "react-jsx",
    "jsxImportSource": "react",
    "baseUrl": ".",
    "paths": {
      "@/*": ["./src/*"]
    }
  }
}
```

Ensure `src/styles/global.css` exists with `@import "tailwindcss";` and is imported once in `src/layouts/Layout.astro`:

```astro
---
import "../styles/global.css";

interface Props {
  title: string;
  description?: string;
}

const { title, description = "Built with Astro, React, and shadcn/ui" } = Astro.props;
---

<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="description" content={description} />
    <title>{title}</title>
  </head>
  <body class="min-h-screen bg-background text-foreground antialiased">
    <slot />
  </body>
</html>
```

## 5. Initialize shadcn/ui

Run the shadcn CLI inside the project root:

```bash
# pnpm
pnpm dlx shadcn@latest init
# npm
npx shadcn@latest init
# yarn
yarn dlx shadcn@latest init
# bun
bunx --bun shadcn@latest init
```

Note: `shadcn@latest init -t astro` can also bootstrap an Astro + shadcn project directly when starting from the shadcn CLI; verify that `astro.config.*`, `tsconfig.json`, and `src/content.config.ts` still match project requirements afterward.

Verify the generated `components.json`:

```json
{
  "$schema": "https://ui.shadcn.com/schema.json",
  "style": "new-york",
  "rsc": false,
  "tsx": true,
  "tailwind": {
    "config": "",
    "css": "src/styles/global.css",
    "baseColor": "zinc",
    "cssVariables": true,
    "prefix": ""
  },
  "aliases": {
    "components": "@/components",
    "utils": "@/lib/utils",
    "ui": "@/components/ui",
    "lib": "@/lib",
    "hooks": "@/hooks"
  }
}
```

Confirm two details after `init`:
1. `tailwind.css` in `components.json` matches the exact CSS file imported by `src/layouts/Layout.astro` (some setups default to `src/styles/globals.css` with an `s` — unify to one file).
2. The global CSS file contains Tailwind v4 and shadcn theme directives (`@import "tailwindcss";`, `@import "tw-animate-css";`, `@theme inline { ... }`, and CSS variables under `:root` / `.dark`).

Add starter components:

```bash
pnpm dlx shadcn@latest add button
# or: npx shadcn@latest add button
```

## 6. Astro Islands Rules for shadcn/ui Components

- **Static UI (zero JS):** Components rendered purely for styling (such as `<Button>` wrapping a static label or `buttonVariants` on an `<a>` tag) do **not** need a `client:*` directive in `.astro` files.
- **Interactive components:** Standalone interactive React components require an explicit hydration directive (`client:load`, `client:idle`, `client:visible`, or `client:media`).
- **Compound primitives (`Dialog`, `DropdownMenu`, `Sheet`, `Popover`, `Tabs`, `Select`):** Do **not** assemble `<Dialog>`, `<DialogTrigger>`, and `<DialogContent>` directly inside `.astro` markup across separate islands. Wrap the entire compound component in a single `.tsx` React island (e.g., `src/components/ThemeDialog.tsx`) and hydrate that wrapper once (e.g., `<ThemeDialog client:load />`).

## 7. Troubleshooting

| Symptom | Likely Cause | Fix |
| --- | --- | --- |
| `create astro` hangs or ignores `--template` | Missing `--` separator with `npm` | Use `npm create astro@latest my-app -- --template minimal --yes` |
| Astro CLI fails on startup | Node `< 22.12.0` or odd version (v23) | Upgrade Node to `>=22.12.0` LTS or `24.x` |
| Unstyled shadcn components | `components.json` wrote `globals.css` while `Layout.astro` imports `global.css` | Align `tailwind.css` in `components.json` and the import in `Layout.astro` |
| Interactive shadcn menu/modal does not open | Missing `client:*` directive or compound primitives split in `.astro` | Wrap compound primitives in one `.tsx` file and render with `client:load` |
| `@/*` import resolution error | Missing `baseUrl` / `paths` in `tsconfig.json` | Add `"baseUrl": "."` and `"paths": { "@/*": ["./src/*"] }` |
