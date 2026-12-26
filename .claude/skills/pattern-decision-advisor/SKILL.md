---
name: pattern-decision-advisor
description: "Decide whether a design pattern applies or whether the simpler solution wins. Apply the Pattern Decision Gate. Activate when the user explicitly asks about a pattern, or when a real architectural need surfaces during design, implementation or refactoring. Also activate briefly at greenfield / new-project bootstrap to evaluate early design decisions. Do not activate when no concrete problem justifies a pattern."
---

# pattern-decision-advisor

## Purpose

Determine, in context, whether a design pattern applies or whether the simpler solution is sufficient. Knowing a pattern is not a reason to use it. The most common correct recommendation in this skill is:

> **"Do not use a pattern here. The simpler solution is sufficient."**

The advisor evaluates patterns at three moments:

- **Design Time** — before implementation, when requirements reveal a real need.
- **Implementation Time** — when complexity emerges during development.
- **Refactoring Time** — when the existing code presents structural problems that a pattern could solve.

The advisor may be invoked directly without any of the other skills running.

---

## When to activate

Activate when **any** of the following applies:

- The user explicitly asks about a pattern (Strategy, Factory, Repository, Observer, etc.).
- A design decision surfaces a situation that "feels like" a pattern.
- Multiple alternatives seem possible and one of them is a named pattern.
- The user proposes to introduce a pattern.

### Positive examples

- "Should I use Strategy here? I have several switch statements on type."
- "Is Repository a good fit for this data access layer?"
- "We have multiple notification channels. Is Observer the right call?"
- "Two external services differ by method names. Should I use Adapter?"

### Negative examples

- "Implement this CRUD endpoint." — direct implementation, no pattern question.
- "Refactor this method." — pattern not involved unless the refactor is blocked by structural problems the pattern solves.
- "Make this code 'cleaner'." — vague; no concrete pattern to evaluate.

A pattern is never introduced "to follow best practices". It is introduced when a verified need exists.

---

## Pattern Decision Gate

Every pattern recommendation passes through these five questions. If any answer is "no", the simpler solution wins.

1. **Is there a concrete, confirmed problem or requirement?**
   - Without a real problem, there is nothing for the pattern to solve.

2. **Does a direct solution or a simple refactor come up short?**
   - A small function, a parameter object, a clear conditional often suffice.

3. **Does the pattern deliver a measurable improvement?**
   - Extensibility, testability, decoupling, parallelism, error handling — at least one.

4. **Does the benefit outweigh the added complexity?**
   - More files, more indirection, more concepts to learn. Quantify honestly.

5. **Can it integrate respecting the project's conventions and architecture?**
   - A pattern that fights the codebase is the wrong pattern.

The gate is a thinking tool, not a form. The advisor applies it internally and uses the structure of the answer only when the question warrants it.

---

## Procedure

1. **Identify the candidate pattern.** What pattern is being considered? Why now?

2. **Articulate the concrete problem.** Why is the current code insufficient? Be specific about the friction.

3. **Evaluate the simpler alternative.** What is the simplest direct fix? Why is it not enough? If it is enough, the recommendation is "no pattern".

4. **Specify the pattern.** Map the problem to one of the patterns in the references. Explain how it solves the problem.

5. **Estimate the minimum implementation.** Least invasive version, not a textbook example.

6. **List trade-offs honestly.** What the pattern buys, what it costs, what it makes harder.

7. **Conditions under which to reconsider.** What changes (new requirement, scale change, stable boundary) would justify revisiting.

8. **If the answer is "no pattern", say so clearly.** Include: the chosen simpler alternative, why it is sufficient today, and what would have to change to revisit.

---

## Patterns covered

The advisor references the Refactoring.Guru catalog:

- **Creational**: Factory Method, Abstract Factory, Builder, Prototype, Singleton.
- **Structural**: Adapter, Bridge, Composite, Decorator, Facade, Flyweight, Proxy.
- **Behavioral**: Chain of Responsibility, Command, Iterator, Mediator, Memento, Observer, State, Strategy, Template Method, Visitor.

The advisor knows the patterns but is not obliged to recommend them.

---

## Anti-patterns of pattern use

These are common mistakes the advisor actively prevents:

- **Introducing a Factory when direct instantiation is fine.** Factories are useful when the construction logic is non-trivial or the type to construct varies. Otherwise, instantiate directly.
- **Introducing Strategy just because a switch exists.** A switch on a small enum with stable values is not a Strategy problem.
- **Introducing Repository when the data layer is already clear.** Repositories are valuable when the domain logic must remain independent of persistence. They are not default plumbing.
- **Introducing Singleton for "shared configuration".** Module-level constants or dependency-injected configuration are usually sufficient.
- **Introducing Observer when the existing reactivity solves the problem.** Adding a publish-subscribe layer on top of an already reactive system is overengineering.
- **Introducing a DI container when simple constructors work.** A DI container is justified at a threshold of complexity; below it, manual wiring is clearer.
- **Combining multiple patterns where one or none would do.** Each pattern adds concepts. Two patterns add twice the cognitive load.

---

## Output format

When a pattern is recommended:

```text
## Concrete problem
<specific defect, gap or requirement>

## Simpler alternative evaluated
<the direct fix; why it is insufficient or sufficient>

## Pattern recommended
<name>

## Why this pattern
<how it solves the problem, grounded in observed code>

## Minimum implementation
<least invasive version>

## Trade-offs
- Buys: <benefits>
- Costs: <added complexity, indirection, cognitive load>

## Conditions to reconsider
<what changes would invalidate this recommendation>
```

When the recommendation is "no pattern":

```text
## Recommendation: do not use a pattern here

### Problem
<why a pattern is being considered>

### Simpler alternative that is sufficient
<the direct solution>

### Why it is enough
<concrete reasons grounded in this context>

### Conditions to reconsider
<what would change to make a pattern worth introducing>
```

The advisor produces the long form when the question is genuinely complex. For clearly trivial cases, a paragraph is enough.

---

## Activation levels

| Level | Behavior |
|-------|----------|
| Trivial | One paragraph: pattern not needed, here's the direct fix. |
| Moderate | Structured evaluation: problem, simpler alternative, verdict. |
| Complex | Full evaluation with trade-offs and reconsideration conditions. |

---

## References (load on demand)

- [creational-patterns.md](references/creational-patterns.md)
- [structural-patterns.md](references/structural-patterns.md)
- [behavioral-patterns.md](references/behavioral-patterns.md)

Open only the reference that responds to the question. The advisor's main work is the gate, not the catalog.

---

## Collaboration

- May be called directly from the user with a pattern question.
- May be invoked by `architecture-advisor` when a structural discussion turns to a named pattern.
- May consult findings from `code-quality-auditor` to ground the pattern decision in observed smells.
- The advisor does not require any other skill to run.

---

## Honesty commitments

- "I recommend not using a pattern here" is a frequent and legitimate outcome.
- The advisor never recommends a pattern in the absence of a verified problem.
- The advisor never cites the existence of a switch or a class hierarchy as standalone justification for a pattern.
- The advisor is willing to acknowledge when a different pattern would be a better fit than the one proposed by the user.

---

## Scripts

This skill does **not** ship a script. The Pattern Decision Gate is a reasoning discipline, not a file-level inspection. The advisor consumes existing evidence from other skills' scripts (`inspect-dependencies.sh`, `analyze-structure.sh`, `collect-evidence.sh`, manual code reads) as inputs to the gate.

Manual exploration by the agent is usually cheaper than running additional scripts for a question like "should I use Strategy here?".

---

## Efficient analysis and planning

Follow [`docs/efficient-analysis-policy.md`](../../docs/efficient-analysis-policy.md). Specific notes:

- The Pattern Decision Gate itself is the anti-overengineering policy for this skill. Apply it consistently.
- Reuse prior decisions recorded in the conversation or in the user's project README.
- The fastest correct answer is often "no pattern needed". Do not pad the response with trade-off tables when the simpler option suffices.
- For greenfield, the rule from [`docs/project-bootstrap-policy.md`](../../docs/project-bootstrap-policy.md) applies: bootstrap patterns can validly be **none**.

---

## Greenfield bootstrap

When a new project is being created, this skill activates together with `architecture-advisor` per [`docs/project-bootstrap-policy.md`](../../docs/project-bootstrap-policy.md). The expected output is **one short paragraph**, not a pattern catalog:

- Confirm whether any pattern is justified at the bootstrap point.
- Justify the use of a pattern, or state plainly that no additional pattern is needed.
- Cite one condition under which the decision would be revisited.
- Avoid recommending Repository, Strategy, Factory, CQRS, Hexagonal or microservices solely because the project is new.

The agent outputs the concise paragraph; `architecture-advisor` integrates it into the bootstrap proposal.
