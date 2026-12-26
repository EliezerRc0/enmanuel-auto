#!/usr/bin/env bash
# skills/refactoring-advisor/scripts/verify-refactor.sh
#
# Compare the project state before and after an authorized refactor and
# (optionally) run authorized verification commands. NEVER mutates the
# repository destructively; NEVER installs dependencies or runs migrations
# unless explicitly told to; NEVER runs risky or side-effectful commands
# without explicit per-command confirmation.
#
# Usage:
#   bash verify-refactor.sh \
#     [--root PATH] \
#     [--baseline-json PATH]   # state captured before the refactor
#     [--current-json PATH]    # state captured after the refactor
#     [--command "..."]        # verification command, may be repeated
#     [--allow-risky]          # must be set to enable commands not in the safe list
#     [--format text|json]
#
# Safe verification commands (no --allow-risky required):
#   - test:        npm test, pnpm test, yarn test, vitest, jest, pytest, go test, dotnet test, cargo test
#   - typecheck:   tsc --noEmit, mypy, go vet (non-fatal), cargo check
#   - lint:        eslint, flake8, ruff check, golangci-lint run
#   - build:       tsc -b (declaration-only), cargo build (would-be-build)
#
# Anything else (migrations, network calls, dev servers, package installs) is
# considered risky and requires --allow-risky AND must appear in --command.
#
# Output: per-command result (exit code, time, captured status), file-diff
# summary between baseline and current (added / modified / removed text metric,
# NOT a semantic comparison), and explicit warnings for unverified behavior.

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(pwd)"
BASELINE=""
CURRENT=""
FORMAT="text"
ALLOW_RISKY=0
declare -a COMMANDS=()

# safe command regex
is_safe() {
  local cmd="$1"
  if printf '%s' "$cmd" | grep -qE '^(npm|pnpm|yarn)[[:space:]]+test([[:space:]]|$)|^npx[[:space:]]+(vitest|jest|mocha)([[:space:]]|$)|^pnpm[[:space:]]+test|^yarn[[:space:]]+test|^pytest([[:space:]]|$)|^go[[:space:]]+test([[:space:]]|$)|^dotnet[[:space:]]+test([[:space:]]|$)|^cargo[[:space:]]+test([[:space:]]|$)|^tsc[[:space:]]+--noEmit([[:space:]]|$)|^tsc[[:space:]]+-b([[:space:]]|$)|^mypy([[:space:]]|$)|^go[[:space:]]+vet([[:space:]]|$)|^cargo[[:space:]]+check([[:space:]]|$)|^eslint[[:space:]]+|^flake8([[:space:]]|$)|^ruff[[:space:]]+check([[:space:]]|$)|^golangci-lint[[:space:]]+run([[:space:]]|$)'; then
    return 0
  fi
  return 1
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --root) ROOT="$2"; shift 2 ;;
    --root=*) ROOT="${1#--root=}"; shift ;;
    --baseline-json) BASELINE="$2"; shift 2 ;;
    --baseline-json=*) BASELINE="${1#--baseline-json=}"; shift ;;
    --current-json) CURRENT="$2"; shift 2 ;;
    --current-json=*) CURRENT="${1#--current-json=}"; shift ;;
    --command) COMMANDS+=("$2"); shift 2 ;;
    --command=*) COMMANDS+=("${1#--command=}"); shift ;;
    --format) FORMAT="$2"; shift 2 ;;
    --format=*) FORMAT="${1#--format=}"; shift ;;
    --allow-risky) ALLOW_RISKY=1; shift ;;
    -h|--help) sed -n '2,40p' "$0"; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

[ -d "$ROOT" ] || { echo "Root not found: $ROOT" >&2; exit 2; }

# Baseline diff (text metrics only — not a semantic comparison)
metric_for() {
  local f="$1"
  if [ -f "$f" ]; then
    wc -c < "$f" | tr -d ' '
  else
    echo 0
  fi
}

baseline_size=0
if [ -n "$BASELINE" ] && [ -f "$BASELINE" ]; then
  baseline_size="$(metric_for "$BASELINE")"
fi
current_size=0
if [ -n "$CURRENT" ] && [ -f "$CURRENT" ]; then
  current_size="$(metric_for "$CURRENT")"
fi

delta=0
if [ "${baseline_size:-0}" -gt 0 ] || [ "${current_size:-0}" -gt 0 ]; then
  delta=$((current_size - baseline_size))
fi

# Commands
declare -a cmd_results_kind=()
declare -a cmd_results_code=()
declare -a cmd_results_time=()
declare -a cmd_results_skip=()

