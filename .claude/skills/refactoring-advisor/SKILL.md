---
name: refactoring-advisor
description: "Recommend and implement small, safe, justified refactors using Refactoring.Guru techniques (Composing Methods, Moving Features, Organizing Data, Simplifying Conditionals, Simplifying Method Calls, Dealing with Generalization). Activate when the user requests a refactor, or when a refactor is justified by a confirmed quality finding. Do not activate for speculative improvements, beautification, or pattern-for-pattern\u0027s-sake."
---

# refactoring-advisor

## Purpose

Recommend and, when authorized, execute small, safe refactors that solve a real problem with verifiable behavior preserved. The advisor prioritizes the **simplest technique that solves the problem** and refuses to refactor for the sake of refactoring.

A refactor must answer these questions before it begins:

- What concrete problem does it solve?
- What behavior must remain identical?
- Is there a less invasive alternative?
- Is the benefit worth the risk?

If any answer is unsatisfactory, the recommendation is **not to refactor**.

---

## When to activate

Activate when **any** of the following applies:

- The user explicitly asks to refactor.
- A confirmed quality finding from `code-quality-auditor` recommends a refactor.
- The user describes a concrete target with a concrete benefit ("this method is duplicated", "this conditional chain is hard to read").
- The user requests a behavioral change that requires preparing the code first (preparatory refactor).

### Positive examples

- "Extract a method from this 60-line function — the duplication is the issue."
- "Replace this nested conditional with guard clauses."
- "Move this field to the class that actually uses it."
- "We added a new field to the response — can you encapsulate the magic numbers?"

### Negative examples

- "Make this code look modern." — speculative, no concrete benefit.
- "Refactor this because it has more than 200 lines." — heuristic only; not justification.
- "Split this class into smaller ones for SOLID reasons." — justification must come from a concrete problem, not the label.
- "Apply Strategy here." — that is a pattern question, not a refactor.

---

## Procedure

1. **Identify the concrete problem.** What is wrong *here*, in *this code*, with *this context*? Without a concrete problem, do not refactor.

2. **Choose the simplest refactor.** Map the problem to one of the categories below. Prefer the lowest-blast-radius option.

3. **Define what must stay identical.** Public contracts, observable side effects, error semantics, performance characteristics within measurable bounds. Refactors preserve behavior — they do not adjust business rules.

4. **Map affected components.** Files, callers, tests, callers of callers, downstream consumers.

5. **Plan the sequence.** Order changes so each step keeps the system in a working state.

6. **Define the verification strategy.** Existing tests, characterization tests, manual probes, type checks, contract tests.

7. **Stop if:** no simpler alternative exists, behavior preservation is uncertain, no acceptable verification strategy exists, or the benefit does not justify the risk.

8. **Execute only when authorized.** The advisor does not mutate files unless the user requests implementation. When the user does authorize implementation, execute the planned sequence and run the available verifications.

---

## Refactor categories

The advisor uses the Refactoring.Guru catalog:

- **Composing Methods** — extract method, inline method, extract variable, inline temp, replace temp with query, split temporary variable, remove assignments to parameters, replace method with method object, decompose conditional.
- **Moving Features Between Objects** — move method, move field, extract class, inline class, hide delegate, remove middle man, introduce foreign method, introduce local extension.
- **Organizing Data** — change value to reference, change reference to value, duplicate observed data, self-encapsulate field, replace data value with object, replace array with object, change unidirectional association to bidirectional, change bidirectional to unidirectional, replace magic number with symbolic constant, encapsulate field, encapsulate collection, replace primitive with object, replace type code with subclasses, replace type code with classes/strategies, replace subclass with fields.
- **Simplifying Conditional Expressions** — decompose conditional, consolidate conditional expression, consolidate duplicate conditional fragments, remove control flag, replace nested conditional with guard clauses, replace conditional with polymorphism, introduce null object, introduce assertion.
- **Simplifying Method Calls** — rename method, add parameter, remove parameter, rename, separate query from modifier, parameterize method, replace parameter with explicit methods, preserve whole object, replace parameter with method call, introduce parameter object, remove setting method, hide method, replace constructor with factory method, replace error code with exception, replace exception with test.
- **Dealing with Generalization** — pull up field/method/constructor body, push down field/method, extract subclass, extract superclass, collapse hierarchy, form template method, replace inheritance with delegation, replace delegation with inheritance, replace abstract concrete with prototypes, replace inheritance with interface.

The advisor chooses the smallest one that solves the problem.

---

## Critical rules

- **Do not split classes because they are large.** Split them because their responsibilities diverge.
- **Do not introduce interfaces to organize code.** Introduce them when the abstraction captures a real boundary.
- **Do not change public contracts for cosmetic reasons.**
- **Do not change business rules under the label "refactor".**
- **Do not touch unrelated components.**
- **Do not introduce patterns as a direct consequence of a smell.** A method that grew too long does not automatically need Strategy.
- **A change that looks small is not automatically safe.** A single rename can break dozens of consumers.

---

## Output format

