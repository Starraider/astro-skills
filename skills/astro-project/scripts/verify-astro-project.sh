#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: verify-astro-project.sh [options] [project-dir]

Verify that an Astro project matches the astro-project skill baseline:
  - Node.js >= 22.12.0 (even release line)
  - Astro, React (@astrojs/react), and Tailwind CSS v4 (@tailwindcss/vite)
  - TypeScript @/* path alias and React JSX configuration
  - shadcn/ui components.json (rsc: false) and global Tailwind CSS stylesheet
  - Content Layer API blog (src/content.config.ts, Markdown posts, /blog routes)
  - Clean astro sync, astro check (when installed), and production build

Options:
  --skip-build    Run static and configuration checks without sync/check/build
  -h, --help      Show this help message and exit

Exit codes:
  0               All checks passed
  1               One or more checks failed or invalid usage
EOF
}

SKIP_BUILD=0
PROJECT_DIR=""

while (($# > 0)); do
  case "$1" in
    --skip-build)
      SKIP_BUILD=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "ERROR: Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      if [[ -n "$PROJECT_DIR" ]]; then
        echo "ERROR: Unexpected extra argument: $1" >&2
        usage >&2
        exit 1
      fi
      PROJECT_DIR="$1"
      shift
      ;;
  esac
done

PROJECT_DIR="${PROJECT_DIR:-.}"

if [[ ! -d "$PROJECT_DIR" ]]; then
  echo "FAIL: Project directory does not exist: $PROJECT_DIR" >&2
  exit 1
fi

PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"

PASS_COUNT=0
WARN_COUNT=0
FAIL_COUNT=0

pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  echo "OK: $1"
}

warn() {
  WARN_COUNT=$((WARN_COUNT + 1))
  echo "WARN: $1"
}

fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  echo "FAIL: $1"
}

echo "Verifying Astro project at: $PROJECT_DIR"

# 1. Node.js version check
if ! command -v node >/dev/null 2>&1; then
  fail "Node.js is not installed or not in PATH (requires >= 22.12.0)"
else
  NODE_RAW="$(node -v)"
  NODE_STATUS="$(node -e '
    const v = process.versions.node.split(".").map(Number);
    const [maj, min] = v;
    if (maj % 2 === 1) { console.log("odd"); process.exit(0); }
    if (maj > 22 || (maj === 22 && min >= 12)) { console.log("ok"); process.exit(0); }
    console.log("old");
  ')"
  case "$NODE_STATUS" in
    ok) pass "Node.js version $NODE_RAW meets >= 22.12.0" ;;
    odd) warn "Node.js $NODE_RAW is an odd-numbered release; Astro recommends even LTS (>= 22.12.0 or 24.x)" ;;
    old) fail "Node.js $NODE_RAW is older than required >= 22.12.0 for Astro v6+" ;;
  esac
fi

# 2. package.json and dependency checks
PKG_JSON="$PROJECT_DIR/package.json"
if [[ ! -f "$PKG_JSON" ]]; then
  fail "Missing package.json in $PROJECT_DIR"
else
  pass "Found package.json"
  if command -v node >/dev/null 2>&1; then
    DEP_REPORT="$(node -e '
      const fs = require("fs");
      const pkg = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
      const deps = { ...(pkg.dependencies || {}), ...(pkg.devDependencies || {}) };
      const required = ["astro", "@astrojs/react", "react", "react-dom", "tailwindcss", "@tailwindcss/vite"];
      const missing = required.filter((name) => !(name in deps));
      const deprecated = "@astrojs/tailwind" in deps;
      const hasCheck = "@astrojs/check" in deps;
      console.log(JSON.stringify({ missing, deprecated, hasCheck }));
    ' "$PKG_JSON" 2>/dev/null || echo '{"parseError":true}')"

    if [[ "$DEP_REPORT" == *'"parseError":true'* ]]; then
      fail "Unable to parse package.json"
    else
      MISSING_DEPS="$(node -e 'const r = JSON.parse(process.argv[1]); console.log(r.missing.join(", "));' "$DEP_REPORT")"
      DEPRECATED_TW="$(node -e 'const r = JSON.parse(process.argv[1]); console.log(r.deprecated ? "1" : "0");' "$DEP_REPORT")"
      HAS_ASTRO_CHECK="$(node -e 'const r = JSON.parse(process.argv[1]); console.log(r.hasCheck ? "1" : "0");' "$DEP_REPORT")"

      if [[ -n "$MISSING_DEPS" ]]; then
        fail "Missing required dependencies in package.json: $MISSING_DEPS"
      else
        pass "All required Astro, React, and Tailwind CSS v4 dependencies present"
      fi

      if [[ "$DEPRECATED_TW" == "1" ]]; then
        fail "Deprecated @astrojs/tailwind found in package.json; use @tailwindcss/vite instead"
      fi
    fi
  fi
fi

# 3. astro.config.* check
ASTRO_CONFIG=""
for candidate in "$PROJECT_DIR/astro.config.mjs" "$PROJECT_DIR/astro.config.ts" "$PROJECT_DIR/astro.config.mts"; do
  if [[ -f "$candidate" ]]; then
    ASTRO_CONFIG="$candidate"
    break
  fi
done

if [[ -z "$ASTRO_CONFIG" ]]; then
  fail "Missing astro.config.mjs or astro.config.ts"
else
  CONFIG_TEXT="$(cat "$ASTRO_CONFIG")"
  if [[ "$CONFIG_TEXT" == *"@astrojs/react"* && "$CONFIG_TEXT" == *"@tailwindcss/vite"* ]]; then
    pass "$(basename "$ASTRO_CONFIG") configures @astrojs/react and @tailwindcss/vite"
  else
    fail "$(basename "$ASTRO_CONFIG") must configure both @astrojs/react and @tailwindcss/vite"
  fi
fi

# 4. tsconfig.json check
TSCONFIG="$PROJECT_DIR/tsconfig.json"
if [[ ! -f "$TSCONFIG" ]]; then
  fail "Missing tsconfig.json"
else
  TS_STATUS="$(node -e '
    const fs = require("fs");
    const raw = fs.readFileSync(process.argv[1], "utf8")
      .replace(/\/\*[\s\S]*?\*\//g, "")
      .replace(/^\s*\/\/.*$/gm, "");
    try {
      const cfg = JSON.parse(raw);
      const co = cfg.compilerOptions || {};
      const hasAlias = Boolean(co.paths && Array.isArray(co.paths["@/*"]) && co.paths["@/*"].length > 0);
      const hasReactJsx = co.jsxImportSource === "react";
      console.log(JSON.stringify({ ok: true, hasAlias, hasReactJsx }));
    } catch {
      console.log(JSON.stringify({ ok: false }));
    }
  ' "$TSCONFIG")"

  if [[ "$TS_STATUS" == *'"ok":false'* ]]; then
    warn "Could not parse tsconfig.json (possibly trailing commas); check @/* alias manually"
  else
    HAS_ALIAS="$(node -e 'console.log(JSON.parse(process.argv[1]).hasAlias ? "1" : "0")' "$TS_STATUS")"
    HAS_JSX="$(node -e 'console.log(JSON.parse(process.argv[1]).hasReactJsx ? "1" : "0")' "$TS_STATUS")"
    if [[ "$HAS_ALIAS" == "1" ]]; then
      pass "tsconfig.json defines @/* path alias"
    else
      fail "tsconfig.json missing compilerOptions.paths[\"@/*\"] for shadcn/ui"
    fi
    if [[ "$HAS_JSX" == "1" ]]; then
      pass "tsconfig.json sets jsxImportSource to react"
    else
      warn "tsconfig.json does not set compilerOptions.jsxImportSource to \"react\""
    fi
  fi
fi

# 5. shadcn/ui components.json and CSS check
COMPONENTS_JSON="$PROJECT_DIR/components.json"
CSS_REL_PATH=""
if [[ ! -f "$COMPONENTS_JSON" ]]; then
  fail "Missing components.json (run shadcn@latest init)"
else
  COMP_STATUS="$(node -e '
    const fs = require("fs");
    try {
      const cfg = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
      const rscFalse = cfg.rsc === false;
      const cssPath = (cfg.tailwind && cfg.tailwind.css) || "";
      console.log(JSON.stringify({ ok: true, rscFalse, cssPath }));
    } catch {
      console.log(JSON.stringify({ ok: false }));
    }
  ' "$COMPONENTS_JSON")"

  if [[ "$COMP_STATUS" == *'"ok":false'* ]]; then
    fail "components.json is not valid JSON"
  else
    RSC_FALSE="$(node -e 'console.log(JSON.parse(process.argv[1]).rscFalse ? "1" : "0")' "$COMP_STATUS")"
    CSS_REL_PATH="$(node -e 'console.log(JSON.parse(process.argv[1]).cssPath || "")' "$COMP_STATUS")"
    if [[ "$RSC_FALSE" == "1" ]]; then
      pass "components.json is valid and sets rsc: false"
    else
      fail "components.json must set \"rsc\": false for Astro"
    fi
  fi
fi

CSS_FILE=""
if [[ -n "$CSS_REL_PATH" && -f "$PROJECT_DIR/$CSS_REL_PATH" ]]; then
  CSS_FILE="$PROJECT_DIR/$CSS_REL_PATH"
elif [[ -f "$PROJECT_DIR/src/styles/global.css" ]]; then
  CSS_FILE="$PROJECT_DIR/src/styles/global.css"
elif [[ -f "$PROJECT_DIR/src/styles/globals.css" ]]; then
  CSS_FILE="$PROJECT_DIR/src/styles/globals.css"
fi

if [[ -z "$CSS_FILE" ]]; then
  fail "Missing global Tailwind CSS stylesheet (checked components.json tailwind.css and src/styles/global[s].css)"
else
  if grep -q '@import "tailwindcss"\|@import '\''tailwindcss'\''' "$CSS_FILE"; then
    pass "Global stylesheet $(basename "$CSS_FILE") imports tailwindcss"
  else
    fail "Global stylesheet $CSS_FILE is missing @import \"tailwindcss\";"
  fi
fi

# 6. Content Collections and blog routes check
if [[ -f "$PROJECT_DIR/src/content/config.ts" ]]; then
  fail "Legacy src/content/config.ts detected; use src/content.config.ts with the Content Layer API"
fi

CONTENT_CONFIG="$PROJECT_DIR/src/content.config.ts"
if [[ ! -f "$CONTENT_CONFIG" ]]; then
  fail "Missing src/content.config.ts"
else
  CONTENT_CFG_TEXT="$(cat "$CONTENT_CONFIG")"
  if [[ "$CONTENT_CFG_TEXT" == *"astro/loaders"* && "$CONTENT_CFG_TEXT" == *"astro:content"* ]]; then
    pass "src/content.config.ts uses astro:content and astro/loaders"
  else
    fail "src/content.config.ts must import from astro:content and astro/loaders (glob)"
  fi
fi

BLOG_DIR="$PROJECT_DIR/src/content/blog"
if [[ ! -d "$BLOG_DIR" ]]; then
  fail "Missing src/content/blog directory"
else
  MD_COUNT="$(find "$BLOG_DIR" -type f -name '*.md' | wc -l | tr -d ' ')"
  if ((MD_COUNT > 0)); then
    pass "Found $MD_COUNT Markdown blog post(s) in src/content/blog"
  else
    fail "No .md blog posts found in src/content/blog"
  fi
fi

if [[ -f "$PROJECT_DIR/src/pages/blog/index.astro" ]]; then
  pass "Found src/pages/blog/index.astro"
else
  fail "Missing src/pages/blog/index.astro"
fi

if [[ -f "$PROJECT_DIR/src/pages/blog/[id].astro" ]]; then
  pass "Found src/pages/blog/[id].astro"
else
  fail "Missing src/pages/blog/[id].astro"
fi

# 7. Sync, typecheck, and build verification
if ((SKIP_BUILD == 0)) && ((FAIL_COUNT == 0)); then
  PM="npm"
  if [[ -f "$PROJECT_DIR/pnpm-lock.yaml" ]]; then
    PM="pnpm"
  elif [[ -f "$PROJECT_DIR/yarn.lock" ]]; then
    PM="yarn"
  elif [[ -f "$PROJECT_DIR/bun.lock" || -f "$PROJECT_DIR/bun.lockb" ]]; then
    PM="bun"
  fi

  run_pm_exec() {
    local subcmd="$1"
    case "$PM" in
      pnpm) (cd "$PROJECT_DIR" && pnpm exec $subcmd) ;;
      yarn) (cd "$PROJECT_DIR" && yarn $subcmd) ;;
      bun) (cd "$PROJECT_DIR" && bunx --bun $subcmd) ;;
      npm) (cd "$PROJECT_DIR" && npx $subcmd) ;;
    esac
  }

  echo "Running astro sync using $PM..."
  if run_pm_exec "astro sync"; then
    pass "astro sync succeeded"
  else
    fail "astro sync failed"
  fi

  if [[ "${HAS_ASTRO_CHECK:-0}" == "1" ]]; then
    echo "Running astro check using $PM..."
    if run_pm_exec "astro check"; then
      pass "astro check succeeded"
    else
      fail "astro check failed"
    fi
  else
    warn "@astrojs/check not installed; skipped astro check"
  fi

  echo "Running production build ($PM run build)..."
  if (cd "$PROJECT_DIR" && "$PM" run build); then
    pass "Production build succeeded"
  else
    fail "Production build failed"
  fi
elif ((SKIP_BUILD == 1)); then
  warn "Skipped astro sync, astro check, and build (--skip-build)"
fi

echo "SUMMARY: $PASS_COUNT passed, $WARN_COUNT warning(s), $FAIL_COUNT failure(s)"
if ((FAIL_COUNT > 0)); then
  exit 1
fi
exit 0
