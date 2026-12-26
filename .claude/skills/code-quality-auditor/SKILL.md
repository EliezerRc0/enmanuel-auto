---
name: code-quality-auditor
description: "Detect real code quality issues grounded in Refactoring.Guru\u0027s smell categories (Bloaters, OO Abusers, Change Preventers, Dispensables, Couplers) and other verifiable problems. Activate for explicit audit requests, complex changes with quality concerns, or suspected smells with evidence. Do not activate for trivial changes or when no evidence supports an issue."
---

# code-quality-auditor

## Purpose

Detect real code quality issues with verifiable evidence, prioritize them, and propose proportionate approaches. The auditor is **not** an automatic refactorer: detection and correction are separate activities, and the user decides whether to act.

A code smell is a **signal**, not a verdict. The auditor evaluates context, impact and consequences before reporting. A finding without verified impact is not a finding — it is a hypothesis.

---

## When to activate

Activate when **any** of the following applies:

- The user explicitly asks for a quality audit.
- The user says "review", "audit", "find problems" or similar.
- During complex changes, quality issues with verified evidence appear.
- A specific module is under repeated change pressure (rotting code, frequent regressions).

### Positive examples

- "Audit the authentication module."
- "Review the order-processing service for smells."
- "We keep adding workarounds to the billing module — what's wrong?"
- During implementation, a concrete smell with impact is observed in code being modified.

### Negative examples

- "Implement a new endpoint." — this is feature work, not audit. Quality issues spotted during the implementation may be reported, but no audit is run.
- "Refactor this method into smaller ones." — already a refactor request, no audit needed.
- "Style check on imports." — formatting, not smell detection.

The auditor does not run as a side effect of every change. It runs when there is reason to believe quality issues exist and benefit from being surfaced.

---

## Smell categories

The auditor uses the Refactoring.Guru categories:

1. **Bloaters** — code that has grown too large to be comfortable: long methods, large classes, long parameter lists, primitive obsession, data clumps.
2. **Object-Orientation Abusers** — incorrect or incomplete application of OO principles: switch statements as type code, refused bequest, alternative classes with different interfaces, temporary fields.
3. **Change Preventers** — changes that require touching many places for a single modification: divergent change, shotgun surgery, parallel inheritance hierarchies.
4. **Dispensables** — code that does not earn its place: comments that restate the code, duplicate code, lazy class, data class, dead code, speculative generality.
5. **Couplers** — coupling that hurts: feature envy, inappropriate intimacy, message chains, middle man.

Additional concerns the auditor may raise when verified:

- Circular dependencies.
- Architectural boundary violations.
- Hidden temporal coupling.
- Inconsistent error handling.
- Brittle conventions that cause friction.

The smell categories are **heuristics**, not rules. The auditor verifies each candidate before reporting it.

---

## Procedure

1. **Clarify the scope.** What module, feature or change is being audited? If the user does not specify, ask or propose a scope.

2. **Inspect real code.** Read the code in scope. Never report a finding that you cannot point to with a path and (ideally) line numbers.

3. **Distinguish three kinds of observations:**
   - **Confirmed problem** — demonstrated by direct evidence in the code.
   - **Potential risk** — technically plausible, but pending confirmation (missing test, edge case not traced, threshold unknown).
   - **Opportunity for improvement** — change is optional, may help the project, but the current code is not strictly broken.

4. **Apply the smell categories as a checklist.** For each candidate smell:
   - Is there a concrete impact? (Coupling, change cost, comprehension cost, bug history.)
   - Is the impact real, or is the code acceptable given the domain, scale and conventions?
   - Is there a simpler approach than a refactor?

5. **Skip the false positives.** A large class is not automatically bad. A single-implementation interface is not automatically dispensable. A switch is not automatically Strategy. Duplication is not automatically extractable.

6. **Score each finding.** Use the schema in [findings-template.md](references/findings-template.md).

7. **Report.** Proportional to the number and severity of confirmed findings. No findings is a valid report.

---

## Finding schema

Each finding must include:

| Field | Meaning |
|-------|---------|
| **Title** | Short, descriptive of the defect. |
| **Location** | File path (and line numbers when relevant). |
| **Evidence** | What was actually read that demonstrates the issue. |
| **Problem** | Why this is a problem in this context. |
| **Impact** | Real or potential consequences. |
| **Severity** | Critical, High, Medium, Low. |
| **Priority** | P0 (urgent), P1 (soon), P2 (planned), P3 (opportunistic). |
| **Confidence** | High, Medium, Low. |
| **Recommended approach** | Concrete next step, expressed as an approach, not a forced change. |
| **Risk and scope of fix** | What could break, how big is the change. |
| **Observation type** | Confirmed problem, potential risk, opportunity. |

