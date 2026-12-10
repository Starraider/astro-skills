#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: verify-impeccable-setup.sh [options] [project-dir]

Verify an Impeccable (impeccable.style) installation, project context files,
hook configurations, and optionally run `npx impeccable detect` on a target.

Options:
  --detect-target <path-or-url>  Run `npx impeccable detect` against a local path or URL
                                 (may require network access if impeccable is not cached)
  --detect-args "<flags>"        Extra space-separated flags passed to `detect`
                                 (e.g. "--no-advisory --viewport 390x844")
  --require-installed            Fail instead of warning if no Impeccable skill path is found
  -h, --help                     Show this help message and exit

Exit codes:
  0  All required checks passed (and detect returned 0 if run)
  1  Missing prerequisite, malformed JSON, invalid usage, or detect scan failure
  2  Setup checks passed, and --detect-target reported primary findings
EOF
}

DETECT_TARGET=""
DETECT_ARGS=""
REQUIRE_INSTALLED=0
PROJECT_DIR=""

while (($# > 0)); do
  case "$1" in
    --detect-target)
      if (($# < 2)) || [[ -z "$2" ]]; then
        echo "ERROR: --detect-target requires a non-empty value" >&2
        usage >&2
        exit 1
      fi
      DETECT_TARGET="$2"
      shift 2
      ;;
    --detect-args)
      if (($# < 2)); then
        echo "ERROR: --detect-args requires a value" >&2
        usage >&2
        exit 1
      fi
      DETECT_ARGS="$2"
      shift 2
      ;;
    --require-installed)
      REQUIRE_INSTALLED=1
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
DETECT_FINDINGS=0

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

echo "Verifying Impeccable setup at: $PROJECT_DIR"

# 1. Node.js and npx prerequisites
if command -v node >/dev/null 2>&1; then
  pass "Node.js available ($(node -v))"
else
  fail "Node.js is not installed or not in PATH"
fi

if command -v npx >/dev/null 2>&1; then
  pass "npx available ($(npx --version))"
else
  fail "npx is not installed or not in PATH"
fi

# 2. Installed Impeccable skill discovery across project and user paths
FOUND_INSTALLS=()
CANDIDATE_PATHS=(
  "$PROJECT_DIR/.claude/skills/impeccable"
  "$PROJECT_DIR/.cursor/skills/impeccable"
  "$PROJECT_DIR/.agents/skills/impeccable"
  "$PROJECT_DIR/.opencode/skills/impeccable"
  "$PROJECT_DIR/.qoder/skills/impeccable"
  "$PROJECT_DIR/.gemini/skills/impeccable"
  "$PROJECT_DIR/vendor/impeccable"
  "$HOME/.claude/skills/impeccable"
  "$HOME/.cursor/skills/impeccable"
  "$HOME/.agents/skills/impeccable"
  "$HOME/.gemini/config/skills/impeccable"
  "$HOME/.config/opencode/skills/impeccable"
  "$HOME/.qoder/skills/impeccable"
)

for path in "${CANDIDATE_PATHS[@]}"; do
  if [[ -e "$path" ]]; then
    FOUND_INSTALLS+=("$path")
    pass "Found Impeccable skill path: $path"
  fi
done

if ((${#FOUND_INSTALLS[@]} == 0)); then
  if ((REQUIRE_INSTALLED == 1)); then
    fail "No Impeccable skill installation found in project or user harness paths (run: npx impeccable install)"
  else
    warn "No Impeccable skill installation found in standard project or user paths (run: npx impeccable install)"
  fi
fi

# 3. Context and design files
check_nonempty_md() {
  local file_path="$1"
  local label="$2"
  local hint="$3"
  if [[ -f "$file_path" ]]; then
    if [[ -s "$file_path" ]]; then
      pass "Found non-empty $label ($file_path)"
    else
      warn "$label exists but is empty ($hint)"
    fi
  else
    warn "Missing $label ($hint)"
  fi
}

check_nonempty_md "$PROJECT_DIR/PRODUCT.md" "PRODUCT.md" "run /impeccable init"
check_nonempty_md "$PROJECT_DIR/DESIGN.md" "DESIGN.md" "run /impeccable document"

check_json_file() {
  local json_path="$1"
  local label="$2"
  if [[ ! -f "$json_path" ]]; then
    return 0
  fi
  if ! command -v node >/dev/null 2>&1; then
    warn "Skipping JSON syntax check for $label because node is unavailable"
    return 0
  fi
  if node -e 'const fs = require("fs"); JSON.parse(fs.readFileSync(process.argv[1], "utf8"));' "$json_path" 2>/dev/null; then
    pass "$label is valid JSON"
  else
    fail "$label is malformed JSON: $json_path"
  fi
}

check_json_file "$PROJECT_DIR/.impeccable/design.json" ".impeccable/design.json"
check_json_file "$PROJECT_DIR/.impeccable/config.json" ".impeccable/config.json"
check_json_file "$PROJECT_DIR/.impeccable/config.local.json" ".impeccable/config.local.json"

# 4. Hook configuration check (informational)
HOOK_FOUND=0
for hook_file in \
  "$PROJECT_DIR/.cursor/hooks.json" \
  "$PROJECT_DIR/.claude/settings.json" \
  "$PROJECT_DIR/.claude/settings.local.json"
do
  if [[ -f "$hook_file" ]]; then
    check_json_file "$hook_file" "${hook_file#"$PROJECT_DIR/"}"
    if grep -qi "impeccable" "$hook_file" 2>/dev/null; then
      HOOK_FOUND=1
      pass "Detected Impeccable hook reference in ${hook_file#"$PROJECT_DIR/"}"
    fi
  fi
done

if ((HOOK_FOUND == 0)); then
  warn "No project-level Impeccable hook configuration detected in .cursor/hooks.json or .claude/settings*.json"
fi

# 5. Optional deterministic detector execution
if [[ -n "$DETECT_TARGET" ]]; then
  if ! command -v npx >/dev/null 2>&1; then
    fail "Cannot run --detect-target because npx is unavailable"
  else
    EXTRA_FLAGS=()
    if [[ -n "$DETECT_ARGS" ]]; then
      read -r -a EXTRA_FLAGS <<< "$DETECT_ARGS"
    fi
    echo "Running npx impeccable detect against: $DETECT_TARGET"
    DETECT_EXIT=0
    if (cd "$PROJECT_DIR" && npx impeccable detect "${EXTRA_FLAGS[@]}" "$DETECT_TARGET"); then
      DETECT_EXIT=0
    else
      DETECT_EXIT=$?
    fi
    case "$DETECT_EXIT" in
      0)
        pass "npx impeccable detect passed cleanly (exit 0)"
        ;;
      2)
        DETECT_FINDINGS=1
        warn "npx impeccable detect reported primary findings (exit 2)"
        ;;
      *)
        fail "npx impeccable detect failed to scan target (exit $DETECT_EXIT)"
        ;;
    esac
  fi
fi

echo "SUMMARY: $PASS_COUNT passed, $WARN_COUNT warning(s), $FAIL_COUNT failure(s)"
if ((FAIL_COUNT > 0)); then
  exit 1
fi
if ((DETECT_FINDINGS == 1)); then
  exit 2
fi
exit 0
