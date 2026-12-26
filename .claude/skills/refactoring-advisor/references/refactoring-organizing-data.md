# Organizing Data

This reference complements [refactoring-advisor](../SKILL.md). These refactors restructure how data is represented and accessed. They are particularly useful when a primitive or loose structure is hiding real concepts.

Source: [Refactoring.Guru — Organizing Data](https://refactoring.guru/refactoring/organizing-data).

---

## Change Value to Reference

Turn a value object (immutable, copied) into a reference object (shared identity).

**Use when**:

- Object identity matters and duplicate instances are confusing.
- Updating one instance must affect all consumers.

**Avoid when**:

- The value is naturally immutable and equality is well-defined.
- The reference would introduce shared mutable state where none is needed.

---

## Change Reference to Value

Turn a reference object into a value object (immutable).

**Use when**:

- Equality by content is more useful than identity.
- Immutability removes concurrency hazards.
- The object is small and self-contained.

---

## Duplicate Observed Data

Replace duplicated structure with a single source of truth.

**Use when**:

- The same data is represented in two places that drift.
- One form is closer to the domain; the other is closer to a UI / persistence concern.

**Avoid when**:

- The duplication is justified by a real boundary (API DTO vs domain entity).

---

## Self-Encapsulate Field

Access fields through getters and setters even inside the class.

**Use when**:

- Future evolution may add validation or side effects.
- The field is accessed from multiple methods; centralizing rules helps.

**Avoid when**:

- The class is a record and accessors add noise.

---

## Replace Data Value with Object

Introduce a small class for a primitive that carries behavior.

**Use when**:

- The primitive has validation, formatting or business rules.
- The primitive represents a concept (money, date range, currency, identifier) whose use in many places suggests a type.

**Avoid when**:

- The data value is purely presentational.
- The class would only re-export equality.

---

## Replace Array with Object

Replace an array indexed by meaning (e.g. `data[0]`, `data[1]`) with a named-fields object.

**Use when**:

- The array's indices carry semantic meaning.
- Reading the array requires the reader to track what each index means.

**Avoid when**:

- The array is being passed to a downstream API that expects this shape.

---

## Change Unidirectional Association to Bidirectional

Add the back-reference when both sides need to navigate to the other.

**Use when**:

- Both sides have frequent need for the other.
- The added update responsibility is manageable.

**Avoid when**:

- Only one side needs to navigate; the other does not benefit.

---

## Change Bidirectional to Unidirectional

Remove the back-reference when only one side needs to navigate.

**Use when**:

- Only one direction is used in the code.
- Bidirectionality introduces update hazards or lifecycle complexity.

---

## Replace Magic Number with Symbolic Constant

Replace numeric literals with named constants.

**Use when**:

- The number has meaning tied to the domain (tax rate, retry limit, timeout).
- The number is used in multiple places.
- The reader must know what the literal means.

**Avoid when**:

- The number is universal (0, 1, 2 in indexing) and adding a name adds noise.
- Replacing introduces indirection without clarifying.

---

## Encapsulate Field

Make a public field private and provide accessors.

**Use when**:

- The field is read or written from outside the class.
- Future evolution may need to control how the field is accessed.

---

## Encapsulate Collection

Hide a collection behind methods that operate on the collection rather than expose raw access.

**Use when**:

- A getter returning a mutable collection allows external mutation that bypasses invariants.
- Operations on the collection (add, remove) have side effects.

---

## Replace Primitive with Object

Lift a primitive (string, int) into a small class when the class captures validation, formatting or behavior.

*(See Replace Data Value with Object — same idea, sometimes distinguished in practice.)*

---

## Replace Type Code with Subclasses

Replace a string or int field that represents type with subclasses.

**Use when**:

- The type code is a discriminator with stable set of values.
- Behavior differs by type.
- Subclasses can override or extend behavior cleanly.

**Avoid when**:

- The discriminator changes at runtime in ways subclasses cannot model.
- The discriminator is a feature flag, not a domain concept.

---

## Replace Type Code with Classes / Strategies

Similar to above, but using composition (Strategy) rather than inheritance.

**Use when**:

- The type code carries data shared by all instances and subclassing would duplicate fields.
- The behavior is meant to be swappable at runtime.

**Avoid when**:

- Inheritance models the polymorphism naturally and Strategy adds indirection without benefit.

---

## Replace Subclass with Fields

When a subclass has no behavior beyond its constructor, lift its data to the parent and remove the subclass.

**Use when**:

- Subclasses exist only to carry different data, not different behavior.
- The subclass hierarchy is one level deep and stable.

---

## Discipline

- Organizing data refactors often reveal **missing concepts**. The first move is often to introduce the right type.
- Each data refactor has a verification story: equality, serialization, schema, persistence, public contracts.
- Reorganizing data can break tests that rely on shape — update tests as part of the refactor.

---

## Verification strategy

- Unit tests for the affected operations.
- Schema or contract tests for persistence / API layers.
- A review of all uses of the old form to ensure none were missed.
