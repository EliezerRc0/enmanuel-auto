# Bloaters

This reference complements [code-quality-auditor](../SKILL.md). Bloaters are code that has grown too large or too primitive to remain comfortable. Each smell below is a **signal**, not a verdict. The auditor verifies context and impact before reporting.

Source of catalog: [Refactoring.Guru — Code Smells / Bloaters](https://refactoring.guru/refactoring/smells).

---

## Long Method

A function or procedure that has accumulated many responsibilities.

**Not automatically a problem when**:

- The responsibility is genuinely one (e.g. a parser with clear phases that read top-to-bottom).
- The method is well-named and its contents are short, dense expressions.
- Splitting would force passing many parameters or extracting shared state.

**Verify before reporting**:

- The method does multiple unrelated things (more than one reason to change).
- The method is hard to scan and reason about.
- Extracting one or more methods can be done without parameter lists exploding.

**Approach if confirmed**:

- [Refactoring: Extract Method](../../refactoring-advisor/references/refactoring-composing-methods.md).
- Use [Replace Temp with Query](../../refactoring-advisor/references/refactoring-composing-methods.md) when temporaries cloud the logic.

---

## Large Class

A class with many fields and methods.

**Not automatically a problem when**:

- The class represents one cohesive concept with many operations (e.g. a query builder).
- Several classes would share most of their dependencies, creating thin modules.

**Verify before reporting**:

- Distinct groups of fields and methods cluster around distinct concepts.
- Changes in one group often come with no change in another — but the class forces them to coexist.
- The class has more than one reason to change (Divergent Change).

**Approach if confirmed**:

- [Refactoring: Extract Class](../../refactoring-advisor/references/refactoring-moving-features.md).
- Sometimes [Extract Superclass](../../refactoring-advisor/references/refactoring-dealing-with-generalization.md) or [Extract Subclass](../../refactoring-advisor/references/refactoring-dealing-with-generalization.md) is better than splitting laterally.

---

## Primitive Obsession

Overuse of primitives instead of small objects (e.g. string for phone, number for currency).

**Not automatically a problem when**:

- The value is purely presentational or local.
- Introducing a type would only re-export equality and formatting.

**Verify before reporting**:

- The primitive carries real behavior (validation, formatting, parsing) that lives outside the class.
- Multiple primitives travel together as a "data clump" representing one concept.
- Type errors would be caught earlier with a real type.

**Approach if confirmed**:

- [Refactoring: Replace Primitive with Object](../../refactoring-advisor/references/refactoring-organizing-data.md).
- [Refactoring: Introduce Parameter Object](../../refactoring-advisor/references/refactoring-simplifying-method-calls.md) when parameters clump.

---

## Long Parameter List

A method that takes many parameters.

**Not automatically a problem when**:

- The parameters represent distinct concepts and rarely change together.
- All parameters are mandatory and logically related.

**Verify before reporting**:

- Several parameters change together; they represent one concept.
- Adding a parameter consistently ripples through callers.
- Parameters are used together inside the method.

**Approach if confirmed**:

- [Refactoring: Introduce Parameter Object](../../refactoring-advisor/references/refactoring-simplifying-method-calls.md).
- [Refactoring: Preserve Whole Object](../../refactoring-advisor/references/refactoring-simplifying-method-calls.md) when callers already pass a containing object.

---

## Data Clumps

Groups of fields, parameters or variables that travel together.

**Not automatically a problem when**:

- The clump is local to one method and short-lived.

**Verify before reporting**:

- The same group appears in multiple methods, modules or classes.
- Removing one member of the group is rarely a real change.

**Approach if confirmed**:

- [Refactoring: Extract Class](../../refactoring-advisor/references/refactoring-moving-features.md).
- [Refactoring: Introduce Parameter Object](../../refactoring-advisor/references/refactoring-simplifying-method-calls.md).

---

## Auditor discipline

For each candidate bloater:

1. Identify the **concrete cost** (slows a change? hides bugs? hurts readability? slows onboarding?).
2. Quantify if possible (how many places? over what period?).
3. Confirm with at least one code reference.
4. Recommend the smallest refactor that addresses the cost.
5. If the cost is acceptable and the refactor would change more than it helps, do not report it as a problem.

The auditor never inflates bloaters to justify speculative refactors.
