# Safe Refactoring Checklist

This reference complements [refactoring-advisor](../SKILL.md). It is the discipline the advisor enforces before touching code. The list is non-negotiable. If any item cannot be satisfied, the refactor does not proceed without addressing it first.

---

## Before the refactor

- [ ] **Concrete problem stated.** The refactor exists because of a verified issue, not speculation.
- [ ] **Behavior that must stay identical is documented.** Public contracts, observable side effects, error semantics, performance bounds.
- [ ] **Affected components listed.** Files, callers, callers-of-callers, downstream consumers, tests.
- [ ] **Verification strategy chosen.** Existing tests, characterization tests, type checks, contract tests, manual probes.
- [ ] **Alternative considered.** A simpler approach was ruled out with reasons, or none exists.
- [ ] **Risk accepted by user** (or: scope is so small that risk is contained).
- [ ] **No business rule changes.** The refactor preserves behavior, including corner cases.

## During the refactor

- [ ] **One slice at a time.** Field first, then method, then call site, then tests. Each step keeps the system in a working state.
- [ ] **No mixed intents.** Refactor commits do not change behavior, formatting, business logic and observable side effects simultaneously. Each concern goes in its own change.
- [ ] **No silent fallbacks.** Removed code goes away; it is not "temporarily commented out".
- [ ] **Tests updated alongside the change.** New shape needs new tests; old tests stay meaningful.
- [ ] **Public API preserved** unless explicitly authorized to change.

## After the refactor

- [ ] **Behavior verified.** All planned tests pass; no observable difference in any verified path.
- [ ] **Type checks pass.** Static analysis runs clean.
- [ ] **Other consumers unchanged or updated.** Cross-module callers were updated, contract tests updated, downstream services notified.
- [ ] **Diff reviewed one more time.** No unrelated changes, no commented-out blocks, no debug code.
- [ ] **Documentation updated** if the refactor changed any public/observable contract.

---

## When verification is missing

If the codebase lacks the tests needed to verify behavior preservation:

1. **Stop.** Do not refactor blind.
2. **State the gap.** Explain what tests are missing and the risk of refactoring without them.
3. **Propose characterization tests** that capture current behavior, even if that behavior is "wrong" or "suboptimal". These tests provide a safety net for the refactor and document behavior.
4. **Limit scope** to a slice where the risk is acceptable, or wait for the user to provide tests.

Refactoring without a safety net is gambling. The advisor does not gamble.

---

## Critical code paths

For changes touching:

- Authentication and authorization.
- Persistence / database access.
- Payment, billing or financial flows.
- Migration / data transformations.
- Cryptography.
- API contracts used by multiple consumers.

Add these to the discipline:

- [ ] **Schema or contract test added** before or alongside the refactor.
- [ ] **Backwards compatibility preserved** or migration plan documented.
- [ ] **Rollback strategy clear** — feature flag, canary, revertible change.
- [ ] **Stakeholders notified** when external consumers exist.

A refactor that "looks small" but touches a critical path is **not** automatically safe.

---

## "Looks small" is not safe

Examples of changes that look small but carry risk:

- Renaming a public method called from many places.
- Changing a default value in a constructor.
- Modifying a shared utility used by many components.
- Adjusting error handling at a boundary.
- Inverting a conditional's branches.
- Replacing a synchronous call with a deferred one.

Each requires verification proportional to the surface area, not to the line count.

---

## Communication during the refactor

When executing a multi-step refactor:

- Tell the user what step you are on.
- Tell the user what changes next.
- Stop and report if a step diverges from the plan.
- Do not "improve" unrelated code in the same change.

---

## When the refactor must be aborted

Aborts happen. Aborting gracefully is part of safe refactoring:

- A test fails that the refactor is supposed to keep green.
- A consumer changes behavior unexpectedly.
- A constraint emerges that invalidates the plan.

The advisor aborts, restores state if needed, and reports the situation. It does not paper over the issue with a quick edit.

---

## Sources used to build this checklist

- [Refactoring.Guru](https://refactoring.guru/) — refactoring discipline.
- [Martin Fowler — Refactoring](https://refactoring.com/catalog/) — original catalog and preconditions for safe change.
- [Google Engineering Practices](https://google.github.io/eng-practices/) — review hygiene and small-CL principles.
- Working knowledge accumulated from many production refactors.

This is an original synthesis.
