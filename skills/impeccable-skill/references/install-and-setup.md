# Installation and Setup

Reference for installing, linking, updating, and initializing Impeccable (`https://impeccable.style/docs/`) across supported AI coding harnesses.

## Prerequisites

- **Node.js and `npx`**: Required to run `npx impeccable install`, `link`, `update`, and `detect`.
- **Network access**: Required when downloading or updating Impeccable from npm or GitHub (`pbakaus/impeccable`).
- **Git**: Required only for team Git submodule workflows.
- **Chrome, Chromium, or Edge**: Required only when running `npx impeccable detect <url>` against a live HTTP(S) page; local source scanning runs without a browser or LLM API key.

## Installation methods

### 1. Interactive install (recommended for local setup)

Run from the root of your web project:

```bash
npx impeccable install
```

The installer detects installed coding harnesses, asks you to confirm target providers and scope (`project` vs. `global`), places the skill files, and offers to enable automatic design-check hooks.

### 2. Non-interactive install (scriptable or multi-provider)

Pass `-y`, `--providers`, and `--scope` to avoid prompts:

```bash
npx impeccable install -y --providers=claude,cursor --scope=project
```

Common flags:

- `-y`, `--yes`: Accept defaults/provided flags without interactive prompts.
- `--providers=<list>`: Comma-separated provider IDs (for example `claude,cursor,codex,antigravity,opencode,gemini,copilot`).
- `--scope=<project|global>`: Install into the current repository (`project`) or the user's home configuration (`global`).
- `--no-hooks`: Install the skill without generating or modifying editor hook files.

Alternative via the Skills CLI:

```bash
npx skills add pbakaus/impeccable
```

### 3. Team-pinned Git submodule (`npx impeccable link`)

Pin a shared Impeccable version inside your repository so every teammate runs the same revision:

```bash
git submodule add https://github.com/pbakaus/impeccable vendor/impeccable
npx impeccable link --source=vendor/impeccable --providers=claude,cursor
```

- Add `--force` only when the user explicitly confirms overwriting existing provider skill directories.

### 4. Updating an existing installation

Refresh skills and hooks to the latest release:

```bash
npx impeccable update
```

Use `--no-hooks` if you manage hook files separately:

```bash
npx impeccable update --no-hooks
```

## Supported providers and invocation syntax

| Harness | Provider ID | Primary invocation | Notes |
| --- | --- | --- | --- |
| Claude Code | `claude` | `/impeccable` | Writes project or global Claude skill/hook files |
| Cursor | `cursor` | `/impeccable` | Writes `.cursor/skills/` and `.cursor/hooks.json` |
| Codex / Codex CLI | `codex` | `$impeccable` | Uses `$impeccable <command>` instead of `/` |
| Antigravity | `antigravity` | `/impeccable` | Supported provider in Impeccable CLI |
| OpenCode | `opencode` | `/impeccable` | Supported provider in Impeccable CLI |
| Gemini CLI | `gemini` | `/impeccable` | Supported provider in Impeccable CLI |
| GitHub Copilot | `copilot` | `/impeccable` | Also natively available via Copilot Settings -> Experimental |

Impeccable also supports additional harnesses listed in its CLI/docs (such as Kiro, Trae, Devin, Replit Agent, Grok Build, Pi, and Hermes Agent).

> Reload or restart your coding harness after running `install`, `link`, or `update` so newly written skills and hooks are picked up.

## Initializing project context (`PRODUCT.md` and `DESIGN.md`)

Run these commands inside your AI coding chat from the project root after installation:

1. **Product context (`/impeccable init` or `$impeccable init` in Codex)**
   - Scans the codebase, asks targeted questions about users, primary tasks, and constraints, and writes `./PRODUCT.md`.
   - Keep `./PRODUCT.md` focused on *who* uses the product, *what* they need to accomplish, platform constraints, and domain terminology—not low-level CSS rules.

2. **Visual design system (`/impeccable document` or `$impeccable document` in Codex)**
   - Inspects existing stylesheets, tokens, and components to generate `./DESIGN.md` alongside structured metadata in `.impeccable/design.json`.
   - Stores raw token values in YAML frontmatter and usage rules / do's and don'ts in Markdown so subsequent edits stay on-brand.

3. **Detector and hook configuration (`.impeccable/config.json`)**
   - Stores project-level detector settings and approved value/rule ignores; `.impeccable/config.local.json` holds unshared local overrides.