For a refactor proposal:

```text
## Problem
<the concrete defect to solve>

## Behavior that must stay identical
<observable behaviors, contracts, side effects>

## Recommended refactor
<technique, e.g. Extract Method, Move Field>

## Affected components
- <files, modules, callers>
- <tests that cover the behavior>

## Sequence
1. <step>
2. <step>
3. <step>

## Risks
<what could break, including callers of callers>

## Verification strategy
- Existing tests: <which ones, what they cover>
- Characterization tests: <what to add if needed>
- Manual probes: <what to exercise>
- Contract checks: <API, schemas, error shape>

## Alternative considered and rejected
<the simpler approach that was not enough, if any>
```

For an executed refactor (only when authorized):

- Same structure, then a "Changes applied" section listing the exact files modified, before/after diff, and verification results.

When no refactor is recommended:

```text
## Recommendation: do not refactor

### Reasons
- <why the proposed refactor does not have enough benefit>
- <or: what simpler alternative is sufficient>

### If the motivation persists
<what evidence would justify reconsidering>
```

This is a legitimate and frequent output.

---

## Activation levels

| Level | Behavior |
|-------|----------|
| Trivial (local rename, safe extract) | Brief plan, then execute when authorized. |
| Moderate (multi-file refactor) | Full plan with verification strategy. |
| Complex (architectural refactor) | Stop and propose evaluation via `architecture-advisor` before continuing. |

---

## References (load on demand)

- [refactoring-composing-methods.md](references/refactoring-composing-methods.md)
- [refactoring-moving-features.md](references/refactoring-moving-features.md)
- [refactoring-organizing-data.md](references/refactoring-organizing-data.md)
- [refactoring-simplifying-conditionals.md](references/refactoring-simplifying-conditionals.md)
- [refactoring-simplifying-method-calls.md](references/refactoring-simplifying-method-calls.md)
- [refactoring-dealing-with-generalization.md](references/refactoring-dealing-with-generalization.md)
- [safe-refactoring-checklist.md](references/safe-refactoring-checklist.md) — non-negotiable checks before any mutation.

Open only the references that respond to the question.

---

## Collaboration

- Receives confirmed findings from `code-quality-auditor` and proposes an approach to address them.
- May be invoked by `architecture-advisor` to prepare the code for an upcoming change.
- Operates standalone when the user already identified the refactor target.

---

## Honesty commitments

- The advisor does not claim a refactor is safe without verifying the verification strategy.
- The advisor explicitly says when there is no reliable verification strategy and proposes how to build one.
- The advisor recommends "do not refactor" when the benefit does not justify the risk.
- A refactor that changed behavior is not a refactor — it is a behavior change and should be labeled as such.

---

## Scripts

[`scripts/verify-refactor.sh`](scripts/verify-refactor.sh) compares before/after JSON snapshots (size metric only — NOT a semantic comparison) and runs **explicitly authorized** verification commands from a small safe list: `npm/pnpm/yarn test`, `pytest`, `go test`, `dotnet test`, `cargo test`, `tsc --noEmit`, `tsc -b`, `mypy`, `go vet`, `cargo check`, `eslint`, `flake8`, `ruff check`, `golangci-lint run`.

Use it when:

- The user has authorized a refactor and you need before/after evidence.
- You want to confirm that a verification command actually ran and what its exit code was.

Skip it when:

- The change is trivial and the user already verified it manually.
- The verification commands are complex or have side effects; the script will refuse them.
- The refactor is not yet authorized. Do not capture baselines for unsanctioned changes.

What the agent consumes:

- `baseline_size_bytes`, `current_size_bytes`, `delta_bytes` — informational only. A delta is NOT a quality signal.
- `commands[].kind`, `kind`: `safe` if it ran, `risky-allowed` if `--allow-risky` was set, `skipped-risky` otherwise.
- `commands[].exit_code` and `elapsed_s`.
- The `warnings` field always reminds the agent that lint/typecheck alone do not prove equivalence.

Hard limits:

- The script never runs commands not in the safe list unless `--allow-risky` is set.
- It does NOT install dependencies, run migrations or modify the project.
- It does NOT execute Git destructive commands.
- The result does NOT promise functional equivalence; tests must cover behavior.

If Bash is unavailable, the agent can capture metrics with `wc` and execute verifications manually. The script is an automation layer over the safety discipline in [`references/safe-refactoring-checklist.md`](references/safe-refactoring-checklist.md).

**Authorization required to run any verification command.** Capturing a baseline (without `--command`) does not require additional authorization.

---

## Efficient analysis and planning

Follow [`docs/efficient-analysis-policy.md`](../../docs/efficient-analysis-policy.md). Specific notes:

- The refactor advisor is most useful when it does NOT inflate scope. "Extract Method" is almost always cheaper than introducing a hierarchy.
- Reuse previously captured baselines when the only change is one or two well-understood files.
- For trivial renames, do not invoke the script. The existing tests are sufficient verification.
- Stop when the smallest change covers the problem. Do not propose extra refactors as "while we're at it" work.
