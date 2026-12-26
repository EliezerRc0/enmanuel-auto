#!/usr/bin/env bash
# tests/scripts/smoke-readonly.sh
#
# Verifies that the four analysis scripts do NOT modify any files in the
# fixture when run in default mode (without --output to a project path).
#
# Required: --root PATH (skills repo root).

set -eo pipefail

if [ "$#" -lt 2 ] || [ "$1" != "--root" ]; then
  echo "Usage: bash smoke-readonly.sh --root PATH"
  exit 2
fi
ROOT="$2"
FIXTURE="$ROOT/tests/fixtures/mini-ts-project"

if [ ! -d "$FIXTURE" ]; then
  echo "FAIL: fixture not found at $FIXTURE" >&2
  exit 1
fi

snapshot() {
  # Hash the contents of all regular files under the fixture (skipping our
  # own marker if present). Returns count + a hash digest of all entries.
  ( cd "$FIXTURE" && find . -type f -exec sha256sum {} \; 2>/dev/null | sort | sha256sum ) | tr -d ' \n'
}

before="$(snapshot)"

bash "$ROOT/skills/codebase-mapper/scripts/analyze-structure.sh" --root "$FIXTURE" >/dev/null
bash "$ROOT/skills/architecture-advisor/scripts/inspect-dependencies.sh" --root "$FIXTURE" >/dev/null
bash "$ROOT/skills/code-quality-auditor/scripts/collect-evidence.sh" --root "$FIXTURE" --long-file-lines 30 >/dev/null
bash "$ROOT/skills/refactoring-advisor/scripts/verify-refactor.sh" --root "$FIXTURE" --baseline-json "$FIXTURE/package.json" --current-json "$FIXTURE/src/index.ts" >/dev/null

after="$(snapshot)"

if [ "$before" = "$after" ]; then
  echo "OK - fixture contents unchanged after running all 4 analysis scripts"
  exit 0
else
  echo "FAIL - fixture contents changed"
  echo "before: $before"
  echo "after:  $after"
  exit 1
fi
