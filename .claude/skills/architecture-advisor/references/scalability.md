# Scalability

This reference complements [architecture-advisor](../SKILL.md). Scalability is multidimensional. Treating it as one number ("the system must scale to N users") collapses distinctions that matter.

---

## Dimensions of scalability

| Dimension | What it asks |
|-----------|--------------|
| **Functional scalability** | Can new features, products or business capabilities be added without disturbing existing ones? |
| **Technical scalability** | Can the system handle growth in load, data, throughput, latency constraints? |
| **Operational scalability** | Can the team operate, deploy, observe, debug and recover the system as it grows? |
| **Organizational scalability** | Can more engineers work in parallel without stepping on each other? |

A change that helps one dimension can hurt another. Splitting a monolith into microservices helps operational and organizational scalability but can hurt functional locality and increase operational surface area.

The advisor must name which dimension is at stake before recommending a change.

---

## The "build for it" trap

Common mistake: designing for a load that has not arrived yet.

Signals that justify discussing scalability now:

- Measured or observed growth approaching a current limit.
- A specific feature that is impossible under the current load profile.
- A contractual SLA that the current architecture cannot meet.
- Cost trends that become unviable at projected growth.

Signals that do **not** justify scalability work today:

- Hypothetical 100x growth "we'll be ready".
- A competitor's architecture described in a conference talk.
- A pattern that "scales better" without a measurable bottleneck.

The advisor distinguishes "we have a problem" from "we imagine a problem".

---

## Scaling tactics (use only when relevant)

| Tactic | When it is the right answer | When it is the wrong answer |
|--------|------------------------------|-----------------------------|
| Vertical scaling (bigger box) | Simple workload, short-term, low operational appetite. | When growth is sustained or workloads are stateful. |
| Horizontal scaling (more boxes) | Stateless workloads, well-bounded data. | Hot rows, single-writer resources, tightly coupled state. |
| Caching | Read-heavy with stable inputs, expensive computations, external calls. | Stale data is unacceptable and invalidation is hard. |
| Asynchronous processing (queues) | Latency-tolerant work, spikes, third-party interactions. | Strong synchronous consistency is required. |
| Read replicas / CQRS | Read-heavy, separate read and write paths, reporting. | Simple workload; the operational cost outweighs the benefit. |
| Sharding | Confirmed hot data exceeding single-node capacity. | Premature; the data layout works today. |
| Service decomposition | Real organizational or operational boundary exists. | Speculative; the team is small and the domain is one. |

Each tactic has a clear trigger. None of them are default.

---

## Scalability questions to ask before recommending

1. **What is the bottleneck?** Compute, I/O, network, database, third-party, contention on a single resource.
2. **What is the actual growth?** Not the worst case, the observed trajectory.
3. **What is the deadline?** Scalability changes are paid for now; they are evaluated against a benefit that arrives over time.
4. **What is the cost of being wrong?** If the limit is far away, the cost of premature optimization may exceed the cost of the eventual fix.
5. **What does the simplest solution buy us?** Sometimes a single caching layer or a queue absorbs the next 12 months.

If the simpler solution buys enough runway at acceptable risk, the advisor recommends it.

---

## Latency, throughput, consistency

These are independent and must be addressed independently.

- **Latency**: time to answer one request. Reduction tactics: caching, async work, smaller payloads, fewer hops.
- **Throughput**: requests per unit time. Reduction tactics: parallelism, batching, queueing.
- **Consistency**: how many copies of the data agree and how fast. Reduction tactics: choosing the right model (eventual, causal, strong) for the requirement, not picking strong consistency by default.

"Tail latency" (p99, p999) often matters more than average. It also surfaces architectural issues (noisy neighbor, GC pauses, lock contention) that average does not.

---

## Organizational scalability

Sometimes the constraint is not technical. Symptoms:

- Many engineers waiting on the same code owner for merges.
- Cross-team coupling that causes coordinated releases.
- Inconsistent conventions between teams owning similar code.

Solutions are organizational first, architectural second: clear ownership, module boundaries, dependency direction. Adding microservices rarely fixes organizational problems on its own.

The advisor names the real constraint.

---

## Sources used to build this reference

- [Microsoft Architecture Center](https://learn.microsoft.com/en-us/azure/architecture/) — scalability pillars in distributed systems.
- [Refactoring.Guru](https://refactoring.guru/) — anti-patterns that limit scalability (Shotgun Surgery, Divergent Change).
- [Martin Fowler](https://martinfowler.com/) — evolutionary architecture, microservices prerequisites.
- [Google Engineering Practices](https://google.github.io/eng-practices/) — review hygiene around scalability claims.

This is an original synthesis. The sources contain more detailed material than this summary.
