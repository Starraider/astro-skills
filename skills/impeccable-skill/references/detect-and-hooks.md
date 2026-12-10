# Detector CLI, Hooks, and CI

Reference for Impeccable's deterministic design checker (`npx impeccable detect`), automatic edit hooks, ignores, and CI integration (`https://impeccable.style/docs/`).

## Running `npx impeccable detect`

`detect` checks HTML, CSS, JSX, TSX, Astro, Vue, and Svelte code—or live URLs—against 62+ deterministic anti-pattern, layout, typography, and accessibility rules without calling an LLM or requiring an API key.

### Scan targets

```bash
# Scan a local directory or file
npx impeccable detect src/

# Scan a live URL (requires local Chrome, Chromium, or Edge)
npx impeccable detect https://example.com

# Scan piped stdin
cat src/styles/global.css | npx impeccable detect
```

### CLI flags

| Flag | Effect |
| --- | --- |
| `--json` | Emit machine-readable JSON results |
| `--github` | Emit GitHub Actions workflow annotations |
| `--sarif` | Emit SARIF 2.1.0 output (for GitHub code scanning, GitLab, or Azure DevOps) |
| `--quiet` | Print only the final summary count |
| `--no-advisory` | Hide informational advisories and show only primary findings |
| `--fast` | Run fast regex-only checks |
| `--viewport <WxH>` | Override URL scan viewport (default `1280x800`; example mobile check: `390x844`) |
| `--scope <domains>` | Limit checks to specific domains (for example `--scope type` or `--scope type,layout`) |
| `--no-design-system` | Skip checking against local `DESIGN.md` rules for this run |
| `--no-inline-ignores` | Ignore inline file comments while keeping config-level ignores |
| `--no-config` | Bypass `.impeccable/config.json`, local overrides, and design-system context |

## Exit codes

| Exit code | Meaning | CI / script handling |
| --- | --- | --- |
| `0` | Clean scan | No primary findings (advisories may still be printed) |
| `2` | Primary findings found | Blocking/non-advisory design issues need fixes or justified exemptions |
| `1` | Scan failure | Target could not be scanned (treat as pipeline error even if other targets reported findings) |

## GitHub Actions example

Run static checks in CI using `--github` annotations or upload SARIF findings:

```yaml
- name: Run Impeccable design detector
  run: npx impeccable detect --github src/
```

For code scanning integration:

```bash
npx impeccable detect --sarif src/ > impeccable.sarif
```

Pair local and live checks when a preview server is running:

```bash
npx impeccable detect --viewport 390x844 http://localhost:4321
```

## Hooks and scoped ignores

### Managing automatic edit hooks

When hooks are enabled during `npx impeccable install`, your coding harness runs deterministic checks automatically as UI files are edited. Control hook state inside your agent chat:

- `/impeccable hooks status` — inspect current hook state and active ignores
- `/impeccable hooks on` / `/impeccable hooks off` — toggle automatic edit hooks
- `/impeccable hooks ignore-rule`, `ignore-file`, `ignore-value`, `reset` — manage rule exemptions interactively

### Exempting intentional brand choices

When a real brand choice triggers a rule (for example, an intentional brand typeface), exempt only that value with a documented reason so the rule remains active for unintended usages:

```bash
npx impeccable ignores add-value overused-font Inter --reason "Brand font"
```

Ignores stored in `.impeccable/config.json` (shared) and `.impeccable/config.local.json` (local overrides), along with inline comments, apply consistently to both manual `npx impeccable detect` runs and automatic agent edit hooks.
