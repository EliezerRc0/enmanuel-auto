#!/usr/bin/env bash
# skills/architecture-advisor/scripts/inspect-dependencies.sh
#
# Read-only inspection of declared imports, requires and package manifests.
# Produces signals about internal vs external dependencies and possible dynamics.
#
# This is NOT a full module graph resolver. It is a heuristic signal provider.
#
# Usage:
#   bash inspect-dependencies.sh [--root PATH] [--scope PATH] [--format text|json]
#
# Output JSON includes:
#   - imports_internal  : paths that look like project-internal relative modules
#   - imports_external  : named packages (require / import / using / go import)
#   - unresolved_or_dyn : imports with template literals, aliases, dynamic specifiers
#   - warnings          : known limitations of the parser
#
# Limitations (explicit):
#   - Path alias resolution (e.g. TS paths, webpack aliases) is NOT performed.
#   - Dynamic imports (require(variable), import(expr)) are flagged, not resolved.
#   - Re-exports and barrel files affect the graph when traversed, but this script
#     does not follow them; it only reports direct imports.
#   - True graph cycles would require a real resolver and are NOT computed here.

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(pwd)"
SCOPE=""
FORMAT="text"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --root) ROOT="$2"; shift 2 ;;
    --root=*) ROOT="${1#--root=}"; shift ;;
    --scope) SCOPE="$2"; shift 2 ;;
    --scope=*) SCOPE="${1#--scope=}"; shift ;;
    --format) FORMAT="$2"; shift 2 ;;
    --format=*) FORMAT="${1#--format=}"; shift ;;
    -h|--help)
      sed -n '2,30p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

[ -d "$ROOT" ] || { echo "Root not found: $ROOT" >&2; exit 2; }

