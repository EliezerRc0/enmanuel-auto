# Object-Orientation Abusers

This reference complements [code-quality-auditor](../SKILL.md). These smells reflect incorrect or incomplete application of OO ideas. As with all smells, each is a **signal**, not a verdict.

Source of catalog: [Refactoring.Guru — Code Smells / OO Abusers](https://refactoring.guru/refactoring/smells).

---

## Switch Statements

`switch` or `if/else if` chains on a type code.

**Not automatically a problem when**:

- The cases are simple, the type is small and stable, and the switch lives in one well-named function.
- Replacing with polymorphism adds more concepts than it removes.

**Verify before reporting**:

- The switch is duplicated across multiple call sites.
- The number of cases is growing.
- Adding a new case forces changes in unrelated code (Shotgun Surgery).

**Approach if confirmed**:

- [Refactoring: Replace Conditional with Polymorphism](../../refactoring-advisor/references/refactoring-simplifying-conditionals.md).
- [Refactoring: Replace Type Code with Subclasses](../../refactoring-advisor/references/refactoring-organizing-data.md) for the underlying type model.
- A direct `map` lookup or a small `switch` may remain better than polymorphism.

The auditor does not recommend Strategy for every conditional — only those that meet the criteria in `pattern-decision-advisor`.

---

## Temporary Field

Fields that are set only under certain conditions (e.g. only inside a particular method or branch).

**Verify before reporting**:

- Code reading the field forgets to set it because the setting is non-obvious.
- The field's lifetime is unclear.

**Approach if confirmed**:

- [Refactoring: Extract Class](../../refactoring-advisor/references/refactoring-moving-features.md) so the field and its users live together.
- [Refactoring: Move Method](../../refactoring-advisor/references/refactoring-moving-features.md) when the field's user is elsewhere.

---

## Refused Bequest

A subclass that ignores or partially uses an inherited interface.

**Verify before reporting**:

- The subclass overrides a method only to throw, or never uses an inherited method.
- The hierarchy was inherited out of code reuse rather than abstraction.

**Approach if confirmed**:

- [Refactoring: Replace Inheritance with Delegation](../../refactoring-advisor/references/refactoring-dealing-with-generalization.md).
- [Refactoring: Push Down Method](../../refactoring-advisor/references/refactoring-dealing-with-generalization.md) for methods that only some subclasses use.

---

## Alternative Classes with Different Interfaces

Two classes whose methods do similar things under different names.

**Verify before reporting**:

- Code that should be uniform has to know which class it is dealing with.
- Tests or callers duplicate logic for both.

**Approach if confirmed**:

- [Refactoring: Rename Method](../../refactoring-advisor/references/refactoring-simplifying-method-calls.md) on both classes.
- Move methods to a shared place or interface only if the abstraction is genuine.

---

## Auditor discipline

OO abuses are real only when the abstraction the language offers would genuinely reduce change cost. Otherwise, the structures are just code.

For each candidate:

1. State the concrete change cost.
2. Show at least one code reference.
3. Verify the proposed abstraction fits the **actual** context, not the textbook example.
4. Confirm behavior preservation strategy.

The auditor does not report OO abuses to justify introducing class hierarchies the project does not need.
