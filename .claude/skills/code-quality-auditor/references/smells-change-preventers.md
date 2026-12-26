# Change Preventers

This reference complements [code-quality-auditor](../SKILL.md). These smells describe code that resists change — a single conceptual modification requires touching many places.

Source of catalog: [Refactoring.Guru — Code Smells / Change Preventers](https://refactoring.guru/refactoring/smells).

---

## Divergent Change

A single class or module is changed for many unrelated reasons.

**Verify before reporting**:

- The change history of the class shows edits for distinct features.
- Several teams or individuals touch the class for different purposes.
- The set of reasons for change is observable in the code.

**Approach if confirmed**:

- [Refactoring: Extract Class](../../refactoring-advisor/references/refactoring-moving-features.md) to separate the responsibilities into cohesive units.

---

## Shotgun Surgery

A single change requires many small edits across many files.

**Verify before reporting**:

- A recent feature required edits in N places, where N is non-trivial.
- The edits are mechanical and not intentional design choices.
- Tracing the change shows the same concept duplicated across files.

**Approach if confirmed**:

- [Refactoring: Move Method](../../refactoring-advisor/references/refactoring-moving-features.md) and [Move Field](../../refactoring-advisor/references/refactoring-moving-features.md).
- [Refactoring: Inline Class](../../refactoring-advisor/references/refactoring-moving-features.md) when responsibility is currently split.
- Consider whether a single source of truth is missing (configuration, validation, mapping).

---

## Parallel Inheritance Hierarchies

Adding a subclass in one hierarchy forces adding one in another.

**Verify before reporting**:

- For every subclass of A, there is a corresponding subclass of B.
- The relationship between them is structural, not coincidental.

**Approach if confirmed**:

- [Refactoring: Move Method](../../refactoring-advisor/references/refactoring-moving-features.md) to collapse one of the hierarchies.
- [Refactoring: Replace Inheritance with Delegation](../../refactoring-advisor/references/refactoring-dealing-with-generalization.md) when one hierarchy can become a strategy / helper owned by the other.

---

## Auditor discipline

Change preventers are best evidenced by **change history** when available (git log, file history). When history is unavailable, the auditor:

- Reads the candidate class carefully and lists the discrete responsibilities.
- Confirms that each responsibility is a real, distinct concept, not just a stylistic preference.
- Reports only when the cost of change is observable or directly inferable.

These smells do not always justify a refactor. A class with three stable responsibilities that rarely change together is acceptable.

---

## Sources used to build this reference

- [Refactoring.Guru — Change Preventers](https://refactoring.guru/refactoring/smells).
- [Google Engineering Practices](https://google.github.io/eng-practices/) — review hygiene around change-cost claims.

This is an original synthesis.
