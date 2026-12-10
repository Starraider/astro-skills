---
title: "Hello Astro Content Collections"
description: "First Markdown blog post verifying Astro Content Collections, React, Tailwind CSS v4, and shadcn/ui."
pubDate: 2026-01-15
draft: false
tags:
  - astro
  - blog
  - shadcn
---

Welcome to your new Astro site configured with **React**, **Tailwind CSS v4**, **shadcn/ui**, and **Content Collections**.

## What is included

- Type-safe Markdown blog posts defined in `src/content.config.ts`
- Static post routes generated via `getStaticPaths()` and `render()`
- React islands via `@astrojs/react` and reusable components from `shadcn/ui`

```ts
import { getCollection } from "astro:content";

const posts = await getCollection("blog");
```

Add more `.md` files under `src/content/blog/` to publish new articles automatically.
