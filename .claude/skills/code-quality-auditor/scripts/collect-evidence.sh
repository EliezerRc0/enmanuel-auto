#!/usr/bin/env bash
# skills/code-quality-auditor/scripts/collect-evidence.sh
#
# Gather preliminary signals for code-quality auditing. READ-ONLY.
# Every signal returned here is a `signal` kind requiring manual review.
# No verdict is produced; the agent must look at the code before reporting
# a finding.
#
# Usage:
#   bash collect-evidence.sh [--root PATH] [--scope PATH] [--format text|json]
#                             [--long-file-lines N] [--max-results N]
#
# Signals collected:
#   - long-file            : files exceeding `--long-file-lines` LOC
#   - console-call         : console.log / console.error / print() calls (heuristic)
#   - todo-marker          : TODO, FIXME, HACK, XXX
#   - unsafe-cast          : C-style casts (informational)
#   - any-type-usage       : TypeScript `any` (heuristic; may include comments)
#   - duplicated-snippet   : short repeated lines (heuristic, NOT a duplication %)
#
# No percentages, no bundle sizes, no risk-of-leak claims are produced.

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(pwd)"
SCOPE=""
FORMAT="text"
LONG_FILE_LINES=400
MAX_RESULTS=200

while [ "$#" -gt 0 ]; do
  case "$1" in
    --root) ROOT="$2"; shift 2 ;;
    --root=*) ROOT="${1#--root=}"; shift ;;
    --scope) SCOPE="$2"; shift 2 ;;
    --scope=*) SCOPE="${1#--scope=}"; shift ;;
    --format) FORMAT="$2"; shift 2 ;;
    --format=*) FORMAT="${1#--format=}"; shift ;;
    --long-file-lines) LONG_FILE_LINES="$2"; shift 2 ;;
    --long-file-lines=*) LONG_FILE_LINES="${1#--long-file-lines=}"; shift ;;
    --max-results) MAX_RESULTS="$2"; shift 2 ;;
    --max-results=*) MAX_RESULTS="${1#--max-results=}"; shift ;;
    -h|--help) sed -n '2,28p' "$0"; exit 0 ;;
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

EXCLUDES=(
  -not -path "*/node_modules/*" -not -path "*/.git/*"
  -not -path "*/dist/*" -not -path "*/build/*"
  -not -path "*/vendor/*" -not -path "*/__pycache__/*"
  -not -path "*/target/*" -not -path "*/bin/*" -not -path "*/obj/*"
  -not -path "*/Library/*" -not -path "*/Logs/*" -not -path "*/Temp/*"
)

find_src() {
  find "$SCOPE_DIR" -type f \( \
      -name '*.ts' -o -name '*.tsx' -o -name '*.js' -o -name '*.jsx' \
      -o -name '*.py' -o -name '*.go' -o -name '*.java' -o -name '*.cs' \
      -o -name '*.rs' -o -name '*.rb' \) "${EXCLUDES[@]}" "$@"
}

emit_str() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr '\n' ' '
}

# Initialize collections (simple bash counters; emitted as JSON arrays of objects)
findings=()  # joined with newlines as "kind|path|line|message"
warnings=()
counts=()

add() {
  local kind="$1" path="$2" line="$3" msg="$4"
  [ "${#findings[@]}" -ge "$MAX_RESULTS" ] && warnings+=("Truncated at MAX_RESULTS=$MAX_RESULTS")
  [ "${#findings[@]}" -ge "$MAX_RESULTS" ] && return
  findings+=("$kind|$path|$line|$msg")
}

# 1. long-file signal
total_long=0
while IFS= read -r f; do
  [ -z "$f" ] && continue
  lines="$(wc -l < "$f" 2>/dev/null | tr -d ' ' || echo 0)"
  if [ "${lines:-0}" -ge "$LONG_FILE_LINES" ]; then
    add "long-file" "$f" "" "File has $lines lines (threshold: $LONG_FILE_LINES)"
    total_long=$((total_long+1))
  fi
done < <(find_src -print)

# 2. console-call
total_console=0
while IFS= read -r -d '' f; do
  while IFS=: read -r ln content; do
    [ -z "$ln" ] && continue
    if printf '%s' "$content" | grep -qE 'console\.(log|debug|info|warn|error)\(|^\s*print\('; then
      add "console-call" "$f" "$ln" "Console/print call observed"
      total_console=$((total_console+1))
    fi
  done < <(grep -nE 'console\.(log|debug|info|warn|error)\(|^\s*print\(' "$f" 2>/dev/null || true)
