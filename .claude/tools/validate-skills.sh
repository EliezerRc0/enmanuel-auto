#!/usr/bin/env bash
# tools/validate-skills.sh
#
# Validate the structure of this skills repository.
#
# Checks:
#  - Each skills/<name>/SKILL.md exists and has a YAML frontmatter.
#  - The frontmatter declares `name` matching the folder name.
#  - Skill names are unique.
#  - Each reference path referenced from a SKILL.md exists.
#  - Each script path referenced from a SKILL.md exists.
#  - Each .sh file passes `bash -n` syntax check.
#  - If shellcheck is available, run it on every .sh (best-effort, not fatal).
#  - Run smoke tests under tests/scripts/ if present.
#
# Exit code: 0 when all hard checks pass; non-zero otherwise.
# Optional tooling missing is NOT a failure.
#
# Usage:
#   bash tools/validate-skills.sh [--root PATH] [--no-shellcheck] [--no-smoke]
#
# Options:
#   --root PATH        Repository root (default: parent of this script).
#   --no-shellcheck    Skip shellcheck even if present.
#   --no-smoke         Skip running smoke tests under tests/scripts/.

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DEFAULT="$(cd "$SCRIPT_DIR/.." && pwd)"

ROOT="$ROOT_DEFAULT"
RUN_SHELLCHECK=1
RUN_SMOKE=1

for arg in "$@"; do
  case "$arg" in
    --root=*) ROOT="${arg#--root=}" ;;
    --root) shift; ROOT="${1:-}" ;;
    --no-shellcheck) RUN_SHELLCHECK=0 ;;
    --no-smoke) RUN_SMOKE=0 ;;
    -h|--help)
      sed -n '2,28p' "$0"
      exit 0
      ;;
  esac
done

if [ ! -d "$ROOT/skills" ]; then
  echo "FAIL: skills directory not found at $ROOT/skills" >&2
  exit 2
fi

errors=0
ok() { printf '  OK  %s\n' "$1"; }
fail() { printf '  FAIL  %s\n' "$1" >&2; errors=$((errors+1)); }

echo "== Validating skills at $ROOT =="

# --- 1. Find SKILL.md files and check frontmatter ---
echo
echo "[1] Frontmatter checks"
declare -A seen_names
while IFS= read -r -d '' skill_md; do
  folder="$(basename "$(dirname "$skill_md")")"
  text="$(cat "$skill_md")"
  first_line="$(printf '%s\n' "$text" | head -n 1)"
  if [ "$first_line" != "---" ]; then
    fail "$skill_md: missing opening frontmatter delimiter"
    continue
  fi

  # Pull out frontmatter block
  fm="$(printf '%s\n' "$text" | awk 'BEGIN{n=0} /^---$/{n++; if(n==2){exit} next} n==1{print}')"

  name="$(printf '%s' "$fm" | sed -n 's/^name:[[:space:]]*//p' | head -n 1)"
  desc="$(printf '%s' "$fm" | sed -n 's/^description:[[:space:]]*//p' | head -n 1)"

  if [ -z "$name" ]; then
    fail "$skill_md: missing `name:` in frontmatter"
    continue
  fi
  if [ -z "$desc" ]; then
    fail "$skill_md: missing `description:` in frontmatter"
    continue
  fi
  if [ "$name" != "$folder" ]; then
    fail "$skill_md: name '$name' does not match folder '$folder'"
    continue
  fi
  if [ -n "${seen_names[$name]:-}" ]; then
    fail "$skill_md: duplicate skill name '$name' (also in ${seen_names[$name]})"
    continue
  fi
  seen_names["$name"]="$skill_md"
  ok "$skill_md: frontmatter valid (name=$name)"
done < <(find "$ROOT/skills" -mindepth 2 -name 'SKILL.md' -print0)

# --- 2. Local Markdown links in each SKILL.md resolve ---
echo
echo "[2] Local Markdown links in SKILL.md resolve"
while IFS= read -r -d '' skill_md; do
  skill_dir="$(dirname "$skill_md")"
  while IFS= read -r link; do
    rel="${link#](}"
    rel="${rel%)}"
    rel="${rel%%#*}"
    case "$rel" in
      ''|*://*|mailto:*|/*) continue ;;
    esac
    if [ ! -f "$skill_dir/$rel" ]; then
      fail "$skill_md references missing file: $rel"
    else
      ok "$skill_md links to $rel"
    fi
  done < <(grep -oE '\]\([^)]+\)' "$skill_md" || true)
done < <(find "$ROOT/skills" -mindepth 2 -name 'SKILL.md' -print0)

# --- 3. Bash syntax for every .sh ---
echo
echo "[3] bash -n syntax checks for every .sh"
while IFS= read -r -d '' sh_file; do
  if bash -n "$sh_file" 2>/tmp/validate_skills_err; then
    ok "$sh_file: bash -n clean"
  else
    fail "$sh_file: $(cat /tmp/validate_skills_err)"
  fi
done < <(find "$ROOT" -type f -name '*.sh' -print0)

# --- 4. Optional: shellcheck ---
echo
echo "[4] Optional shellcheck"
if [ "$RUN_SHELLCHECK" = "1" ] && command -v shellcheck >/dev/null 2>&1; then
  while IFS= read -r -d '' sh_file; do
    if shellcheck "$sh_file" >/tmp/validate_skills_shellcheck 2>&1; then
      ok "$sh_file: shellcheck clean"
    else
      printf '  WARN %s\n' "$sh_file"
      cat /tmp/validate_skills_shellcheck | sed 's/^/    /'
    fi
  done < <(find "$ROOT" -type f -name '*.sh' -print0)
else
  echo "  SKIP  shellcheck not installed (optional)"
fi

# --- 5. Optional: run smoke tests under tests/scripts/ ---
echo
echo "[5] Optional smoke tests under tests/scripts/"
if [ "$RUN_SMOKE" = "1" ] && [ -d "$ROOT/tests/scripts" ]; then
  ran=0
  while IFS= read -r -d '' smoke; do
    ran=$((ran+1))
    if bash "$smoke" --root "$ROOT" >/tmp/validate_skills_smoke 2>&1; then
      ok "$smoke"
    else
      fail "$smoke: exit=$? — $(tail -n 5 /tmp/validate_skills_smoke | tr '\n' ' ')"
    fi
  done < <(find "$ROOT/tests/scripts" -type f -name 'smoke-*.sh' -print0)
  [ "$ran" -eq 0 ] && echo "  SKIP  no smoke tests found"
else
  echo "  SKIP  no tests/scripts directory or --no-smoke"
fi

echo
if [ "$errors" -gt 0 ]; then
  echo "== VALIDATION FAILED: $errors issue(s) =="
  exit 1
fi
echo "== VALIDATION OK =="
exit 0
