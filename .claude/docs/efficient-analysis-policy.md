# Efficient Analysis & Planning Policy

This document describes the system-wide policy for keeping exploration and planning **proportional to the request**.

The goal is not to analyze less when the risk demands it, but to **obtain the minimum sufficient evidence to make the right decision quickly**, and to stop when that evidence is in hand.

## Request classification

Before exploring, classify the request:

| Class | Examples | Behavior |
|-------|----------|----------|
| Trivial | Add an endpoint, rename a method, fix a typo, change a small UI element. | Read the relevant file, implement, run available checks. No plans, no audits. |
| Moderate | A feature spanning a few modules, a shared state change, an extraction. | Focused reading of involved files plus immediate callers. Short plan if it adds clarity. |
| Complex | Architectural decision, broad impact, future requirements, integration. | Decide on scope, alternatives, trade-offs, risks. Skip banned assumptions. |
| Audit | Explicit quality review of a module. | Collect evidence, then confirm only what carries weight. |
| Refactor | A confirmed change is wanted by the user. | Capture before state, apply the smallest change, verify equivalence. |
| Greenfield | New project from scratch. | See `project-bootstrap-policy.md`. Two advisors, brief output. |

The classification depends on **technical context**, not on file counts or line counts.

## Exploration rules

1. Turn the request into a concrete technical question.
2. Reuse information already gathered: mapped dependencies, observed conventions, recent decisions, prior `findings`.
3. Start from the most direct signals: the cited file, an entry point, a diff, a config, the relevant symbol.
4. Read only the indispensable dependencies and consumers needed to understand contracts and impact.
5. Widen scope **only** when a concrete risk, contradiction, or material uncertainty demands it.
6. Do not re-run searches or scripts over the same scope without meaningful changes.
7. When an exploration ends incomplete due to limits, **record the limitation** and decide whether it actually affects the recommendation.

The analysis scripts (see `script-contracts.md`) honor these rules by supporting `--scope`, by capping output, and by reporting truncation.

## Stop conditions

Stop the analysis when you can explain:

- What the user actually needs and what the expected outcome is.
- Where the change or decision fits in the codebase.
- Which contracts, dependencies and conventions matter.
- Which material risks exist and how to verify them.
- Why the recommended approach is appropriate compared to a simpler alternative.

Continue only if there is missing information that could change the decision, break functionality, or create risks in:

- Authentication, authorization or session management.
- Persistence, transactions or data migration.
- Concurrency, race conditions, distributed state.
- Security boundaries, secret handling, audit logs.
- Critical business rules where the cost of getting it wrong is high.

Do not continue to chase a "perfect" answer. Do continue when the missing fact could realistically invert the recommendation.

## Planning with context economy

| Class | Plan output |
|-------|-------------|
| Trivial | None. |
| Moderate | 2–5 steps with files, change and verification. Only if it adds clarity. |
| Complex | Actionable plan: scope, decisions, sequence, risks, checks. Avoid restating the inventory. Do not reopen alternatives already discarded. |
| Audit | Coverage + findings + prioritization. Findings are summarized; details in references. |
| Refactor | Problem, technique, affected components, sequence, risks, verification. |
| Greenfield | Structure proposal + decisions + patterns used/avoided + one or two verification steps. |

Plans are **living documents**. Update only when materially new evidence appears. Do not generate multiple parallel plans for the same work.

If the request is trivial and a plan would block the user, do not plan — act.

## Reuse of results

- Reuse findings, maps and decisions **while they remain valid**. If the affected files change, invalidate only the relevant portion.
- Track scope: a map captured yesterday may no longer match today's tree.
- Do not re-issue the same report with new wording.

## Evidence vs verdict

The system distinguishes:

| Type | Source | When used |
|------|--------|-----------|
| Observed evidence | Direct code reading. | Cited at the location (path:line). |
| Script signal | `collect-evidence.sh` or peers. | Treated as a hint until inspected in context. |
| Technical inference | Combination of observation + reasoning. | Labeled as inference, not fact. |
| Hypothesis | Plausible but unverified. | States what would confirm or invalidate it. |
| Verified result | After manual inspection confirms the signal. | Becomes a finding. |

The agent **never** conflates signal and finding.

## Anti-patterns of analysis

The system actively avoids:

- Re-running scripts or searches that already produced the needed result.
- Generating long audit reports for trivial work.
- Producing multiple plans for the same change and choosing the longest.
- Reading entire repositories when a single file answers the question.
- Collecting every smell just because the audit skill is active.
- Treating `console.log`, `any`, file size or `HACK` comments as automatic findings.
- Inventing metrics, percentages or risk categories unsupported by evidence.

## See also

- `script-contracts.md` — interface and policy for the analysis scripts.
- `project-bootstrap-policy.md` — greenfield behavior.
- Each skill's `SKILL.md` — short summary of how this policy applies in context.