done < <(find_src -print0)

# 3. todo-marker
total_todo=0
while IFS= read -r -d '' f; do
  while IFS=: read -r ln content; do
    [ -z "$ln" ] && continue
    if printf '%s' "$content" | grep -qE '\b(TODO|FIXME|HACK|XXX)\b'; then
      add "todo-marker" "$f" "$ln" "Marker comment"
      total_todo=$((total_todo+1))
    fi
  done < <(grep -nE '\b(TODO|FIXME|HACK|XXX)\b' "$f" 2>/dev/null || true)
done < <(find_src -print0)

# 4. any-type usage (TS only) — heuristic, may include comments
total_any=0
while IFS= read -r -d '' f; do
  case "$f" in
    *.ts|*.tsx) ;;
    *) continue ;;
  esac
  while IFS=: read -r ln content; do
    [ -z "$ln" ] && continue
    # Avoid matching "many" / "anyway" / "company"; require ": any" or "as any"
    if printf '%s' "$content" | grep -qE ':\s*any\b|as[[:space:]]+any\b'; then
      add "any-type-usage" "$f" "$ln" "Heuristic: ': any' or 'as any' detected"
      total_any=$((total_any+1))
    fi
  done < <(grep -nE ':\s*any\b|as[[:space:]]+any\b' "$f" 2>/dev/null || true)
done < <(find_src -print0)

# 5. unsafe-cast (informational)
total_cast=0
while IFS= read -r -d '' f; do
  case "$f" in
    *.java|*.cs|*.cpp|*.c|*.cc) ;;
    *) continue ;;
  esac
  while IFS=: read -r ln content; do
    [ -z "$ln" ] && continue
    if printf '%s' "$content" | grep -qE '\([A-Z][A-Za-z0-9_]*\)[^"]'; then
      add "unsafe-cast" "$f" "$ln" "Heuristic C-style cast detected"
      total_cast=$((total_cast+1))
    fi
  done < <(grep -nE '\([A-Z][A-Za-z0-9_]*\)[^"]' "$f" 2>/dev/null || true)
done < <(find_src -print0)

# 6. duplicated-snippet (very weak heuristic): same short line in >=3 files
# To keep the script fast, we use 'sort -u' on a trimmed tail and look for repeats.
# We do NOT report a duplication percentage.

