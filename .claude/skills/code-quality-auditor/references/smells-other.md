# Other Quality Concerns

This reference complements [code-quality-auditor](../SKILL.md). Beyond the Refactoring.Guru smell categories, the auditor may identify additional issues when there is verified evidence.

---

## Circular dependencies

A module depends on another that depends back on the first, directly or transitively.

**Why it matters**:

- Complicates understanding, packaging and incremental compilation.
- Often signals responsibilities that belong together.
- Makes mocking and testing harder.

**When to report**:

- The cycle crosses layers (UI ↔ data, service ↔ client).
- The cycle cannot be resolved by renaming or moving imports alone.
- The cycle forces coordinated changes that should be independent.

**Approach**:

- [Refactoring: Move Method / Move Field](../../refactoring-advisor/references/refactoring-moving-features.md).
- Extract the cycle's content into a third module.
- Introduce an interface boundary for stable contracts across the cycle.

---

## Architectural boundary violations

Code paths that cross layers in ways the architecture forbids.

Examples:

- Business logic executing SQL directly.
- UI components calling the data layer.
- Transport shapes leaking into the domain.

**Verify before reporting**:

- The boundary is documented and consistently applied elsewhere.
- The violation is real in the code, not a one-off escape hatch.

**Approach**:

- Move the violating logic into the layer that owns it.
- If the boundary is wrong for the codebase, the architecture itself needs to evolve — refer to `architecture-advisor`.

---

## Hidden temporal coupling

Two or more calls must occur in a particular order, but the code does not make the order explicit.

**Symptoms**:

- Method `setup()` must be called before `process()`, with no enforcement.
- State must be initialized through a particular sequence.
- Tests setup must mirror the implicit order.

**Approach**:

- Combine into a single method with clear steps.
- Move to a class whose state is constructed entirely (no init steps).
- Replace with a more honest abstraction (e.g. a builder or factory).

---

## Inconsistent error handling

The codebase mixes exception models, error return values, "result objects", callbacks, etc., without a clear rule for which to use.

**When to report**:

- The inconsistency is observable across multiple modules.
- The choice is not justified by language/library constraints.
- It causes real friction (callers unsure how to handle errors).

**Approach**:

- Pick one model for the domain and apply it consistently.
- Boundary modules may use a second model if required by external integrations.

---

## Stale or misleading documentation

Documentation that contradicts the code, lags behind changes, or describes obsolete behavior.

**Approach**:

- Update the documentation, or remove the lie.
- For API references, prefer generating docs from code where possible.

The auditor does not flag every outdated comment — only those that actively mislead.

---

## Brittle conventions

A convention that no one is willing to change but causes measurable friction.

**Symptoms**:

- Frequent PR comments asking to change a convention.
- Hidden knowledge required to follow the convention.
- Inconsistent application that the team re-litigates.

**Approach**:

- Document the convention.
- Automate enforcement where reasonable (lint, formatter).
- If the convention is genuinely poor, change it — but propose as `architecture-advisor` task if it is structural.

---

## Limits of smell-based auditing

The auditor stays honest about what smell-based auditing can and cannot do.

**It can**:

- Surface areas where the cost of change is high.
- Suggest candidate refactors with concrete evidence.
- Communicate the relative priority of issues.

**It cannot**:

- Prove a particular refactor is safe without tests and verification.
- Replace domain knowledge — many "smells" are fine in their domain.
- Justify architectural change without measurement.

The auditor is a careful reviewer, not a refactoring engine.
