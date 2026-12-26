# Creational Patterns

This reference complements [pattern-decision-advisor](../SKILL.md). Each pattern is described with: problem, when it applies, when it does not, minimum implementation, trade-offs, reconsider conditions.

Source: [Refactoring.Guru — Creational Patterns](https://refactoring.guru/design-patterns/creational-patterns).

---

## Factory Method

**Problem**: a class cannot know which subclass to instantiate because the choice depends on information available only in the caller or runtime.

**Applies when**:

- The base class genuinely defers construction to subclasses.
- Multiple sibling types share a base interface or abstract class.
- The construction logic is non-trivial and varies meaningfully across types.

**Does not apply when**:

- There is only one product and the type is fixed.
- A `switch` on a small enum is clearer and stable.
- The construction is trivial enough that direct instantiation reads fine.

**Minimum implementation**: a class with a factory method returning one of several concrete products.

**Trade-offs**:

- Buys extensibility (add a product, add a factory).
- Costs one extra level of indirection.

**Reconsider if**: products stop sharing a base, or new variants arrive weekly — at which point a configuration table or plugin system may serve better.

---

## Abstract Factory

**Problem**: the code needs to create families of related objects without binding to their concrete classes.

**Applies when**:

- Multiple variants of a family exist (e.g. light theme vs dark theme; production storage vs test storage).
- The code must use only the interfaces of the family.

**Does not apply when**:

- Only one variant is needed.
- The family is small and unlikely to grow.

**Minimum implementation**: an interface per product, a factory per family, and a selector.

**Trade-offs**:

- Buys family consistency and interchangeability.
- Costs substantial structure for small cases.

**Reconsider if**: the family is not a stable concept or only one family is ever used.

---

## Builder

**Problem**: constructing a complex object requires many steps or parameters and the construction is meant to read declaratively.

**Applies when**:

- The object has many optional fields and several valid configurations.
- The construction code would otherwise need a long constructor or many `setX` calls.
- The order of steps matters (e.g. validations between steps).

**Does not apply when**:

- The object has few fields and a single configuration.
- Construction is straightforward.

**Trade-offs**:

- Buys readable construction and stable defaults.
- Costs an extra class and method calls.

**Reconsider if**: validations and required fields disappear; the builder becomes a thin setter.

---

## Prototype

**Problem**: creating an instance is expensive or complex, but a similar instance already exists.

**Applies when**:

- Cloning is cheaper than reconstruction.
- The base instance is the natural template.

**Does not apply when**:

- Reconstruction is cheap.
- Cloning is non-trivial because of private state or identity requirements.

**Trade-offs**:

- Buys cheap creation from existing instances.
- Costs complexity around deep vs shallow copy.

**Reconsider if**: the cloned instance mutates in ways that would leak into other copies.

---

## Singleton

**Problem**: a class should have exactly one instance.

**Applies when**:

- True single-instance invariant is required (hardware access, system-wide config, thread pool).
- Construction is expensive and the instance has no per-call context.

**Does not apply when**:

- "Single instance" means "we want one globally accessible thing". A module-level constant or a passed-in dependency is usually clearer.
- The class has mutable per-call state (shared mutable singletons are a frequent cause of bugs).

**Minimum implementation**: a private constructor and a static accessor.

**Trade-offs**:

- Buys single instance guarantee.
- Costs hidden global state and testability friction.

**Reconsider if**: dependency injection, configuration passed from outside, or per-context instances become important. Singleton is one of the most overused patterns; the simpler alternative (module-level value, DI parameter) usually wins.

---

## Pattern Decision Gate reminder

For every pattern proposal, the advisor asks:

1. Is the problem **concrete** and **confirmed**?
2. Is the simpler alternative (direct instantiation, switch, parameter, module-level value) genuinely insufficient?
3. Does the pattern deliver a measurable improvement?
4. Does the benefit outweigh the added indirection and concepts?
5. Does it fit the project's conventions and architecture?

If any answer is "no", the simpler solution wins.

---

## Anti-pattern table

| Symptom in the code | Tempting pattern | Likely correct response |
|----------------------|------------------|--------------------------|
| A switch on a small enum of constructors | Factory Method | Direct construction with named constants; switch only if it covers all relevant types. |
| A class with global mutable state | Singleton | Module-level constant or DI parameter. |
| An object with 12 optional fields | Builder | Direct construction where most fields have defaults; Builder only when the configuration is genuinely complex. |
| An expensive service we want to reuse | Singleton | Pass the service through constructors; let the composition root own the lifetime. |

---

## Sources used to build this reference

- [Refactoring.Guru — Creational Patterns](https://refactoring.guru/design-patterns/creational-patterns).
- [Patterns.dev](https://www.patterns.dev/) — practical application in JavaScript / TypeScript.
- [Martin Fowler](https://martinfowler.com/) — Inversion of Control, dependency injection.

This is an original synthesis.
