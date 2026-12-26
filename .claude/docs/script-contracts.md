# Script Contracts

This document describes the common interface for the analysis scripts shipped with this skills system.

## Goals

- Make scripts **predictable**: same flags, same output schema.
- Make scripts **safe**: read-only by default, explicit authorization for risky actions.
- Make scripts **portable**: work on Windows under Git Bash or WSL without exotic dependencies.
- Distinguish **signal** from **finding**: scripts surface evidence; verdicts belong to the agent.

## Common interface

| Flag | Purpose | Notes |
|------|---------|-------|
| `--root PATH` | Project root to analyze. | Defaults to current working directory in some scripts. |
| `--scope PATH` | Subdirectory or file within the project. | Optional; without it the script uses the root. |
| `--format text\|json` | Output format. | `json` uses a small, stable schema with `schema_version`. |
| `--output PATH` | Write report to a file. | Optional. When writing, the script does NOT write inside the analyzed project unless explicitly directed. |
| `--changed-only --base REF` | Restrict to changes vs a Git ref. | Best-effort; falls back to whole scope when Git is unavailable. |
| `--help` | Show usage. | Always supported. |
| `--version` (optional) | Print version + schema version. | Where applicable. |

Every script:

- Uses `#!/usr/bin/env bash` and `set -eo pipefail` (note: `set -u` is intentionally avoided because Bash exits when accessing unbound associative array keys, which is a normal situation in many analyses).
- Treats the analyzed repository as **read-only by default**.
- Detects optional tools (`jq`, `python`, `shellcheck`, Git) and **never installs them automatically**.
- Quits with a non-zero exit code on objective failure (missing required input, malformed arguments).
- Reports partial results with `partial: true` and a list of `warnings` when scope was truncated or parsing was incomplete.

## JSON output schema (lightweight, versioned)

```json
{
  "schema_version": "1.0",
  "tool": "<script-name>",
  "root": "<path>",
  "scope": "<path or empty>",
  "status": "ok | partial | error",
  "partial": false,
  "method": "human-readable description of what the script did, including its limitations",
  "metrics": { "...": "..." },
  "counts": { "...": "..." },
  "findings": [
    {
      "kind": "signal | finding | unknown",
      "rule": "<internal-rule-id>",
      "path": "<relative path or empty>",
      "line": <line or null>,
      "message": "<short description, never a verdict>"
    }
  ],
  "warnings": [ "<string>", ... ],
  "next_actions": [ "<string>", ... ]
}
```

The agent should:

1. Read `status`, `partial`, `warnings` first.
2. Read `method` to know the limits of the run.
3. Consume `findings` ONLY as signals — confirm with file reading before they become findings.
4. Surface `next_actions` if present.

## Script policy

- **No percentage claims.** Scripts do not compute duplication %, bundle impact, risk of data leak, or severity. Numbers come only from measurements the agent can reproduce.
- **No content leakage.** Scripts report locations, line numbers, signal kinds. They do NOT print entire file bodies. For sensitive snippets, a short redacted hint is preferred over the raw content.
- **No silent truncation.** If the script caps results, it reports the cap and the truncation message.
- **No destructive commands.** `git reset`, `git clean`, `git stash`, `git checkout --`, file deletes, package installs and migrations are explicitly forbidden in the analysis scripts. The only exception is `verify-refactor.sh`, which runs user-specified verification commands **only when each one is in the safe list** (`test`, `typecheck`, `lint`, `build`); anything else requires `--allow-risky`.
- **No hidden state.** Scripts write to standard output and explicit `--output` paths only. No temporary files in the analyzed project.

## Detected optional dependencies

The scripts do **not** require these tools but use them when present:

| Tool | Used by | Behavior if missing |
|------|---------|---------------------|
| `python` / `py` / `python3` | (optional) JSON validation in tests | Tests skip JSON validation if unavailable. |
| `jq` | none required | Not required by any script. |
| `shellcheck` | `validate-skills.sh` optional phase | Skipped with a notice. |
| `git` | `--changed-only`, future `inspect-dependencies.sh` cycles | Falls back to whole scope. |

The scripts **never**:

- Install packages.
- Modify the analyzed repository.
- Run network calls.
- Read environment variables except `PATH` and the user's own `HOME`-derived config directories.

## Invocation examples

> **From a Claude Code skill or subagent**, locate scripts using a path that does not depend on the current working directory, e.g. `${CLAUDE_PROJECT_DIR}/skills/<skill>/scripts/<script>.sh` when the variable is supported, otherwise resolve the absolute path and cache it for the session.

### Inventory

```bash
bash "${SKILL_DIR}/skills/codebase-mapper/scripts/analyze-structure.sh" \
  --root "/path/to/project" --format json
```

### Dependencies

```bash
bash "${SKILL_DIR}/skills/architecture-advisor/scripts/inspect-dependencies.sh" \
  --root "/path/to/project" --scope "src" --format json
```

### Evidence

```bash
bash "${SKILL_DIR}/skills/code-quality-auditor/scripts/collect-evidence.sh" \
  --root "/path/to/project" --long-file-lines 500 --format json
```

### Refactor verification

```bash
# Capture before
bash "${SKILL_DIR}/skills/refactoring-advisor/scripts/verify-refactor.sh" \
  --root "/path/to/project" \
  --baseline-json /tmp/before.json > /tmp/before-report.json

# Make the refactor ...

# Verify
bash "${SKILL_DIR}/skills/refactoring-advisor/scripts/verify-refactor.sh" \
  --root "/path/to/project" \
  --baseline-json /tmp/before.json \
  --current-json /tmp/after.json \
  --command "npm test" \
  --command "tsc --noEmit" \
  --format json
```

`verify-refactor.sh` will run `npm test` and `tsc --noEmit` without `--allow-risky`. Commands like `npm publish` or `rm -rf` are skipped unless `--allow-risky` is added.

## Conventions for script authors

- Use the JSON schema above.
- Treat every output line as potentially user-visible.
- Detect tools in a single helper function, not scattered across the script.
- Write helpers (`emit_str`, snapshots) at the top so they can be reused.
- Keep scripts small. If a script grows beyond ~250 lines, split it.
- Document edge cases with comments — not with verbose print output.
