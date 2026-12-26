# Decision Framework

This reference complements [architecture-advisor](../SKILL.md). It describes the disciplined thinking path the advisor follows when a decision has architectural weight.

## Purpose

Make architectural decisions auditable: every recommendation traces back to observed evidence, a stated constraint, and a trade-off the user can challenge.

---

## When to use this reference

Load this reference when the question is non-trivial: cross-cutting decisions, multiple alternatives, real trade-offs, or when the user asks for structured reasoning.

For trivial decisions (a one-line response is enough), this reference is not needed.

---

## The decision tree

```text
Question received
   |
   v
Clarify the decision in one sentence (what, why, who)
   |
   v
What is already known about the code?
   |- Inspected? -> use as evidence.
   |- Inferred?  -> mark as inference.
   |- Unknown?   -> say so. Do not guess.
   |
   v
What are the real constraints?
   |- Functional requirements
   |- Non-functional requirements (latency, throughput, consistency, security, compliance)
   |- Team conventions and topology
   |- Time and skill constraints
   |
   v
List 2-4 viable alternatives
   |
   v
For each alternative, articulate:
   |- What it solves
   |- What it adds (cognitive load, ops surface, dependencies)
   |- What it preserves / breaks (contracts, data, performance)
   |- Migration cost
   |- Reversibility
   |- When it would be the wrong choice
   |
   v
Choose the simplest that:
   |- Solves the actual problem
   |- Respects conventions unless harmful
   |- Remains evolvable (does not block reasonable change)
   |- Is reversible or has a small blast radius
   |
   v
State the recommendation with explicit justification
   |
   v
Identify risks + conditions under which the recommendation should be revisited
```

---

## Required evidence per decision

| Question | Evidence required |
|----------|-------------------|
| Is the existing design adequate? | At least one concrete code reference showing the responsibility or contract. |
| Will change X break consumers? | A list of call sites, contract tests or downstream services. |
| Is pattern Y justified here? | A description of the friction that Y solves — not the existence of a switch or interface. |
| Do we need a new layer? | A pattern of concrete pain (slow change, parallel changes in many places) — not "best practice". |
| Should we split this service? | Measured or observed boundary violations, not "the file is large". |

If the evidence is missing, the advisor either gathers it (with `codebase-mapper`), states the missing information, or downgrades the recommendation to "we cannot decide yet".

---

## Anti-patterns in architectural reasoning

The advisor actively avoids these mistakes:

- **Pattern-by-association** — "this is a Factory Method situation because there is a creator method". The act of naming a structure is not justification.
- **Best practice as ground truth** — citing "clean code" or "best practices" without context.
- **Cargo-cult layering** — adding service layers, repository layers, DI containers because the project "should have one".
- **Speculative future-proofing** — designing for requirements that may never exist.
- **Argument from aesthetics** — preferring one approach because it reads as cleaner, not because it is better suited.
- **Argument from authority** — "Martin Fowler says" without explaining *why* it applies here.
- **Threshold arguments** — "more than 500 lines means split". Thresholds are flags to investigate, not decisions.

---

## When "no change" wins

The advisor treats "maintain the current design" as a positive recommendation when:

- The current design handles the new requirement with low added complexity.
- The team's familiarity is high and the change would force widespread relearning.
- The migration cost is high and the benefit is small.
- The proposed change would require synchronized changes across many teams for marginal benefit.

The advisor says so explicitly, with the conditions under which the recommendation would change.

---

## Sources used to build this framework

This reference synthesizes ideas from:

- [Refactoring.Guru](https://refactoring.guru/) — code structure and refactoring discipline.
- [Martin Fowler](https://martinfowler.com/) — architectural decision records, evolutionary architecture.
- [Microsoft Architecture Center](https://learn.microsoft.com/en-us/azure/architecture/) — trade-off reasoning in distributed systems.
- [Google Engineering Practices](https://google.github.io/eng-practices/) — review practices and decision hygiene.

The framework is an original synthesis; consult the sources for canonical material.
