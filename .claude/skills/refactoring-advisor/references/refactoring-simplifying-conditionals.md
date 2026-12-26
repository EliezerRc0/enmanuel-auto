# Simplifying Conditional Expressions

This reference complements [refactoring-advisor](../SKILL.md). These refactors make conditionals easier to read and reason about. They do not change business logic.

Source: [Refactoring.Guru — Simplifying Conditional Expressions](https://refactoring.guru/refactoring/simplifying-conditional-expressions).

---

## Decompose Conditional

Extract the condition, the then-branch and the else-branch into named methods.

**Use when**:

- The condition is complex.
- The branches are long or have multiple parts.
- Reading the conditional requires mental simulation.

**Avoid when**:

- The conditional is short and the names add little.

---

## Consolidate Conditional Expression

Combine a sequence of conditionals that return the same result into a single boolean expression.

**Use when**:

- Several checks lead to the same outcome (e.g. early return).
- Reading each guard separately hides the intent ("any of these conditions means failure").

**Avoid when**:

- The combined expression becomes unreadable.
- The conditions are conceptually distinct even if they lead to the same outcome.

---

## Consolidate Duplicate Conditional Fragments

Move code that runs in every branch to the outside of the conditional.

**Use when**:

- Identical setup or teardown appears in every branch.
- A `try { common; branch }` structure is clearer than duplicated calls.

---

## Remove Control Flag

Replace a flag that drives post-loop behavior (e.g. "found" booleans) with `return`, `break` or extracting the loop into a method.

**Use when**:

- The flag's only purpose is to allow the loop body to finish early.
- The flag adds a second concept that the reader must track.

**Avoid when**:

- The flag carries information out of the loop.

---

## Replace Nested Conditional with Guard Claauses

Invert the structure so each special case returns early, leaving the main path flat.

**Use when**:

- Nested conditionals obscure the happy path.
- Each guard represents a precondition or exceptional case.

**Avoid when**:

- The main path needs context the guards would otherwise short-circuit.

---

## Replace Conditional with Polymorphism

Use polymorphism to dispatch on type instead of branching on a type code.

**Use when**:

- The conditional switches on a type code with stable cases.
- Each case has distinctive behavior.
- The switch is duplicated or growing.

**Avoid when**:

- The cases are few, stable, and the switch is well-encapsulated.
- Polymorphism would add indirection without simplifying a change.

(See `pattern-decision-advisor` — polymorphism is a real option, not a default.)

---

## Introduce Null Object

Replace null checks with a null-object that has neutral behavior.

**Use when**:

- Many call sites check for null and have a default branch.
- The default behavior is well-defined and identical.

**Avoid when**:

- The default behavior varies by call site.
- Null is a meaningful error condition that should be surfaced.

---

## Introduce Assertion

Make an invariant explicit using an assertion when the invariant is not obvious from the code.

**Use when**:

- A precondition must hold for the method to be correct.
- The failure of the precondition is a programming error, not an external input.

**Avoid when**:

- The condition is not really an invariant (depends on external state).
- The assertion is in production-critical code where it would crash on rare but valid inputs.

---

## Critical reminders

- Refactors here **change the structure** of conditional logic, not the **decisions**. They do not "fix a bug" by silently changing rules.
- A conditional that has been simplified should produce identical outputs for all inputs.
- A conditional that became flat but harder to read has not been improved.

---

## Verification strategy

- Existing tests should cover the branches. If not, characterize the behavior first.
- Trace all inputs and confirm outputs match.
- For guard clauses, ensure the **order** of guards is intentional and the early returns are correct.
