# Couplers

This reference complements [code-quality-auditor](../SKILL.md). Couplers describe excessive coupling between classes or modules. A measured amount of coupling is necessary; the smells here describe **harmful** coupling.

Source of catalog: [Refactoring.Guru — Code Smells / Couplers](https://refactoring.guru/refactoring/smells).

---

## Feature Envy

A method uses more features of another class than its own.

**Verify before reporting**:

- The method accesses several getters or methods of another object.
- Few fields/methods of its own class are touched.

**Approach if confirmed**:

- [Refactoring: Move Method](../../refactoring-advisor/references/refactoring-moving-features.md).
- [Refactoring: Extract Method](../../refactoring-advisor/references/refactoring-composing-methods.md) on the part that belongs elsewhere.

---

## Inappropriate Intimacy

Two classes rely on each other's private details.

**Verify before reporting**:

- Methods frequently reach across class boundaries.
- Bidirectional dependencies exist where one would do.
- Changes to one class constantly force changes in the other.

**Approach if confirmed**:

- [Refactoring: Move Method](../../refactoring-advisor/references/refactoring-moving-features.md) and [Move Field](../../refactoring-advisor/references/refactoring-moving-features.md).
- [Refactoring: Change Bidirectional Association to Unidirectional](../../refactoring-advisor/references/refactoring-organizing-data.md).
- [Refactoring: Replace Inheritance with Delegation](../../refactoring-advisor/references/refactoring-dealing-with-generalization.md).
- [Refactoring: Hide Delegate](../../refactoring-advisor/references/refactoring-moving-features.md).

---

## Message Chains

A long chain of navigation through other objects (`a.getB().getC().getD().doX()`).

**Not automatically a problem when**:

- The chain is between an aggregate root and its parts (a known traversal pattern).
- The intermediate classes are stable domain models.

**Verify before reporting**:

- The chain spans independent modules or services.
- The chain length and naming suggest intermediate objects are leaking structure.

**Approach if confirmed**:

- [Refactoring: Hide Delegate](../../refactoring-advisor/references/refactoring-moving-features.md).
- [Refactoring: Extract Method](../../refactoring-advisor/references/refactoring-composing-methods.md) and [Move Method](../../refactoring-advisor/references/refactoring-moving-features.md).
- Consider introducing a service or facade *only if the navigation genuinely crosses a boundary*.

---

## Middle Man

A class whose interface is mostly delegating to another.

**Verify before reporting**:

- Most methods are one-line delegations.
- The class adds no policy, validation or aggregation.

**Approach if confirmed**:

- [Refactoring: Remove Middle Man](../../refactoring-advisor/references/refactoring-moving-features.md).
- [Refactoring: Inline Class](../../refactoring-advisor/references/refactoring-moving-features.md).
- [Refactoring: Replace Delegation with Inheritance](../../refactoring-advisor/references/refactoring-dealing-with-generalization.md) when appropriate.

---

## Additional coupling concerns the auditor may raise

- **Circular dependencies** between modules or services.
- **Boundary violations** (UI depending on data layer, business logic reaching into transport).
- **Hidden temporal coupling** (state mutates in a sequence callers must respect without being told).

Each is reported only with concrete evidence.

---

## Auditor discipline

Coupling is fundamental — not all coupling is a smell. The auditor:

- Reports coupling smells only when the coupling **hurts a concrete change** (slow, error-prone, brittle).
- Distinguishes stable, intentional coupling (e.g. an aggregate) from accidental coupling.
- Avoids proposing "decouple everything" — that is itself a form of overengineering.

When proposing decoupling, the auditor cites a change scenario that the decoupling would have made easier.