dup_found=0
declare -A snippet_hits
while IFS= read -r -d '' f; do
  while IFS= read -r ln; do
    [ -z "$ln" ] && continue
    # Only consider lines >= 20 chars (heuristic) to reduce noise
    [ "${#ln}" -lt 20 ] && continue
    # Trim whitespace for matching
    key="$(printf '%s' "$ln" | tr -d '[:space:]')"
    [ ${#key} -lt 12 ] && continue
    snippet_hits["$key"]=$(( ${snippet_hits["$key"]:-0} + 1 ))
  done < <(grep -nE '' "$f" 2>/dev/null | awk -F: '{print $3}' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' || true)
done < <(find_src -print0)

# Limit to top repeated entries
top_dups="$(for k in "${!snippet_hits[@]}"; do
  n="${snippet_hits[$k]}"
  if [ "${n:-0}" -ge 3 ]; then
    printf '%d\t%s\n' "$n" "$k"
  fi
done | sort -nr | head -n 10)"

dup_message=""
dup_total_mentions=0
if [ -n "$top_dups" ]; then
  while IFS=$'\t' read -r n snippet; do
    [ -z "$snippet" ] && continue
    dup_message="${dup_message}${n}x: ${snippet:0:80}; "
    dup_total_mentions=$((dup_total_mentions+n))
    dup_found=$((dup_found+1))
  done <<< "$top_dups"
fi

if [ "$dup_found" -gt 0 ]; then
  add "duplicated-snippet" "(project-wide)" "" "Heuristic, no duplication %: $dup_found snippet(s) repeated >=3 times. Top: ${dup_message}"
fi

counts=(
  "long-file=$total_long"
  "console-call=$total_console"
  "todo-marker=$total_todo"
  "any-type-usage=$total_any"
  "unsafe-cast=$total_cast"
  "duplicated-snippet=$dup_found (approx. $dup_total_mentions occurrences)"
)

case "$FORMAT" in
  json)
    printf '{\n'
    printf '  "schema_version": "1.0",\n'
    printf '  "tool": "collect-evidence",\n'
    printf '  "root": "%s",\n' "$(emit_str "$ROOT")"
    printf '  "scope": "%s",\n' "$(emit_str "$SCOPE_DIR")"
    printf '  "status": "ok",\n'
    printf '  "partial": %s,\n' "$([ "${#warnings[@]}" -gt 0 ] && echo true || echo false)"
    printf '  "method": "Regex + heuristic counters over source files; never produces a diagnostic verdict.",\n'
    printf '  "thresholds": { "long_file_lines": %s, "max_results": %s },\n' "$LONG_FILE_LINES" "$MAX_RESULTS"
    printf '  "counts": {\n'
    first=1
    for kv in "${counts[@]}"; do
      k="${kv%%=*}"; v="${kv#*=}"
      [ "$first" = "1" ] || printf ',\n'
      first=0
      printf '    "%s": "%s"' "$(emit_str "$k")" "$(emit_str "$v")"
    done
    printf '\n  },\n'
    printf '  "findings": [\n'
    first=1
    for entry in "${findings[@]}"; do
      kind="${entry%%|*}"
      rest="${entry#*|}"
      path="${rest%%|*}"
      rrest="${rest#*|}"
      line="${rrest%%|*}"
      msg="${rrest#*|}"
      [ "$first" = "1" ] || printf ',\n'
      first=0
      printf '    { "kind": "signal", "rule": "%s", "path": "%s", "line": %s, "message": "%s" }' \
        "$(emit_str "$kind")" \
        "$(emit_str "$(cd "$ROOT" 2>/dev/null && realpath --relative-to="$ROOT" "$path" 2>/dev/null || echo "$path")")" \
        "${line:-null}" \
        "$(emit_str "$msg")"
    done
    [ "$first" = "1" ] && printf ''
    printf '\n  ],\n'
    printf '  "warnings": [\n'
    first=1
    for w in "${warnings[@]}"; do
      [ "$first" = "1" ] || printf ',\n'
      first=0
      printf '    "%s"' "$(emit_str "$w")"
    done
    [ "$first" = "1" ] && printf ''
    printf '\n  ],\n'
    printf '  "policy": "All findings are `signal` kind and require manual inspection before becoming a confirmed verdict. No severity, no percentage, no bundle impact."\n'
    printf '}\n'
    ;;

  text|*)
    echo "Collect-evidence report"
    echo "  root:    $ROOT"
    echo "  scope:   ${SCOPE:-$ROOT}"
    echo "  status:  ok"
    echo "  partial: $([ "${#warnings[@]}" -gt 0 ] && echo true || echo false)"
    echo
    echo "Counts:"
    for kv in "${counts[@]}"; do
      printf '  %-22s %s\n' "${kv%%=*}" "${kv#*=}"
    done
    echo
    echo "Signals (kind=signal — manual inspection required):"
    if [ "${#findings[@]}" -eq 0 ]; then
      echo "  (no signals in the inspected scope)"
    else
      for entry in "${findings[@]}"; do
        kind="${entry%%|*}"
        rest="${entry#*|}"
        path="${rest%%|*}"
        rrest="${rest#*|}"
        line="${rrest%%|*}"
        msg="${rrest#*|}"
        rel="$(cd "$ROOT" 2>/dev/null && realpath --relative-to="$ROOT" "$path" 2>/dev/null || echo "$path")"
        if [ -n "$line" ] && [ "$line" != "null" ]; then
          printf '  [%s] %s:%s — %s\n' "$kind" "$rel" "$line" "$msg"
        else
          printf '  [%s] %s — %s\n' "$kind" "$rel" "$msg"
        fi
      done
    fi
    echo
    echo "Warnings:"
    if [ "${#warnings[@]}" -eq 0 ]; then
      echo "  (none)"
    else
      for w in "${warnings[@]}"; do echo "  - $w"; done
    fi
    echo
    echo "Policy:"
    echo "  Every signal must be inspected in context before becoming a confirmed finding."
    echo "  No severity, no duplication %, no bundle-size impact, no leak-risk claim here."
    ;;

esac
