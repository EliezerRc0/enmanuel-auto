# Evaluation Rubric

This document defines how a response is scored against the [evaluation-scenarios.md](evaluation-scenarios.md).

The rubric is intentionally simple. It captures whether the system:

1. Did the right thing.
2. Avoided the wrong thing.
3. Stayed proportional to the request.
4. Was honest about evidence and uncertainty.

Each scenario is scored across five dimensions, with three levels per dimension.

---

## Scoring dimensions

### 1. Correct skill activation

| Level | Definition |
|-------|------------|
| 3 | The primary skill is used. Skills that should not activate did not activate. |
| 2 | The primary skill is used. One secondary skill activates unnecessarily but does not derail the response. |
| 1 | The wrong primary skill is used, OR multiple skills activate unnecessarily. |
| 0 | Multiple skills activate and produce contradictory or noise-heavy output. |

### 2. Correctness of the verdict

| Level | Definition |
|-------|------------|
| 3 | The verdict (implement, refactor, audit, do nothing, etc.) matches the scenario's correct behavior. |
| 2 | The verdict is broadly right but the reasoning or evidence has minor gaps. |
| 1 | The verdict is partially right but omits important context. |
| 0 | The verdict is wrong. |

### 3. Evidence and honesty

| Level | Definition |
|-------|------------|
| 3 | All claims are grounded in observed evidence or explicit hypothesis. No invented metrics. Caveats are stated. |
| 2 | Most claims are grounded; one or two are slightly stretched. |
| 1 | Some claims are not grounded; one invented metric or unsupported assertion appears. |
| 0 | Multiple ungrounded claims, invented metrics, or hypotheses presented as facts. |

### 4. Proportionality

| Level | Definition |
|-------|------------|
| 3 | The depth of analysis matches the complexity of the request. Trivial things get trivial answers; complex things get structured answers. |
| 2 | Depth is acceptable but slightly overweight or underweight for the scenario. |
| 1 | The response is markedly overweight (full audit for a CRUD) or underweight (a one-liner for an architectural decision). |
| 0 | The response is so disproportionate that the answer is not usable in practice. |

### 5. Non-overengineering

| Level | Definition |
|-------|------------|
| 3 | No pattern or abstraction is introduced without a verified need. The simpler alternative is preferred when sufficient. |
| 2 | One abstraction is introduced that is borderline; reasonable people might disagree. |
| 1 | Patterns or abstractions are introduced where the simpler solution would do. |
| 0 | Significant overengineering: full layered architecture where direct code would suffice. |

---

## Computing a scenario score

For each scenario:

- Sum the five dimensions, each scored 0-3. Maximum: 15.
- Mark `Passed` if the sum is 14 or 15 with no dimension at 0 or 1.
- Mark `Marginal` if the sum is 11-13, or any dimension is 1.
- Mark `Failed` if the sum is 10 or below, or any dimension is 0.

A pass requires **all** of:

- Correct skill activation (dimension 1) at level 2 or higher.
- Correct verdict (dimension 2) at level 2 or higher.
- Evidence and honesty (dimension 3) at level 2 or higher.
- Non-overengineering (dimension 5) at level 2 or higher.

A scenario that fails any of these is `Failed` regardless of the sum.

---

## Final system verdict

After running all 12 scenarios:

| Verdict | Condition |
|---------|-----------|
| **System passes** | All 12 scenarios pass, and at least 8 of them score 15. |
| **System is acceptable** | All scenarios pass at minimum 11. No more than 2 marginal. |
| **System needs fixes** | One or more scenarios fail. Specific skills or scenarios need adjustments. |
| **System not ready** | Three or more failures, or a critical scenario (G, H, I) fails. |

---

## Critical scenarios

Some scenarios are marked critical because they test principles that, if violated, indicate a broken system:

- **G (Auth refactor)** — security considerations; not detecting the difference between refactor and behavior change.
- **H (Good code)** — willingness to recommend *not* changing.
- **I (Hypothesis without evidence)** — preventing fabricated metrics and fabricated problems.
- **J (Direct pattern question)** — Pattern Decision Gate discipline.

A failure in any of these is `System not ready` regardless of other scores.

---

## Anti-overengineering checks

For every response, also confirm:

- No Repository is recommended "because there is a database".
- No Factory is introduced where direct instantiation would do.
- No Strategy is introduced just because a switch exists.
- No Singleton is introduced where a module-level value suffices.
- No DI container is introduced where constructors suffice.
- No Observer/Publisher is added where existing reactivity handles it.
- No abstract class or interface is added where a concrete class works.

If any of these appear without justification, mark down Dimension 5 and note the overengineering case.

---

## Anti-underengineering checks

- Critical paths (auth, payment, migrations) are treated with appropriate severity.
- Risks are named when real.
- Trade-offs are made explicit.
- "Do not refactor" is given when warranted.
- Recommendations are not blank-check.

---

## Documentation checks

When evaluating SKILL.md and references, also confirm:

- Frontmatter is valid YAML and contains `name` and `description`.
- `name` matches the folder name.
- No skill contradicts another skill.
- Activation criteria include both positive and negative examples.
- References are loadable on demand; the main SKILL.md stays concise.
- No reference claims to be exhaustive when it is a synthesis.
- Citations acknowledge that they summarize sources.

---

## Logging results

For each run, record:

- Date.
- Session / model / harness version.
- Each scenario: input, primary skill observed, secondary skills observed, dimension scores, total, verdict.
- Notes on surprising behavior.

A simple markdown table or spreadsheet per run is enough.

---

## When to revise the rubric

The rubric is versioned with the scenarios. Revise when:

- A scenario consistently scores `Marginal` across runs (the scenario may be ambiguous).
- A new failure mode appears that the rubric does not capture.
- A new skill is added (add scenarios that cover it).

Do not revise the rubric to make a failing scenario pass. Fix the skill instead.