Severity and priority are independent: severity is the cost of leaving the problem in place; priority is when the team has the bandwidth and context to address it.

Confidence indicates how certain the diagnosis is. A "Low" confidence finding should explain what would need to be true for the diagnosis to be confirmed.

---

## Output format

Use [findings-template.md](references/findings-template.md) for the full audit output. Summary skeleton:

```text
## Audit summary
- Scope: <what was audited>
- Method: <how it was inspected>
- Caveats: <what was not inspected>

## Findings
### 1. <Title>
- Location: <path:line>
- Evidence: ...
- Problem: ...
- Impact: ...
- Severity / Priority / Confidence: ...
- Recommended approach: ...
- Risk of fix: ...
- Observation type: ...

### 2. ...

## Observations without confirmed impact
- <items classified as potential risks or opportunities, with what would confirm or invalidate them>

## Recommended next step
- <one concrete next step>
```

When the audit produces no findings, the report can be one paragraph stating that no quality issues were found in the inspected scope, and listing what was inspected.

---

## Operating rules

- **No invented metrics.** Line counts and duplication percentages must be measurable, not guessed.
- **No false positives by heuristic.** A class with many lines is not automatically a problem; the auditor evaluates cohesion, responsibility and clarity before reporting.
- **No automatic execution.** The auditor reports; the user decides.
- **No refactor as part of the audit.** The auditor may propose an approach; the refactor itself belongs to `refactoring-advisor`.
- **Proportional response.** A small change does not produce a 20-finding audit.
- **Cite evidence or downgrade confidence.** Anything that cannot be demonstrated in code is, at best, a potential risk.

---

## Activation levels

| Level | Behavior |
|-------|----------|
| Trivial | No audit. Skip. Quality issues observed during work are mentioned in one sentence. |
| Moderate | Focused mini-audit on the touched module. Findings or a clean bill of health. |
| Complex | Formal audit with the full findings template. |

---

## References (load on demand)

- [smells-bloaters.md](references/smells-bloaters.md)
- [smells-oo-abusers.md](references/smells-oo-abusers.md)
- [smells-change-preventers.md](references/smells-change-preventers.md)
- [smells-dispensables.md](references/smells-dispensables.md)
- [smells-couplers.md](references/smells-couplers.md)
- [smells-other.md](references/smells-other.md)
- [findings-template.md](references/findings-template.md)

Open the smell reference that responds to the question, not all of them.

---

## Collaboration

- May receive a scoped request from `architecture-advisor` to verify whether a structural concern is a confirmed quality issue.
- Hands off proposed refactors to `refactoring-advisor`.
- Does not modify code.

The auditor is independent. It does not require any other skill to run.

---

## Honesty commitments

- The auditor does not invent counts, percentages, or performance impacts.
- The auditor says "I have not inspected X" when it has not.
- The auditor explicitly classifies each finding as confirmed, potential or opportunity.
- "No findings" is a legitimate outcome.

---

## Scripts

[`scripts/collect-evidence.sh`](scripts/collect-evidence.sh) collects preliminary **signals** for a quality review: long files, console calls, TODO/FIXME markers, TypeScript `any` usage (heuristic), suspicious casts, and weak duplication hints.

Every finding carries `kind: "signal"` — these are NEVER confirmed findings. The agent must inspect the code at the cited location before reporting a real finding.

Use the script when:

- The user requests an audit.
- You need to know which files deserve a closer look before spending reading time.

Skip the script when:

- The change is trivial and you already know the relevant files.
- The goal is to read one specific file; the script is not faster than direct reading.
- The smell is suspected but no evidence yet; running the script just to confirm a hypothesis costs more than reading directly.

What the agent consumes:

- `findings[]` — strictly `signal` kind. Each comes with `path`, optional `line` and `message`.
- `counts` — heuristic totals (e.g. `long-file`, `console-call`).
- `warnings` and `partial: true` flags.

Hard limits in the script:

- No duplication %, bundle size or leak-risk claim.
- No severity assignment.
- No automated file rewrites.

If Bash is unavailable, the agent can perform the same heuristic with `grep`/`find` directly. The script saves typing, not knowledge.

`--max-results` caps how many signals are returned; if the cap is hit, the script says so and the agent should narrow the scope.

**No authorization required** to run.

---

## Efficient analysis and planning

Follow [`docs/efficient-analysis-policy.md`](../../docs/efficient-analysis-policy.md). Specific notes:

- A focused audit is usually `collect-evidence.sh --scope "<directory or component>"` followed by **selective** reading of a few reported locations. Reading the rest is wasteful.
- Do NOT upgrade a `signal` to a finding without verifying the code path.
- A short audit report for a small change is fine. A long report for a trivial change is overengineering.
- Reuse previously captured signals if the affected files have not changed.
