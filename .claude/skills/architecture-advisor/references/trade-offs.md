# Trade-offs

This reference complements [architecture-advisor](../SKILL.md). Most architectural debates are misframed as "which option is best" when they are really "which trade-off fits this context".

The advisor makes trade-offs **explicit**, names the **costs**, and identifies the **conditions under which the choice should be reconsidered**.

---

## How to read a trade-off

A trade-off has four parts:

1. **What you gain** — concrete benefit in this context.
2. **What you pay** — concrete cost: complexity, operational surface, team learning curve, performance, etc.
3. **What you commit to** — anything that becomes hard to undo (data shape, contract, deployment topology).
4. **What you defer** — what becomes possible only with later investment.

A recommendation is honest only if all four are stated.

---

## Common architectural trade-offs

### Simplicity vs flexibility

- **Gain with flexibility**: ability to swap components, adapt to new requirements.
- **Cost**: more abstractions, indirection, cognitive load.
- **Commit to**: dependency direction, extension points, more interfaces.
- **Use when**: real variability is confirmed, multiple consumers evolve independently.
- **Avoid when**: the variability is hypothetical, single consumer, slow change cadence.

### Consistency vs availability

- **Gain with availability**: system stays responsive under partition or load.
- **Cost**: data may diverge; reconciliation needed.
- **Commit to**: an explicit consistency model with documented guarantees.
- **Use when**: partition tolerance is required (most distributed systems), or when the user pain of unavailability exceeds the user pain of divergence.
- **Avoid when**: business-critical data requires strong consistency and the consequences of divergence are severe.

### Build vs buy

- **Gain with build**: full control, no external dependency, tailored fit.
- **Cost**: build, maintain, secure, observe, on-call.
- **Commit to**: ongoing engineering time forever, not just initial delivery.
- **Use when**: the capability is core, off-the-shelf solutions cannot satisfy the requirement, and the team can sustain ownership.
- **Avoid when**: it is supporting capability, requirements are common, or maintenance appetite is low.

### Monolith vs services

- **Gain with services**: independent deploy, organizational scale, blast-radius isolation.
- **Cost**: distributed systems problems (network, consistency, observability, debugging), operational surface, team overhead.
- **Commit to**: deployment topology, contract versioning, tracing and logging discipline.
- **Use when**: there is a real organizational or operational boundary; the team can sustain the operational cost.
- **Avoid when**: the team is small, the domain is one, or "we want to be cloud-native" is the only argument.

### Synchronous vs asynchronous

- **Gain with async**: decoupling, smoothing spikes, latency tolerance, parallelism.
- **Cost**: eventual consistency, operational complexity, debugging across boundaries, message ordering concerns.
- **Commit to**: an outbox, idempotent consumers, observability for queues.
- **Use when**: the work is latency-tolerant, third-party I/O is involved, or independent scaling is required.
- **Avoid when**: synchronous consistency is required or the throughput is low enough that the complexity is unjustified.

### Stateless vs stateful

- **Gain with stateless**: trivial horizontal scale, simple deployments, fewer failure modes.
- **Cost**: state must live elsewhere; reads may need an extra hop; session affinity becomes a problem.
- **Use when**: statelessness is achievable at acceptable cost.
- **Avoid when**: state is the core asset (e.g. aggregation, indexing) and externalizing it adds more cost than it removes.

### Eager vs lazy

- **Gain with eager**: predictable latency, simpler control flow.
- **Cost**: work paid for that may not be needed; potentially wasted resources.
- **Use when**: the work is small, the latency matters, or the work is required eventually.
- **Avoid when**: the work is expensive, optional, or rare.

### Schema strictness vs flexibility

- **Gain with strictness**: caught errors, documented contracts, tooling support.
- **Cost**: versioning friction, migration overhead.
- **Use when**: contracts have many consumers, mistakes are costly, long-lived.
- **Avoid when**: the data is short-lived, internal, and the versioning cost outweighs the safety gain.

### Centralized vs federated

- **Gain with centralization**: consistency, single source of truth, easier policy.
- **Cost**: bottleneck, single point of failure, governance overhead.
- **Use when**: the artifact is small, consensus matters, and the operational cost is acceptable.
- **Avoid when**: the artifact is large, the autonomy need is high, or the centralized governance becomes a hurdle.

---

## How to surface the trade-off to the user

```text
Given your context (...), the main tension is between X and Y:

- Option A: gains <what>, pays <what>, commits to <what>.
- Option B: gains <what>, pays <what>, commits to <what>.

My recommendation is A because <context-specific reason>.
The recommendation would change if <condition>.
```

This format makes the trade-off auditable. The user can challenge any part.

---

## Mistakes the advisor avoids

- **Hidden trade-offs** — choosing an option without naming what it costs.
- **False certainty** — claiming a recommendation is "objectively" best.
- **Generic pros and cons** — pros and cons not specific to the user's code, team and constraints.
- **Refusing to commit** — listing alternatives without recommending. The advisor commits, with conditions to reconsider.
- **Hiding reversibility cost** — some choices are cheap to reverse; others commit the project for years.

---

## Sources used to build this reference

- [Microsoft Architecture Center](https://learn.microsoft.com/en-us/azure/architecture/) — trade-off analysis in distributed systems.
- [Martin Fowler](https://martinfowler.com/) — *Patterns of Enterprise Application Architecture*, evolutionary design.
- [Refactoring.Guru](https://refactoring.guru/) — anti-patterns that signal hidden trade-offs.
- [Google Engineering Practices](https://google.github.io/eng-practices/) — review hygiene around architectural claims.

This is an original synthesis.