if [ -n "$SCOPE" ]; then
  case "$SCOPE" in
    /*) ;;
    *) SCOPE="$ROOT/$SCOPE" ;;
  esac
  [ -e "$SCOPE" ] || { echo "Scope not found: $SCOPE" >&2; exit 2; }
else
  SCOPE="$ROOT"
fi

collect() {
  # $1=filename-pattern  $2=grep-regex
  local pattern="$1"
  local regex="$2"
  find "$SCOPE" -type f -name "$pattern" -print0 2>/dev/null \
    | while IFS= read -r -d '' f; do
        grep -nE "$regex" "$f" 2>/dev/null | while IFS=: read -r line content; do
          printf '%s\t%s\t%s\n' "$f" "$line" "$content"
        done
      done
  # Always return success so set -e does not abort command-substitution assignments
  # when no files match the pattern (a normal, expected outcome).
  return 0
}

# Each pattern targets lines that look like imports. Quote characters are
# intentionally excluded to keep shell quoting simple.
js_raw="$(collect '*.js'   'require\(|[^a-zA-Z]from[[:space:]]+')"
ts_raw="$(collect '*.ts'   'require\(|[^a-zA-Z]from[[:space:]]+')"
jsx_raw="$(collect '*.jsx' 'require\(|[^a-zA-Z]from[[:space:]]+')"
tsx_raw="$(collect '*.tsx' 'require\(|[^a-zA-Z]from[[:space:]]+')"
py_raw="$(collect '*.py'   '^(import[[:space:]]+[A-Za-z_]|from[[:space:]]+[A-Za-z_])')"
go_raw="$(collect '*.go'   '^import[[:space:]]+')"
cs_raw="$(collect '*.cs'   '^[[:space:]]*using[[:space:]]+[A-Za-z_]')"
rb_raw="$(collect '*.rb'   '^[[:space:]]*require(_relative)?[[:space:]]+')"
java_raw="$(collect '*.java' '^import[[:space:]]+')"

# Pull the first double-quoted string from a line.
extract_spec() {
  local line="$1"
  printf '%s' "$line" | grep -oE '"[^"]+"' 2>/dev/null | head -n 1 | tr -d '"'
}

# Track holders (associative arrays).
declare -A internal
declare -A external
declare -A dynamic

add_internal() { internal["$1"]=1; }
add_external() { external["$1"]=1; }
add_dynamic()  { dynamic["$1"]=1; }

# Classify without case patterns containing quote characters.
classify() {
  local spec="$1"
  [ -z "$spec" ] && return
  # Anything containing a dollar-sign dollar-brace or a backtick is treated as dynamic.
  case "$spec" in
    *\$*) add_dynamic "$spec"; return ;;
  esac
  # Relative paths and absolute paths are internal references.
  case "$spec" in
    ./*|../*|./*/*) add_internal "$spec"; return ;;
    /*) add_internal "$spec"; return ;;
  esac
  # Anything starting with a non-letter (e.g. digits) is flagged as suspicious.
  case "$spec" in
    [a-zA-Z_@]*) ;; # ok
    *) add_dynamic "$spec"; return ;;
  esac
  add_external "$spec"
}

process_raw() {
  local raw="$1"
  [ -z "$raw" ] && return 0
  while IFS=$'\t' read -r path line content; do
    [ -z "$path" ] && continue
    spec="$(extract_spec "$content")"
    classify "$spec"
  done <<EOF
$raw
EOF
  return 0
}

process_raw "$js_raw"
process_raw "$ts_raw"
process_raw "$jsx_raw"
process_raw "$tsx_raw"
process_raw "$py_raw"
process_raw "$go_raw"
process_raw "$cs_raw"
process_raw "$rb_raw"
process_raw "$java_raw"

manifest_packages=()
for f in "$ROOT/package.json" "$ROOT/requirements.txt" "$ROOT/pyproject.toml" "$ROOT/Cargo.toml" "$ROOT/go.mod"; do
  if [ -f "$f" ]; then
    manifest_packages+=("$f")
  fi
done

emit_str() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr '\n' ' '
}

# Helper: emit JSON array of strings, gracefully handling empty arrays.
emit_json_string_array() {
  local -n _arr="$1"
  local first=1
  if [ "${#_arr[@]}" -gt 0 ]; then
    for k in "${!_arr[@]}"; do
      [ "$first" = "1" ] || printf ',\n'
      first=0
      printf '    "%s"' "$(emit_str "$k")"
    done
  fi
  printf '\n  '
}

emit_json_string_array_plain() {
  # Same as above but without trailing newline/indent.
  local -n _arr="$1"
  local first=1
  if [ "${#_arr[@]}" -gt 0 ]; then
    for k in "${!_arr[@]}"; do
      [ "$first" = "1" ] || printf ',\n'
      first=0
      printf '    "%s"' "$(emit_str "$k")"
    done
  fi
}

case "$FORMAT" in
  json)
    printf '{\n'
    printf '  "schema_version": "1.0",\n'
    printf '  "tool": "inspect-dependencies",\n'
    printf '  "root": "%s",\n' "$(emit_str "$ROOT")"
    printf '  "scope": "%s",\n' "$(emit_str "$SCOPE")"
    printf '  "status": "ok",\n'
    printf '  "method": "Regex-based extraction of import/require/using statements. NOT a graph resolver.",\n'

    printf '  "imports_internal": ['
    emit_json_string_array internal
    printf '],\n'

    printf '  "imports_external": ['
    emit_json_string_array external
    printf '],\n'

    printf '  "unresolved_or_dynamic": ['
    emit_json_string_array dynamic
    printf '],\n'

    printf '  "manifests_observed": ['
    if [ "${#manifest_packages[@]}" -gt 0 ]; then
      first=1
      for m in "${manifest_packages[@]}"; do
        [ "$first" = "1" ] || printf ',\n'
        first=0
        printf '    "%s"' "$(emit_str "$m")"
      done
    fi
    printf '\n  ],\n'

    printf '  "warnings": [\n'
    printf '    "Path aliases (tsconfig paths, webpack aliases, monorepo workspaces) are NOT resolved.",\n'
    printf '    "Dynamic require()/import() are flagged, not resolved.",\n'
    printf '    "Re-exports and barrel files are not followed; only direct imports are reported.",\n'
    printf '    "Cycles are not detected here; this script reports duplicates per file only."\n'
    printf '  ]\n'
    printf '}\n'
    ;;

  text|*)
    echo "Inspect-dependencies report"
    echo "  root:    $ROOT"
    echo "  scope:   ${SCOPE:-$ROOT}"
    echo

    echo "Internal (relative) imports seen:"
    if [ "${#internal[@]}" -eq 0 ]; then echo "  (none)"
    else
      for k in "${!internal[@]}"; do echo "  - $k"; done | sort
    fi
    echo

    echo "External packages seen (named imports/requires):"
    if [ "${#external[@]}" -eq 0 ]; then echo "  (none)"
    else
      for k in "${!external[@]}"; do echo "  - $k"; done | sort
    fi
    echo

    echo "Dynamic / unresolved / aliased (require manual inspection):"
    if [ "${#dynamic[@]}" -eq 0 ]; then echo "  (none)"
    else
      for k in "${!dynamic[@]}"; do echo "  - $k"; done | sort
    fi
    echo

    echo "Manifests observed:"
    if [ "${#manifest_packages[@]}" -eq 0 ]; then echo "  (none)"
    else
      for m in "${manifest_packages[@]}"; do echo "  - $m"; done
    fi
    echo

    echo "Warnings / limitations:"
    echo "  - Regex-based extraction; NOT a graph resolver."
    echo "  - Path aliases (tsconfig paths, webpack aliases, monorepo workspaces) are NOT resolved."
    echo "  - Dynamic require()/import() are flagged, not resolved."
    echo "  - Re-exports and barrel files are not followed."
    echo "  - Cycles are not detected; this report shows duplicates-per-line only."
    ;;

esac
