#!/usr/bin/env bash
# tests/scripts/smoke-scripts.sh
#
# Smoke tests for the analysis scripts.
# Runs each script against tests/fixtures/mini-ts-project and asserts that:
#   - exit code is 0
#   - text output contains expected markers
#   - JSON output is valid (best-effort: uses python if available)
#   - read-only mode: nothing is written into the fixture directory
#
# Required input: --root PATH (skills repo root) for fixture location.

set -eo pipefail

if [ "$#" -lt 2 ] || [ "$1" != "--root" ]; then
  echo "Usage: bash smoke-scripts.sh --root PATH-TO-SKILLS-REPO"
  exit 2
fi
ROOT="$2"
FIXTURE="$ROOT/tests/fixtures/mini-ts-project"

if [ ! -d "$FIXTURE" ]; then
  echo "FAIL: fixture not found at $FIXTURE" >&2
  exit 1
fi

PASS=0
FAIL=0
PYTHON_BIN=""
detect_python() {
  # On Windows, `where python` may resolve to a Microsoft Store alias that
  # emits a stderr message instead of running python. Resolve it ourselves.
  for candidate in python python3 py /usr/bin/python3 /usr/local/bin/python3; do
    if command -v "$candidate" >/dev/null 2>&1; then
      out="$("$candidate" -V 2>/dev/null)" || continue
      case "$out" in
        "Python "*) echo "$candidate"; return 0 ;;
      esac
    fi
  done
  return 1
}
PYTHON_BIN="$(detect_python || true)"
[ -n "$PYTHON_BIN" ] && echo "Python for JSON validation: $PYTHON_BIN"
echo

assert_run() {
  local label="$1"; shift
  local description="$1"; shift
  local expected_marker="$1"; shift
  if [ "$#" -ne 1 ]; then echo "assert_run: wrong arg count"; exit 2; fi
  local cmd="$1"

  local fixture_mtime_before
  fixture_mtime_before="$(stat -c %Y "$FIXTURE" 2>/dev/null || stat -f %m "$FIXTURE" 2>/dev/null || echo 0)"

  echo "--- $label: $description ---"
  set +e
  out="$(bash -c "$cmd" 2>&1)"
  rc=$?
  set -e

  if [ "$rc" -ne 0 ]; then
    echo "  FAIL (exit=$rc)"
    echo "  Output: $(printf '%s' "$out" | head -c 400)"
    FAIL=$((FAIL+1))
    return
  fi

  if ! printf '%s' "$out" | grep -q "$expected_marker"; then
    echo "  FAIL (missing marker '$expected_marker')"
    echo "  Output: $(printf '%s' "$out" | head -c 400)"
    FAIL=$((FAIL+1))
    return
  fi

  # Read-only check
  local fixture_mtime_after
  fixture_mtime_after="$(stat -c %Y "$FIXTURE" 2>/dev/null || stat -f %m "$FIXTURE" 2>/dev/null || echo 0)"
  if [ "$fixture_mtime_after" != "$fixture_mtime_before" ]; then
    echo "  FAIL (fixture directory mtime changed -> script wrote something)"
    FAIL=$((FAIL+1))
    return
  fi

  echo "  OK"
  PASS=$((PASS+1))
}

assert_json() {
  local label="$1"; shift
  local cmd="$1"
  if [ -z "$PYTHON_BIN" ]; then
    echo "  SKIP  $label (no python available to validate JSON)"
    return
  fi
  set +e
  out="$(bash -c "$cmd" 2>&1)"
  rc=$?
  set -e
  if [ "$rc" -ne 0 ]; then
    echo "--- $label: FAIL (exit=$rc) ---"
    FAIL=$((FAIL+1))
    return
  fi
  rc2=$("$PYTHON_BIN" -c "import sys,json; json.loads(sys.stdin.read())" <<< "$out" 2>&1)
  rc2_status=$?
  if [ "$rc2_status" -eq 0 ]; then
    echo "--- $label: JSON OK ---"
    echo "  OK"
    PASS=$((PASS+1))
  else
    echo "--- $label: JSON invalid ---"
    echo "  $rc2"
    FAIL=$((FAIL+1))
  fi
}

echo "== Smoke tests: analysis scripts =="
echo "Fixture: $FIXTURE"
echo

# analyze-structure
assert_run "analyze-structure text" \
  "Inventory over fixture" \
  "Analyze-structure report" \
  "bash '$ROOT/skills/codebase-mapper/scripts/analyze-structure.sh' --root '$FIXTURE'"
assert_json "analyze-structure json" \
  "bash '$ROOT/skills/codebase-mapper/scripts/analyze-structure.sh' --root '$FIXTURE' --format json"

# inspect-dependencies
assert_run "inspect-dependencies text" \
  "Import parser report" \
  "Inspect-dependencies report" \
  "bash '$ROOT/skills/architecture-advisor/scripts/inspect-dependencies.sh' --root '$FIXTURE'"
assert_json "inspect-dependencies json" \
  "bash '$ROOT/skills/architecture-advisor/scripts/inspect-dependencies.sh' --root '$FIXTURE' --format json"

# collect-evidence
assert_run "collect-evidence text" \
  "Evidence collector report" \
  "Collect-evidence report" \
  "bash '$ROOT/skills/code-quality-auditor/scripts/collect-evidence.sh' --root '$FIXTURE' --long-file-lines 30"
assert_json "collect-evidence json" \
  "bash '$ROOT/skills/code-quality-auditor/scripts/collect-evidence.sh' --root '$FIXTURE' --long-file-lines 30 --format json"

# verify-refactor
assert_run "verify-refactor text" \
  "Before/after metric capture" \
  "Verify-refactor report" \
  "bash '$ROOT/skills/refactoring-advisor/scripts/verify-refactor.sh' --root '$FIXTURE' --baseline-json '$FIXTURE/package.json' --current-json '$FIXTURE/src/index.ts'"
assert_json "verify-refactor json" \
  "bash '$ROOT/skills/refactoring-advisor/scripts/verify-refactor.sh' --root '$FIXTURE' --baseline-json '$FIXTURE/package.json' --current-json '$FIXTURE/src/index.ts' --format json"

# verify-refactor rejects risky commands without --allow-risky
echo
echo "--- verify-refactor safety: refuses unsafe commands without --allow-risky ---"
set +e
out="$(bash "$ROOT/skills/refactoring-advisor/scripts/verify-refactor.sh" \
   --root "$FIXTURE" \
   --command 'npm publish' 2>&1)"
rc=$?
set -e
if [ "$rc" -eq 0 ] && printf '%s' "$out" | grep -q 'skipped-risky'; then
  echo "  OK"
  PASS=$((PASS+1))
else
  echo "  FAIL (expected skipped-risky marker; got rc=$rc)"
  echo "  $(printf '%s' "$out" | head -c 400)"
  FAIL=$((FAIL+1))
fi

echo
echo "== Result: $PASS passed, $FAIL failed =="
[ "$FAIL" -eq 0 ] || exit 1
exit 0