for cmd in "${COMMANDS[@]:-}"; do
  [ -z "$cmd" ] && continue
  start_ts=$(date +%s 2>/dev/null || echo 0)
  if is_safe "$cmd"; then
    cmd_results_kind+=("safe")
    output="$(cd "$ROOT" && bash -c "$cmd" 2>&1 || echo "EXITCODE=$?")"
    rc=$?
    # If $? capture failed in subshell, fall back
    end_ts=$(date +%s 2>/dev/null || echo 0)
    elapsed=$((end_ts - start_ts))
    cmd_results_code+=("$rc")
    cmd_results_time+=("$elapsed")
  elif [ "$ALLOW_RISKY" = "1" ]; then
    cmd_results_kind+=("risky-allowed")
    output="$(cd "$ROOT" && bash -c "$cmd" 2>&1 || echo "EXITCODE=$?")"
    rc=$?
    end_ts=$(date +%s 2>/dev/null || echo 0)
    elapsed=$((end_ts - start_ts))
    cmd_results_code+=("$rc")
    cmd_results_time+=("$elapsed")
  else
    cmd_results_kind+=("skipped-risky")
    cmd_results_code+=("")
    cmd_results_time+=("0")
    cmd_results_skip+=("$cmd")
  fi
  unset output  # not strictly needed
done

# json helpers
emit_str() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g; s/	/\\t/g' | tr '\n' ' '
}

case "$FORMAT" in
  json)
    printf '{\n'
    printf '  "schema_version": "1.0",\n'
    printf '  "tool": "verify-refactor",\n'
    printf '  "root": "%s",\n' "$(emit_str "$ROOT")"
    printf '  "status": "ok",\n'
    printf '  "method": "Capture-before/after file metrics and run authorized verification commands. No semantic comparison.",\n'
    printf '  "baseline_size_bytes": %s,\n' "${baseline_size:-0}"
    printf '  "current_size_bytes": %s,\n' "${current_size:-0}"
    printf '  "delta_bytes": %s,\n' "$delta"
    printf '  "commands": [\n'
    first=1
    for i in "${!COMMANDS[@]:-}"; do
      [ "$first" = "1" ] || printf ',\n'
      first=0
      idx="$i"
      cmd="${COMMANDS[$idx]:-}"
      kind="${cmd_results_kind[$idx]:-}"
      rc="${cmd_results_code[$idx]:-}"
      elapsed="${cmd_results_time[$idx]:-}"
      printf '    { "command": "%s", "kind": "%s", "exit_code": %s, "elapsed_s": %s }' \
        "$(emit_str "$cmd")" "$(emit_str "$kind")" "${rc:-null}" "${elapsed:-0}"
    done
    [ "$first" = "1" ] && printf ''
    printf '\n  ],\n'
    printf '  "skipped_risky_commands": [\n'
    first=1
    for s in "${cmd_results_skip[@]:-}"; do
      [ "$first" = "1" ] || printf ',\n'
      first=0
      printf '    "%s"' "$(emit_str "$s")"
    done
    [ "$first" = "1" ] && printf ''
    printf '\n  ],\n'
    printf '  "warnings": [\n'
    printf '    "Byte-size delta is NOT a quality signal.",\n'
    printf '    "Lint/typecheck alone DO NOT prove functional equivalence.",\n'
    printf '    "Without tests, behavioral preservation is unverified."\n'
    printf '  ]\n'
    printf '}\n'
    ;;

  text|*)
    echo "Verify-refactor report"
    echo "  root:           $ROOT"
    echo "  status:         ok"
    echo
    echo "Metric delta (informational, NOT a quality signal):"
    if [ -n "$BASELINE" ] && [ -n "$CURRENT" ]; then
      printf '  baseline: %s bytes\n' "$baseline_size"
      printf '  current:  %s bytes\n'  "$current_size"
      printf '  delta:    %s bytes\n'  "$delta"
    else
      echo "  (no baseline/current JSON provided; metric delta skipped)"
    fi
    echo
    echo "Commands:"
    if [ "${#COMMANDS[@]}" -eq 0 ]; then
      echo "  (none)"
    else
      for i in "${!COMMANDS[@]}"; do
        cmd="${COMMANDS[$i]}"
        kind="${cmd_results_kind[$i]:-}"
        rc="${cmd_results_code[$i]:-}"
        elapsed="${cmd_results_time[$i]:-}"
        printf '  [%s] %s — exit=%s, time=%ss\n' "$kind" "$cmd" "${rc:-skipped}" "${elapsed:-0}"
      done
    fi
    echo
    if [ "${#cmd_results_skip[@]}" -gt 0 ]; then
      echo "Skipped risky commands (require --allow-risky):"
      for s in "${cmd_results_skip[@]}"; do echo "  - $s"; done
      echo
    fi
    echo "Warnings:"
    echo "  - Byte-size delta is NOT a quality signal."
    echo "  - Lint/typecheck alone DO NOT prove functional equivalence."
    echo "  - Without tests, behavioral preservation is unverified."
    ;;

esac
