---
name: impeccable-skill
description: "Install, configure, and use Impeccable (impeccable.style) to create or improve website UI design. Covers installing, linking, or updating Impeccable via npx impeccable, initializing PRODUCT.md and DESIGN.md context files, choosing and running Impeccable design commands and Live Mode, and running npx impeccable detect with hooks and ignores. Do not use for scaffolding a new Astro/React/shadcn project from scratch (use astro-project), backend/API/database work, editorial blog writing, or modifying the upstream Impeccable repository."
license: CC-BY-4.0
compatibility: "Requires Node.js and npx (with network access for npx impeccable installs or updates), a supported AI coding harness (Claude Code, Cursor, Codex, Antigravity, OpenCode, Qoder, Copilot, Gemini CLI), and local Chrome, Chromium, or Edge when scanning live URLs with detect."
---

# Impeccable Skill

## Outcome

Set up Impeccable (`impeccable.style`) for the target AI coding harness, establish project context in `PRODUCT.md` and `DESIGN.md`, guide website UI creation or improvement using Impeccable's command vocabulary and Live Mode, and verify code or live pages with the deterministic `npx impeccable detect` checker. This skill covers frontend design setup and workflows; it does not cover scaffolding new Astro projects from scratch (`astro-project`), backend/API engineering, or editorial copywriting.

## Workflow

1. **Inspect project state and resolve intent.**
   - Inspect the target workspace for existing `PRODUCT.md`, `DESIGN.md`, `.impeccable/` configuration, and provider skill/hook files.
   - Verify `node` and `npx` are available in `PATH`.
   - Identify the user's primary goal (install/link/update, context initialization, new page design, existing UI redesign, Live Mode visual iteration, or CLI/CI `detect` checks) and target AI harness(es). Ask only when a material choice—such as `project` vs. `global` install scope or overwriting existing config files—is ambiguous.
   - Completion: target workspace, Node.js/`npx` availability, user intent, and target harness(es) are confirmed without overwriting existing files unprompted.

2. **Install, link, or update Impeccable (when needed).**
   - Follow [Installation and setup](references/install-and-setup.md).
   - For standard setup, run `npx impeccable install` interactively or `npx impeccable install -y --providers=<list> --scope=<project|global>` (append `--no-hooks` if opting out of automatic edit hooks).
   - For team-pinned Git submodules, add the submodule and run `npx impeccable link --source=<path> --providers=<list>`. Use `npx impeccable update` to refresh an existing installation.
   - Instruct the user to reload or restart their coding harness so newly installed skills and hooks register.
   - Completion: Impeccable skill files are present in the selected harness discovery path (or linked source) and hooks match the requested configuration.

3. **Initialize project and design context.**
   - Run `/impeccable init` (or `$impeccable init` in Codex) to inspect the codebase, confirm audience and product goals, and generate `./PRODUCT.md`.
   - When an existing UI, stylesheet, or component library exists, run `/impeccable document` to capture active colors, typography, layout rules, and component guidelines in `./DESIGN.md` and `.impeccable/design.json`.
   - Keep product identity and user tasks in `PRODUCT.md` and visual token rules in `DESIGN.md`.
   - Completion: `./PRODUCT.md` exists (and `./DESIGN.md` exists for existing-UI projects) with accurate project-specific context.

4. **Run the right design workflow and commands.**
   - Follow [Commands and design workflows](references/commands-and-workflows.md) to select the smallest set of Impeccable commands for the task:
     - **New site or page:** plan structure with `/impeccable shape` (comp-led mockups or code-led), build with `/impeccable <goal>`, and lock rules with `/impeccable document`.
     - **Review existing UI:** run `/impeccable audit` (accessibility, responsiveness, technical quality, P0–P3) and `/impeccable critique` (UX heuristics, P0–P3).
     - **Targeted visual steering:** apply `/impeccable bolder`, `quieter`, `distill`, `colorize`, `typeset`, `layout`, `animate`, `delight`, or `overdrive`.
     - **Harden and ship:** apply `/impeccable clarify`, `adapt`, `harden`, `optimize`, `onboard`, or `extract`, followed by `/impeccable polish`.
     - **Visual browser iteration:** start the local dev server (Astro, Vite, Next.js, SvelteKit, Nuxt, or plain HTML) and run `/impeccable live` (Pick -> Generate/Compare -> Accept/Discard, or page-wide Steer) or `/impeccable generate`.
   - Use `$impeccable <command>` syntax when running inside Codex.
   - Completion: requested UI changes or P0/P1 audit fixes are applied while preserving the project's `PRODUCT.md` and `DESIGN.md` constraints.

5. **Verify setup and run deterministic design checks.**
   - Follow [Detector CLI, hooks, and CI](references/detect-and-hooks.md) and run [Setup verification script](scripts/verify-impeccable-setup.sh) against the target project directory.
   - Run `npx impeccable detect <path-or-url>` (or pass `--detect-target <path-or-url>` to the verification script) to scan for deterministic UI anti-patterns.
   - Interpret exit codes strictly: `0` means no primary findings (advisories may still exist), `2` means primary findings require fixes or justified ignores, and `1` indicates a target or scan failure.
   - For intentional brand choices (such as a brand font), exempt only the specific value with `npx impeccable ignores add-value <rule> <value> --reason "..."` or `/impeccable hooks` rather than disabling rules globally.
   - Completion: `verify-impeccable-setup.sh` exits `0` (or exit `2` findings are triaged and resolved) and any remaining blocker is reported verbatim.

## Safety

- Side effects: writes skill and hook files into harness directories, creates/updates `PRODUCT.md`, `DESIGN.md`, `.impeccable/*`, and modifies frontend source files during design or Live Mode passes.
- Never overwrite existing `PRODUCT.md`, `DESIGN.md`, or custom hook files, and never pass `--force` to `npx impeccable link` without explicit user confirmation.
- Never silence real accessibility, contrast, overflow, or broken-state defects with blanket rule ignores; use scoped value ignores only with an explicit reason.
- Never write credentials, API keys, or secrets into project files.

## Resources

- [Installation and setup](references/install-and-setup.md)
- [Commands and design workflows](references/commands-and-workflows.md)
- [Detector CLI, hooks, and CI](references/detect-and-hooks.md)
- [Setup verification script](scripts/verify-impeccable-setup.sh)
