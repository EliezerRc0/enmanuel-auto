# Dispensables

This reference complements [code-quality-auditor](../SKILL.md). Dispensables are code that does not earn its place. Each is a real signal only when the cost (readability, complexity, confusion) exceeds the benefit.

Source of catalog: [Refactoring.Guru — Code Smells / Dispensables](https://refactoring.guru/refactoring/smells).

---

## Comments that Restate the Code

Comments like `// increment i` over `i++`, or method docs that only paraphrase the signature.

**Not automatically a problem when**:

- The comment explains *why*, not *what*.
- The comment points to an external constraint or non-obvious decision.
- The comment captures an invariant, a contract or a known limitation.

**Verify before reporting**:

- The comment restates what the code does, in the same level of detail.
- The comment is stale (the code changed; the comment did not).
- The comment explains trivial mechanics rather than non-obvious intent.

**Approach if confirmed**:

- Delete the comment.
- Replace with a comment that explains *why*, if anything non-obvious remains.
- Extract the operation into a well-named method if reading the comment is the only way to understand the code.

---

## Duplicate Code

Identical or near-identical sequences in two places.

**Not automatically a problem when**:

- The two pieces diverge intentionally (one is the public version, one is internal; one is hot path, one is cold).
- The duplication is short, stable and has different reasons to change.
- Extracting would force a parameter object or coupling that the duplication avoided.

**Verify before reporting**:

- The duplicated logic is non-trivial (more than a one-liner).
- Changes to one place tend to require changes to the other.
- The two sequences have the same underlying intent.

**Approach if confirmed**:

- [Refactoring: Extract Method](../../refactoring-advisor/references/refactoring-composing-methods.md) for the shared logic.
- [Refactoring: Pull Up Method](../../refactoring-advisor/references/refactoring-dealing-with-generalization.md) for shared subclass logic.
- [Refactoring: Form Template Method](../../refactoring-advisor/references/refactoring-dealing-with-generalization.md) when the shared logic has variable steps.

---

## Lazy Class

A class that earns nothing — too small to justify its existence.

**Verify before reporting**:

- The class has few methods and few fields.
- It exists for historical reasons or as a placeholder for "future expansion".
- Collapsing it does not hurt readability.

**Approach if confirmed**:

- [Refactoring: Inline Class](../../refactoring-advisor/references/refactoring-moving-features.md).
- [Refactoring: Collapse Hierarchy](../../refactoring-advisor/references/refactoring-dealing-with-generalization.md) when the laziness is across a hierarchy.

---

## Data Class

A class with fields and trivial accessors but no behavior.

**Not automatically a problem when**:

- The class represents a pure data structure (DTO, value object, record).
- The class is part of a public API that requires shape stability.

**Verify before reporting**:

- Methods across the codebase manipulate the fields directly, indicating business logic lives outside the class.
- The class is the de-facto owner of the data with poor encapsulation.

**Approach if confirmed**:

- Move methods that manipulate the data into the class.
- Encapsulate fields when invariants exist.
- For pure DTOs, do not invent behavior to justify the class.

---

## Dead Code

Unreferenced variables, parameters, methods, classes or unreachable branches.

**Verify before reporting**:

- The code is genuinely unreachable or unused.
- Public API contracts do not require keeping it.

**Approach if confirmed**:

- Delete it. If part of a public API, deprecate first.

Public API removal is a separate decision from dead code — coordinate with version policy.

---

## Speculative Generality

Hooks, parameters or abstractions created for hypothetical future needs.

**Verify before reporting**:

- The abstraction has no current consumer.
- The code path the abstraction would enable does not exist.

**Approach if confirmed**:

- [Refactoring: Collapse Hierarchy](../../refactoring-advisor/references/refactoring-dealing-with-generalization.md).
- [Refactoring: Inline Class](../../refactoring-advisor/references/refactoring-moving-features.md).
- [Refactoring: Remove Parameter](../../refactoring-advisor/references/refactoring-simplifying-method-calls.md).

YAGNI: build what you need; remove what you don't.

---

## Auditor discipline

Dispensables are the smell category most prone to false positives. The auditor:

- Confirms the cost is real, not aesthetic.
- Distinguishes between "I would write this differently" and "this objectively slows the team down".
- Reports only when the cost is observable.

The auditor does not invent dead code. Tools (linters, dead code detectors, type checkers) can be referenced when available.
