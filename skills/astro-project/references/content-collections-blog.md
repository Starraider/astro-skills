# Content Collections Blog Setup

Reference for configuring a type-safe Markdown blog in Astro using the modern Content Layer API ([Astro Content Collections guide](https://docs.astro.build/en/guides/content-collections/)).

## 1. Content Layer API Rules (Astro v5 / v6+)

- **Config location:** Define collections in `src/content.config.ts` (never the legacy `src/content/config.ts` path; `legacy: { collections: true }` was removed in Astro v6).
- **Zod import:** Import `z` from `astro/zod` rather than installing `zod` separately. Astro v6 uses Zod 4 internally—note that `.default()` after `.transform()` must match the transformed *output* type (or use `.prefault()` for input defaults).
- **Loader:** Use the built-in `glob` loader from `astro/loaders` to load Markdown files from `src/content/blog`.
- **Entry identity & rendering:** Use `post.id` (not `post.slug`) and `const { Content, headings } = await render(post);` imported from `astro:content` (not `post.render()`).

## 2. Collection Schema (`src/content.config.ts`)

Copy [templates/content.config.ts](../templates/content.config.ts) to `src/content.config.ts`:

- `title`: `z.string()` — required post title.
- `description`: `z.string()` — summary used for cards and `<meta name="description">`.
- `pubDate`: `z.coerce.date()` — accepts ISO strings (`2026-01-15`) or YAML dates and produces a `Date`.
- `updatedDate`: `z.coerce.date().optional()` — optional revision date.
- `draft`: `z.boolean().default(false)` — allows hiding unpublished posts in production builds.
- `tags`: `z.array(z.string()).default([])` — optional topic tags.
- `heroImage`: `z.string().optional()` — optional image path or URL.

After creating or editing `src/content.config.ts`, run `astro sync` (`pnpm exec astro sync` or `npx astro sync`) so `.astro/types.d.ts` stays updated.

## 3. Querying, Filtering Drafts, and Sorting

Filter out drafts only in production builds so authors can preview drafts during `astro dev`:

```ts
const posts = (
  await getCollection("blog", ({ data }) => {
    return import.meta.env.PROD ? !data.draft : true;
  })
).sort((a, b) => b.data.pubDate.valueOf() - a.data.pubDate.valueOf());
```

Apply the same filter inside `getStaticPaths()` in `src/pages/blog/[id].astro` so draft pages are omitted from production static output too.

## 4. Routing and Markdown Rendering

- **Blog index (`src/pages/blog/index.astro`):** Use [templates/blog-index.astro](../templates/blog-index.astro). Links to `/blog/${post.id}/`.
- **Post detail (`src/pages/blog/[id].astro`):** Use [templates/blog-post.astro](../templates/blog-post.astro). Uses `getStaticPaths()` with `params: { id: post.id }` and `await render(post)` to render `<Content />`.
- **Starter post (`src/content/blog/hello-world.md`):** Use [templates/hello-world.md](../templates/hello-world.md) to verify schema validation and Markdown rendering immediately.

## 5. Styling Rendered Markdown with Tailwind CSS v4

[templates/blog-post.astro](../templates/blog-post.astro) styles headings, paragraphs, lists, blockquotes, and code blocks cleanly using Tailwind arbitrary descendant selectors so it works out of the box without extra plugins.

If the user prefers `@tailwindcss/typography` (`prose` classes):

1. Install the plugin: `pnpm add -D @tailwindcss/typography` (or `npm install -D @tailwindcss/typography`).
2. Add `@plugin "@tailwindcss/typography";` to `src/styles/global.css`.
3. Replace the custom wrapper classes around `<Content />` with `class="prose prose-neutral dark:prose-invert max-w-none"`.

## 6. Extending to MDX Later

To support `.mdx` posts alongside `.md`:

1. Run `pnpm astro add mdx` (or `npx astro add mdx`).
2. Update the `glob` pattern in `src/content.config.ts` from `'**/*.md'` to `'**/*.{md,mdx}'`.
