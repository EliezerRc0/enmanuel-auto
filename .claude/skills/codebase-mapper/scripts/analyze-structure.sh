#!/usr/bin/env bash
# skills/codebase-mapper/scripts/analyze-structure.sh
#
# Build a reproducible, read-only inventory of a project.
# Does NOT install, mutate or download anything.
# Does NOT infer functional responsibilities — that reasoning belongs to the agent
# after reading code.
#
# Usage:
#   bash analyze-structure.sh [--root PATH] [--scope PATH] [--format text|json] [--max-files N]
#
# Output: a short report describing:
#   - Detected languages (by file extension).
#   - Top-level directories.
#   - Entry points (package.json "main"/scripts, src/index.*, app/main.*, cmd/*, etc.) when present.
#   - Package manager / manifest files observed (NOT installed).
#   - File counts and largest files (configurable cap).
#   - Explicit list of excluded directories (NOT hidden silently).
#
# Limitations:
#   - Heuristics by extension and known manifest names; not a real parser.
#   - Dynamic configs (workspaces, monorepos) are noted, not deeply resolved.
#   - For actual responsibility mapping, read the code with the skill itself.

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(pwd)"
SCOPE=""
FORMAT="text"
MAX_FILES=2000
INCLUDE_UNTRACKED=0
EXCLUDE_DEFAULT=(
  .git .svn .hg
  node_modules bower_components jspm_modules
  target build dist out _build
  .next .nuxt .svelte-kit .astro
  .gradle .idea .vscode .DS_Store
  vendor __pycache__ .pytest_cache .mypy_cache .tox .venv venv
  bin obj Library Logs Temp Packages ProjectSettings UserSettings
)

# parse args
while [ "$#" -gt 0 ]; do
  case "$1" in
    --root) ROOT="$2"; shift 2 ;;
    --root=*) ROOT="${1#--root=}"; shift ;;
    --scope) SCOPE="$2"; shift 2 ;;
    --scope=*) SCOPE="${1#--scope=}"; shift ;;
    --format) FORMAT="$2"; shift 2 ;;
    --format=*) FORMAT="${1#--format=}"; shift ;;
    --max-files) MAX_FILES="$2"; shift 2 ;;
    --max-files=*) MAX_FILES="${1#--max-files=}"; shift ;;
    --include-untracked) INCLUDE_UNTRACKED=1; shift ;;
    -h|--help)
      sed -n '2,30p' "$0"; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

[ -d "$ROOT" ] || { echo "Root not found: $ROOT" >&2; exit 2; }

