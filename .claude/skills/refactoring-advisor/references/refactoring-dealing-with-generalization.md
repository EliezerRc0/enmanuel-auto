# Dealing with Generalization

This reference complements [refactoring-advisor](../SKILL.md). These refactors deal with inheritance, abstraction and the lifecycle of class hierarchies.

Source: [Refactoring.Guru — Dealing with Generalization](https://refactoring.guru/refactoring/dealing-with-generalization).

---

## Pull Up Field

Move a field from subclasses to the parent when it is duplicated across all subclasses.

**Use when**:

- Multiple subclasses define the same field with the same name and intent.
- The parent can hold the field centrally.

---

## Pull Up Method

Move a method from subclasses to the parent when the implementations are identical.

**Use when**:

- Two or more subclasses have a method with the same body.
- The parent can host the shared implementation.

**Avoid when**:

- The methods look similar but have semantic differences that are hard to consolidate safely.

---

## Pull Up Constructor Body

Move common constructor logic to the parent's constructor.

**Use when**:

- Multiple subclasses share a common initialization step.

---

## Push Down Method

Move a method only used by one subclass into that subclass.

**Use when**:

- A method on the parent is used by one subclass only.
- The method is broadening the parent's public surface unnecessarily.

---

## Push Down Field

Same idea for a field used by a single subclass.

---

## Extract Subclass

Create a subclass to host behavior that only some instances have.

**Use when**:

- The parent class has fields or methods that are meaningless for some instances.
- A subset of behavior is shared by a subset of instances.

**Avoid when**:

- The variation is better expressed as a strategy or a separate type the parent composes.

---

## Extract Superclass

Create a parent class to host shared behavior of two existing classes.

**Use when**:

- Two classes share fields and methods without a real "is-a" relationship.
- The shared abstraction is meaningful.

**Avoid when**:

- The shared elements are coincidental.

---

## Collapse Hierarchy

Merge a subclass into its parent when the distinction no longer pays.

**Use when**:

- The subclass adds no behavior or has shrunk to a thin specialization.
- The hierarchy is one level deep and costs more than it provides.

---

## Form Template Method

Move the invariant steps of similar algorithms to the parent, leaving the variable steps to subclasses.

**Use when**:

- Two subclasses have algorithms with the same structure and different steps.
- The shared structure should be enforced.

**Avoid when**:

- The shared structure is incidental.
- Subclasses diverge in many steps, not just a few.

---

## Replace Inheritance with Delegation

Use composition when inheritance is the wrong relationship.

**Use when**:

- The subclass uses only part of the parent's interface.
- The "is-a" relationship is forced.
- Lifecycle or context differs between parent and what would be the subclass.

---

## Replace Delegation with Inheritance

Use inheritance when delegation has too many wrapper methods for too little added value.

**Use when**:

- The delegating class exposes the full delegated interface.
- The added abstractions are empty wrappers.
- The relationship is genuinely "is-a".

**Avoid when**:

- The inheritance would force the new parent to support a wider interface than it should.

---

## Replace Abstract Concrete with Prototypes / Replace Inheritance with Interface (Common variants)

These are sometimes listed as separate refactors in different catalogs.

- Use **interfaces** when multiple unrelated classes share an interface but not implementation.
- Use **abstract base** when implementation is shared as well.
- Use **composition** when the relationship is "uses", not "is-a".

---

## Discipline

Generalization refactors are the most likely to introduce accidental overengineering. The advisor:

- Verifies the abstraction captures a real, shared concept.
- Confirms the abstraction survives change (e.g. when a new subclass is added).
- Avoids deep hierarchies when a flat structure or composition would do.

Each pull up / push down should be paired with verification:
- Tests cover both the moved and unmoved uses.
- The hierarchy is one level shallower (Push Down) or one level narrower (Collapse) when claimed.

---

## When not to use these

- For a single use case, prefer direct composition or duplication.
- For polymorphic behavior used once or twice, prefer `switch` or a parameter object over a class hierarchy.
- For framework boundaries (e.g. React components, lifecycle hooks), follow framework conventions rather than pulling methods "up" mechanically.

---

## Verification strategy

- Hierarchy refactors are best verified by **type checks** and **tests for each subclass**.
- Diff the public surface of the parent before and after.
- Diff the lifecycle: construction, teardown, observable side effects.

A hierarchy refactor that confuses the reader has regressed the code, even if it runs.
