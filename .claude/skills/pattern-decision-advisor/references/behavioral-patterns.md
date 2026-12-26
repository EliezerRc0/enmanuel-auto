# Behavioral Patterns

This reference complements [pattern-decision-advisor](../SKILL.md). Each pattern is described with: problem, when it applies, when it does not, minimum implementation, trade-offs, reconsider conditions.

Source: [Refactoring.Guru — Behavioral Patterns](https://refactoring.guru/design-patterns/behavioral-patterns).

---

## Chain of Responsibility

**Problem**: a request must be passed through a chain of handlers until one handles it.

**Applies when**:

- The set of handlers is genuinely open (added later).
- Order of handlers matters and is part of the policy.
- Multiple handlers may act on the same request (logging + auth + dispatch).

**Does not apply when**:

- The handler set is fixed and small.
- The order is well-defined and a simple `if/else` chain suffices.

**Trade-offs**:

- Buys extensibility in handler order and composition.
- Costs indirection, possible silent drops, and debugging difficulty.

**Reconsider if**: handlers rarely change and a clear conditional chain is more readable.

---

## Command

**Problem**: the code must parameterize operations, queue them, log them, or undo them.

**Applies when**:

- Operations need to be queued, retried, persisted or undone.
- The caller must be decoupled from the receiver.

**Does not apply when**:

- Operations are simple and synchronous.
- No undo, replay or queueing requirement exists.

**Trade-offs**:

- Buys queuing, replay, undo.
- Costs many small classes (one command per operation).

**Reconsider if**: the operation never leaves the synchronous call.

---

## Iterator

**Problem**: the code must traverse a collection without exposing its representation.

**Applies when**:

- The collection has a non-trivial structure or several reasonable traversal orders.
- The language already provides iterators — extend or use them rather than reinvent.

**Does not apply when**:

- A simple `for` loop suffices.
- The traversal is one-off and the structure is plain.

**Trade-offs**:

- Buys a uniform traversal interface.
- Costs complexity that is rarely justified in modern languages.

**Reconsider if**: the iterator becomes the most bespoke abstraction in the codebase.

---

## Mediator

**Problem**: many objects must coordinate in complex ways, and direct references among them produce a dense web.

**Applies when**:

- The interaction graph is genuinely rich and a central coordinator simplifies it.
- The coordination logic is its own concept worth naming.

**Does not apply when**:

- Direct references and small interfaces are sufficient.
- The mediator becomes a god object.

**Trade-offs**:

- Buys decoupling among colleagues.
- Costs concentration of logic and a single point of failure.

**Reconsider if**: the mediator grows beyond a reasonable size — that is a signal to split responsibilities or revisit the design.

---

## Memento

**Problem**: the code must capture and restore an object's state without violating encapsulation.

**Applies when**:

- Undo/redo or rollback is a real requirement.
- The state to save is well-defined.

**Does not apply when**:

- Undo is not part of the requirement.
- Capturing state requires breaking encapsulation in dangerous ways.

**Trade-offs**:

- Buys undo/redo.
- Costs storage of snapshots and bookkeeping.

**Reconsider if**: the requirement fades — drop the scaffolding.

---

## Observer

**Problem**: an object must notify others when its state changes, without knowing who they are.

**Applies when**:

- The publisher genuinely cannot know its subscribers.
- There are multiple subscribers and they evolve independently.

**Does not apply when**:

- The codebase already has a reactivity mechanism (signals, event bus, reactive store).
- The notification list is small, fixed, and known to the publisher.

**Trade-offs**:

- Buys dynamic, decoupled notifications.
- Costs hidden control flow, ordering surprises, and memory if subscribers leak.

**Reconsider if**: listeners leak, ordering matters but is implicit, or debugging becomes too opaque. At that point a simpler event chain or a callback parameter is preferable.

---

## State

**Problem**: an object's behavior depends on its state and the state-specific branches dominate the code.

**Applies when**:

- The state machine is well-defined and stable.
- The state-specific behavior is complex enough that scattering conditionals is hard to read.

**Does not apply when**:

- The states are few, transitions are simple.
- A `switch` is clearer and shorter.

**Trade-offs**:

- Buys a clear state machine and per-state behavior.
- Costs many small classes (one per state).

**Reconsider if**: states rarely change or a parameter with descriptive value is clearer.

---

## Strategy

**Problem**: a class must support multiple algorithms or behaviors and the choice varies.

**Applies when**:

- The algorithms are genuinely different with different trade-offs.
- The choice is determined at runtime, configuration or feature flags.
- Multiple collaborators benefit from being able to swap the algorithm independently.

**Does not apply when**:

- The variants are few and stable enough that a `switch` or a parameter object suffices.
- The "Strategy" would only have one implementation.

**Trade-offs**:

- Buys extensibility and testability (replace strategies with fakes).
- Costs extra files and indirection.

**Reconsider if**: the strategy abstraction stays trivial and only ever has one implementation.

(See `pattern-decision-advisor` SKILL.md anti-pattern section — Strategy is the most overused pattern.)

---

## Template Method

**Problem**: an algorithm's structure is fixed but some steps vary.

**Applies when**:

- Multiple subclasses share an algorithm but differ in specific steps.
- The structure should be enforced by the type system.

**Does not apply when**:

- The algorithm varies significantly between cases (use Strategy or polymorphism on the variant).
- There is only one implementation.

**Trade-offs**:

- Buys enforced structure.
- Costs inheritance coupling — subclasses depend on the parent.

**Reconsider if**: steps vary widely and inheritance becomes a constraint.

---

## Visitor

**Problem**: operations must be performed on elements of a complex object structure without polluting the element classes.

**Applies when**:

- Many distinct operations exist over a stable object structure (e.g. AST traversal).
- The element classes should not know about the operations.

**Does not apply when**:

- Operations are few or change often (each new operation forces a new visitor).
- The element structure is unstable.

**Trade-offs**:

- Buys extension of operations without modifying elements.
- Costs verbosity and a Visitor class per operation.

**Reconsider if**: operations change weekly — at that point Visitor is the wrong abstraction.

---

## Pattern Decision Gate reminder

For every behavioral pattern proposal, the advisor asks:

1. Is the problem **concrete** and **confirmed**?
2. Is the simpler alternative (direct call, switch, function parameter, existing reactivity, callback) genuinely insufficient?
3. Does the pattern deliver a measurable improvement?
4. Does the benefit outweigh the added indirection and concepts?
5. Does it fit the project's conventions and architecture?

If any answer is "no", the simpler solution wins.

---

## Anti-pattern table

| Symptom in the code | Tempting pattern | Likely correct response |
|----------------------|------------------|--------------------------|
| Switch on a small enum of behaviors | Strategy | Direct switch or parameter object. |
| Object reacts to many events | Observer | Existing event system; otherwise a small callback parameter. |
| Object has internal state with branches | State | Use an explicit enum or a discriminated union if the state machine is small. |
| Algorithm with fixed steps but varied details | Template Method | A function with strategy parameters if the inheritance cost is high. |
| Request goes through a long call chain | Chain of Responsibility | An explicit pipeline or function composition. |

---

## Sources used to build this reference

- [Refactoring.Guru — Behavioral Patterns](https://refactoring.guru/design-patterns/behavioral-patterns).
- [Patterns.dev](https://www.patterns.dev/) — patterns applied to JavaScript / TypeScript, React.
- [Martin Fowler](https://martinfowler.com/) — patterns as forces and trade-offs, not laws.

This is an original synthesis.