if [ -n "$SCOPE" ]; then
  case "$SCOPE" in
    /*) ;;
    *) SCOPE="$ROOT/$SCOPE" ;;
  esac
  [ -e "$SCOPE" ] || { echo "Scope not found: $SCOPE" >&2; exit 2; }
  SCOPE_DIR="$SCOPE"
else
  SCOPE_DIR="$ROOT"
fi

# Build find command with excludes
build_find_args() {
  local args=()
  for ex in "${EXCLUDE_DEFAULT[@]}"; do
    args+=( -not -path "*/$ex" -not -path "*/$ex/*" )
  done
  printf '%s\n' "${args[@]}"
}

mapfile -t FIND_EXCLUDES < <(build_find_args)

run_find() {
  find "$SCOPE_DIR" "${FIND_EXCLUDES[@]}" "$@"
}

# --- gather data ---
top_dirs="$(run_find -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort | sed "s#^$SCOPE_DIR/##; s#^$SCOPE_DIR\$#.#")"
all_files="$(run_find -type f 2>/dev/null | wc -l | tr -d ' ')"
all_files_capped=0
if [ "$all_files" -gt "$MAX_FILES" ]; then
  all_files_capped=1
fi

# Detect languages by extension
declare -A lang_count
declare -A lang_examples
while IFS= read -r -d '' f; do
  ext="$(printf '%s' "$f" | awk -F. '{print tolower($NF)}')"
  case "$ext" in
    js|jsx|mjs|cjs) lang="JavaScript" ;;
    ts|tsx) lang="TypeScript" ;;
    py) lang="Python" ;;
    go) lang="Go" ;;
    rs) lang="Rust" ;;
    java|kt|kts) lang="Java/Kotlin" ;;
    rb) lang="Ruby" ;;
    php) lang="PHP" ;;
    cs) lang="C#" ;;
    cpp|c|cc|h|hpp) lang="C/C++" ;;
    swift) lang="Swift" ;;
    md) lang="Markdown" ;;
    json|yaml|yml|toml|ini|cfg|conf|env) lang="Config" ;;
    css|scss|sass|less) lang="Styles" ;;
    html|htm|vue|svelte) lang="Markup/Templates" ;;
    sh|bash|zsh|ps1|bat|cmd) lang="Shell/Script" ;;
    sql) lang="SQL" ;;
    *) continue ;;
  esac
  lang_count[$lang]=$(( ${lang_count[$lang]:-0} + 1 ))
  if [ -z "${lang_examples[$lang]:-}" ]; then
    lang_examples[$lang]="$f"
  fi
done < <(run_find -type f -print0 2>/dev/null | head -c 200000000)

# Manifests (read-only inspection)
manifests=()
for name in package.json requirements.txt pyproject.toml Pipfile go.mod Cargo.toml pom.xml build.gradle settings.gradle composer.json .csproj Gemfile manifest.json; do
  if [ -e "$ROOT/$name" ]; then
    manifests+=("$name")
  fi
done

# Entry points (best-effort heuristics)
entries=()
for cand in "$ROOT/src/index.js" "$ROOT/src/index.ts" "$ROOT/src/index.mjs" \
            "$ROOT/src/main.js" "$ROOT/src/main.ts" \
            "$ROOT/index.js" "$ROOT/index.ts" \
            "$ROOT/app.js" "$ROOT/app.ts" \
            "$ROOT/server.js" "$ROOT/server.ts" \
            "$ROOT/cmd/main.go" \
            "$ROOT/main.go" \
            "$ROOT/main.py" "$ROOT/app.py" \
            "$ROOT/src/main.py" "$ROOT/src/app.py" \
            "$ROOT/src/Program.cs" "$ROOT/Program.cs" \
            "$ROOT/src/main.rs"; do
  if [ -e "$cand" ]; then
    entries+=("$cand")
  fi
done
# package.json "main"
if [ -f "$ROOT/package.json" ]; then
  pm="$(grep -E '"main"\s*:' "$ROOT/package.json" 2>/dev/null | head -n 1 | sed -E 's/.*"main"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/' || true)"
  if [ -n "${pm:-}" ]; then
    entries+=("package.json main: $pm")
  fi
fi

# Largest source files (informative heuristic, signal only)
largest="$(run_find -type f \( -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.jsx' -o -name '*.py' -o -name '*.go' -o -name '*.java' -o -name '*.cs' -o -name '*.rs' \) -printf '%s %p\n' 2>/dev/null | sort -nr | head -n 10 || true)"

# --- output ---
case "$FORMAT" in
  json)
    # Use simple bash-built JSON to avoid external deps. Strings are escaped.
    emit_str() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g; s/	/\\t/g' | tr '\n' ' '; }

    printf '{\n'
    printf '  "schema_version": "1.0",\n'
    printf '  "tool": "analyze-structure",\n'
    printf '  "root": "%s",\n' "$(emit_str "$ROOT")"
    printf '  "scope": "%s",\n' "$(emit_str "$SCOPE_DIR")"
    printf '  "status": "ok",\n'
    printf '  "partial": %s,\n' "$([ "$all_files_capped" = "1" ] && echo true || echo false)"
    printf '  "method": "Read-only inventory by extension and manifest heuristics; no parser.",\n'
    printf '  "metrics": { "file_count": %s },\n' "$all_files"
    printf '  "languages": {\n'
    first=1
    for k in "${!lang_count[@]}"; do
      [ "$first" = "1" ] || printf ',\n'
      first=0
      printf '    "%s": { "count": %s, "example": "%s" }' \
        "$(emit_str "$k")" "${lang_count[$k]}" \
        "$(emit_str "$(cd "$ROOT" 2>/dev/null && realpath --relative-to "$ROOT" "${lang_examples[$k]}" 2>/dev/null || echo "${lang_examples[$k]}")")"
    done
    printf '\n  },\n'
    printf '  "manifests": [\n'
    first=1
    for m in "${manifests[@]}"; do
      [ "$first" = "1" ] || printf ',\n'
      first=0
      printf '    "%s"' "$(emit_str "$m")"
    done
    [ "$first" = "1" ] && printf ''
    printf '\n  ],\n'
    printf '  "entry_points": [\n'
    first=1
    for e in "${entries[@]}"; do
      [ "$first" = "1" ] || printf ',\n'
      first=0
      printf '    "%s"' "$(emit_str "$e")"
    done
    [ "$first" = "1" ] && printf ''
    printf '\n  ],\n'
    printf '  "excluded_default_dirs": [\n'
    first=1
    for ex in "${EXCLUDE_DEFAULT[@]}"; do
      [ "$first" = "1" ] || printf ',\n'
      first=0
      printf '    "%s"' "$(emit_str "$ex")"
    done
    printf '\n  ],\n'
    printf '  "warnings": [%s],\n' "$( [ "$all_files_capped" = "1" ] && printf '"Truncated at MAX_FILES=%s; rerun with a higher cap or use --scope."' "$MAX_FILES" || printf '' )"
    printf '  "largest_files": [\n'
    first=1
    if [ -n "$largest" ]; then
      while IFS= read -r line; do
        size="${line%% *}"
        path="${line#* }"
        rel="$(cd "$ROOT" 2>/dev/null && realpath --relative-to="$ROOT" "$path" 2>/dev/null || echo "$path")"
        [ "$first" = "1" ] || printf ',\n'
        first=0
        printf '    { "path": "%s", "size": %s }' "$(emit_str "$rel")" "$size"
      done <<< "$largest"
    fi
    printf '\n  ]\n'
    printf '}\n'
    ;;

  text|*)
    echo "Analyze-structure report"
    echo "  root:    $ROOT"
    echo "  scope:   ${SCOPE:-$ROOT}"
    echo "  status:  ok"
    echo "  partial: $([ "$all_files_capped" = "1" ] && echo true || echo false)"
    [ "$all_files_capped" = "1" ] && echo "  warning: file count exceeded MAX_FILES=$MAX_FILES; rerun with higher cap or narrower --scope."
    echo
    echo "Languages detected (by extension heuristic):"
    for k in "${!lang_count[@]}"; do
      ex="${lang_examples[$k]}"
      rel="$(cd "$ROOT" 2>/dev/null && realpath --relative-to="$ROOT" "$ex" 2>/dev/null || echo "$ex")"
      printf '  %-18s %6d files   (e.g. %s)\n' "$k" "${lang_count[$k]}" "$rel"
    done
    echo
    echo "Manifests observed (read-only):"
    if [ "${#manifests[@]}" -eq 0 ]; then
      echo "  (none detected)"
    else
      for m in "${manifests[@]}"; do echo "  - $m"; done
    fi
    echo
    echo "Entry points detected (heuristic):"
    if [ "${#entries[@]}" -eq 0 ]; then
      echo "  (none detected)"
    else
      for e in "${entries[@]}"; do echo "  - $e"; done
    fi
    echo
    echo "Top-level directories:"
    if [ -z "$top_dirs" ]; then echo "  (none)"; else
      printf '%s\n' "$top_dirs" | sed 's/^/  /'
    fi
    echo
    echo "Largest source files (signal only, NOT a quality verdict):"
    if [ -z "$largest" ]; then echo "  (none)"; else
      while IFS= read -r line; do
        size="${line%% *}"
        path="${line#* }"
        rel="$(cd "$ROOT" 2>/dev/null && realpath --relative-to="$ROOT" "$path" 2>/dev/null || echo "$path")"
        printf '  %8d  %s\n' "$size" "$rel"
      done <<< "$largest"
    fi
    echo
    echo "Excluded by default (NOT inspected silently):"
    for ex in "${EXCLUDE_DEFAULT[@]}"; do echo "  - $ex"; done
    echo
    echo "Caveats:"
    echo "  - This is a read-only inventory; functional responsibility comes from code reading."
    echo "  - Languages and entry points are heuristic; do not trust them for architectural conclusions."
    ;;

esac
