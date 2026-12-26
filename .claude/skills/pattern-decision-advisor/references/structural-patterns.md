# Structural Patterns

This reference complements [pattern-decision-advisor](../SKILL.md). Each pattern is described with: problem, when it applies, when it does not, minimum implementation, trade-offs, reconsider conditions.

Source: [Refactoring.Guru — Structural Patterns](https://refactoring.guru/design-patterns/structural-patterns).

---

## Adapter

**Problem**: two interfaces do not match. The code wants to use an existing class through a different interface.

**Applies when**:

- A third-party library or legacy class has a different shape than what the rest of the code uses.
- The mismatch is small and contained (one or two method renames, signature adjustments).
- Multiple integrations share the same shape and benefit from a uniform internal API.

**Does not apply when**:

- The mismatch is large and the simpler approach is to wrap the third party in our domain model from the start.
- The third-party interface keeps changing; an adapter just shifts the churn.

**Minimum implementation**: a small class that wraps the third-party object and translates the interface.

**Trade-offs**:

- Buys isolation from a vendor-specific API.
- Costs one extra class per wrapped interface.

**Reconsider if**: the third party becomes unsupported and the project rewrites the adapter for trivial forwarding.

---

## Bridge

**Problem**: an abstraction must vary independently of its implementation.

**Applies when**:

- There is a stable abstraction with multiple possible implementations.
- The implementations need to be swappable at runtime.

**Does not apply when**:

- There is one implementation and no sign of more.
- The variation is in the data, not the operation.

**Trade-offs**:

- Buys independence between abstraction and implementation.
- Costs indirection and more files.

**Reconsider if**: the implementations are actually very different and the abstraction becomes artificial.

---

## Composite

**Problem**: the code must treat individual objects and compositions of objects uniformly.

**Applies when**:

- A core abstraction has an inherent tree/group structure (UI tree, organization chart, file system).
- Clients must apply the same operation across leaves and groups.

**Does not apply when**:

- The structure is not really a tree.
- The operations differ significantly between leaves and groups.

**Trade-offs**:

- Buys uniform handling and simple client code.
- Costs an interface that fits both leaves and composites, sometimes awkwardly.

**Reconsider if**: the tree shape changes often and operations depend on the depth or position.

---

## Decorator

**Problem**: behavior must be added to individual objects dynamically without affecting other instances.

**Applies when**:

- Behavior is genuinely additive (logging, retry, caching, metrics) and applies to multiple targets.
- Behavior can be composed through layers.

**Does not apply when**:

- The behavior belongs inside the object itself.
- The number of decoration layers is large and the configuration becomes hard to read.

**Minimum implementation**: a class implementing the same interface, wrapping the target, and forwarding or augmenting calls.

**Trade-offs**:

- Buys flexible composition of behavior.
- Costs many small objects when overused.

**Reconsider if**: the same decorator is applied to nearly everything — at that point a base class with a behavior flag may be simpler.

---

## Facade

**Problem**: the code must work with many classes in a subsystem and the entry point is awkward.

**Applies when**:

- A subsystem has multiple moving parts and a single, simplified entry helps.
- The subsystem's boundary is stable.

**Does not apply when**:

- The simplified entry becomes its own source of confusion (feature envy, middle man).
- The subsystem is small and direct calls suffice.

**Trade-offs**:

- Buys a clearer call site and a documented boundary.
- Costs a layer that may grow over time.

**Reconsider if**: the facade starts carrying business logic — at that point it is becoming a service or application layer and should be re-evaluated.

---

## Flyweight

**Problem**: many similar objects consume too much memory; the differences between them can be externalized.

**Applies when**:

- The application has many instances of a class with shared intrinsic state.
- Memory or storage is the measured bottleneck.

**Does not apply when**:

- The class has few instances.
- The bottleneck is elsewhere.

**Trade-offs**:

- Buys significant memory reduction.
- Costs code complexity around intrinsic vs extrinsic state.

**Reconsider if**: the cheap instances are no longer cheap because the shared state grows.

---

## Proxy

**Problem**: a placeholder must intercept access to an object (lazy creation, access control, caching, remote access, etc.).

**Applies when**:

- The interception has a real purpose (lazy load, security, audit, network).
- The wrapped object's interface is stable.

**Does not apply when**:

- The purpose is best served by introducing a small method on the consumer.
- The proxy becomes a god object (caching, auth, retry, logging, etc., all in one).

**Minimum implementation**: a class implementing the same interface, forwarding calls, possibly augmenting.

**Trade-offs**:

- Buys interception without changing the consumer.
- Costs another class and subtle behavior differences (e.g. identity).

**Reconsider if**: the proxy carries multiple responsibilities and the consumer cares about them differently — split them into focused proxies or move the logic into the consumer.

---

## Pattern Decision Gate reminder

For every structural pattern proposal, the advisor asks:

1. Is the problem **concrete** and **confirmed**?
2. Is the simpler alternative (direct call, small wrapper function, a domain method) genuinely insufficient?
3. Does the pattern deliver a measurable improvement?
4. Does the benefit outweigh the added indirection and concepts?
5. Does it fit the project's conventions and architecture?

If any answer is "no", the simpler solution wins.

---

## Anti-pattern table

| Symptom in the code | Tempting pattern | Likely correct response |
|----------------------|------------------|--------------------------|
| Different method names on two similar libraries | Adapter | Adapter when vendor lock matters; otherwise wrap at the call site. |
| Many objects of a similar class consuming memory | Flyweight | Profile first; Flyweight is rarely the answer at modest scale. |
| Behavior must be added at runtime | Decorator | Confirm the behavior is genuinely cross-cutting; otherwise include it in the class. |
| Subsystem calls are scattered and verbose | Facade | Facade if the subsystem is shared; otherwise call directly. |
| Object should be created on demand | Proxy | Lazy initialization in the consumer or factory, not always a Proxy. |

---

## Sources used to build this reference

- [Refactoring.Guru — Structural Patterns](https://refactoring.guru/design-patterns/structural-patterns).
- [Patterns.dev](https://www.patterns.dev/) — practical application in JavaScript / TypeScript.
- [Microsoft Architecture Center](https://learn.microsoft.com/en-us/azure/architecture/) — facade and gateway patterns at the service boundary.

This is an original synthesis.
