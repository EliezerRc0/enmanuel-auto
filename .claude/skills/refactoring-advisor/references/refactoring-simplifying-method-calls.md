# Simplifying Method Calls

This reference complements [refactoring-advisor](../SKILL.md). These refactors make method interfaces clearer and easier to use.

Source: [Refactoring.Guru — Simplifying Method Calls](https://refactoring.guru/refactoring/simplifying-method-calls).

---

## Rename Method

Change a method's name to communicate its purpose.

**Use when**:

- The current name does not describe what the method does.
- The name is a placeholder (`process`, `handle`, `doStuff`).
- Better naming unblocks comprehension and other refactors.

**Avoid when**:

- The method is in a public API with external consumers.

For external APIs, deprecate the old name; remove in a later version.

---

## Add Parameter

Add a parameter when the method genuinely needs new information.

**Use when**:

- A new requirement makes the existing signature insufficient.
- The new parameter has a clear default behavior in tests / users.

**Avoid when**:

- The new parameter only fits one of several call sites.

---

## Remove Parameter

Remove a parameter that the method no longer uses.

**Use when**:

- The parameter is dead — never read inside the method, or always passed a constant.
- The parameter is unused by all callers.

---

## Rename / Rename Field

Apply consistent, descriptive names to variables, fields, parameters, classes.

**Use when**:

- The current name obscures intent.
- The name is misleading, ambiguous or out of date.

---

## Separate Query from Parameter

Split a method that mutates state from a method that returns a value.

**Use when**:

- A method both returns information and changes state.
- Callers may want to query without side effects, or change state without using the return.

---

## Parameterize Method

Replace several methods that differ only in a value with a single method that takes the value as a parameter.

**Use when**:

- Methods are identical except for a constant or small variation.
- The duplication of method bodies is the source of bugs.

**Avoid when**:

- The methods diverge semantically and the parameter would be a magic number or flag.

---

## Replace Parameter with Explicit Methods

Inverse of Parameterize Method: replace one parameterized method with several explicit methods when the branches are semantically distinct.

**Use when**:

- Calls always pass specific values.
- The branching would be clearer at the call site.

---

## Preserve Whole Object

Pass a whole object instead of picking a few of its fields.

**Use when**:

- The method needs several fields of the same object.
- Adding a new field to the call would otherwise force many signature changes.

**Avoid when**:

- The method needs only one field and exposing the object would create unnecessary coupling.

---

## Replace Parameter with Method Call

When the value passed can be computed inside the callee, replace the parameter with a method call.

**Use when**:

- The caller is computing the value with code that the callee could equally produce.
- Removing the parameter simplifies the caller without obscuring the callee.

---

## Introduce Parameter Object

Replace a clump of parameters with a parameter object.

**Use when**:

- The same group of parameters travels together across methods.
- The group has a name in the domain.

---

## Remove Setting Method

Make a field that should not be changed after construction truly immutable.

**Use when**:

- The setter allows invalid transitions.
- The field's value is set once and used many times.

---

## Hide Method

Make a method that should not be called by clients private.

**Use when**:

- The method is internal-only but exposed publicly.
- Removing the public surface tightens the contract.

---

## Replace Constructor with Factory Method

Replace a constructor with a named factory that can choose subclass or describe the produced instance.

**Use when**:

- Construction is meaningful — variants, defaults, naming.
- Multiple constructors would be confusing.

**Avoid when**:

- Construction is trivial and direct instantiation is clearer.

(See `pattern-decision-advisor` — Factory is not a default.)

---

## Replace Error Code with Exception / Replace Exception with Test

Replace returning error codes with throwing exceptions when errors cross significant boundaries.

**Use when**:

- Errors must not be silently ignored at intermediate layers.
- The boundary between layers wants exceptions for true exceptional conditions.

Replace exceptions with tests / preconditions when:

- The "error" is a programming error caught locally.
- Throwing is unnecessary because the caller can prevent the failure.

---

## Discipline

- Interface refactors (rename, parameter changes) have **external blast radius**. Coordinate with version policy.
- An interface refactor that is not justified by real confusion is churn.
- Each signature change should be paired with verification: callers updated, tests updated, contracts documented.

---

## Verification strategy

- Type-check after a rename.
- Contract or schema tests.
- Update tests that target the old signature.
- Communicate breaks to other teams when APIs cross module boundaries.
