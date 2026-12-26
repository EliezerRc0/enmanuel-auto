# Moving Features Between Objects

This reference complements [refactoring-advisor](../SKILL.md). These refactors move behavior or data to where they belong. They are appropriate when the current location creates coupling, change friction or reasoning cost.

Source: [Refactoring.Guru — Moving Features Between Objects](https://refactoring.guru/refactoring/moving-features).

---

## Move Method

Move a method to the class that uses it most.

**Use when**:

- A method uses more features of another class than its own.
- The class it lives in is mostly a passthrough.

**Steps**:

1. Identify the target class.
2. Copy the method (or use IDE-assisted move with reference updates).
3. Adjust the method body to use the target's fields and methods.
4. Update all callers.
5. Run tests.

**Avoid when**:

- The method is intentionally a facade or adapter.

---

## Move Field

Move a field to the class that uses it most.

**Use when**:

- A field is set or read primarily by another class.
- Encapsulation requires the data to live with the methods that use it.

---

## Extract Class

Create a new class and move fields and methods into it.

**Use when**:

- Two subsets of fields and methods cluster around distinct concepts.
- The class has more than one reason to change.
- The new class represents a cohesive concept that already exists implicitly.

**Steps**:

1. Decide the new class's responsibility.
2. Create the class.
3. Move fields and their accessors.
4. Move the methods that use them.
5. Adjust callers.
6. Run tests.

---

## Inline Class

Move a class's responsibilities into another and remove the class.

**Use when**:

- The class is no longer earning its keep.
- The class exists for historical reasons.
- The class is a lazy middleman.

---

## Hide Delegate

Hide a call to a delegate behind a delegating method on the client.

**Use when**:

- The client reaches through the delegate to use its features.
- The delegation should be opaque to the client.

---

## Remove Middle Man

Inline delegation methods when the delegate becomes a passthrough.

**Use when**:

- The middle man class delegates almost everything.
- Keeping the indirection costs more than it gains.

---

## Introduce Foreign Method

Add a method on a server class that the client needs but the server does not offer.

**Use when**:

- The server class is third-party or out of scope.
- A small, contained helper is genuinely needed.

**Avoid when**:

- Adding the method to the server is feasible (open-source or own dependency).
- The helper grows and starts to feel like a real abstraction.

---

## Introduce Local Extension

Create a subclass or wrapper to add methods the original class does not have.

**Use when**:

- Several foreign methods are needed.
- The wrapper captures a meaningful concept (test helpers, formatting helpers).

**Avoid when**:

- The server is not stable across versions and wrappers become a maintenance burden.
- A small utility function would do.

---

## Discipline

Move refactors redistribute responsibility. Before moving:

- Verify the destination class is the **most natural** owner, not the loudest one.
- List the affected call sites and tests.
- Move in one slice — one field, one method — and verify behavior before continuing.
- A move that increases the file count without clarifying ownership is not a real improvement.

---

## Verification strategy

- Targeted unit tests for the moved method or field.
- Integration tests for any consumer whose path changed.
- Type checks or schema checks when the move crosses a module boundary.
