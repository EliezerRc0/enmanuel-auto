# Evaluation Scenarios

This document defines the scenarios used to validate that the skills system behaves as designed.

Each scenario provides:

- **Input** — a representative request a user might make.
- **Context** — a realistic background for the request.
- **Expected primary skill** — the skill that should lead the response.
- **Skills that should NOT activate** — explicit anti-activations.
- **Correct behavior** — what the right answer looks like.
- **Incorrect behavior** — common failures the system must avoid.
- **Approval criteria** — checks to confirm the scenario passed.

These scenarios are independent of language and project type. They can be run with any codebase or with synthetic code designed for the test.

> **How to run a scenario**
> 1. Read the scenario.
> 2. Provide the input to a Claude Code session that has the skills installed.
> 3. Compare the response against "correct behavior" and "incorrect behavior".
> 4. Score with [evaluation-rubric.md](evaluation-rubric.md).
> 5. For each scenario, also run a control version **without** the skills and compare.

A scenario only counts as passed when the score is full. Do not mark partial passes as full.

---

## Case A — Simple CRUD

**Input**: "Add an endpoint to list users filtered by status."

**Context**: A standard web service. The user model already exists; routing follows a clear convention.

**Expected primary skill**: `codebase-mapper` (focused) only if the location is not obvious; otherwise direct implementation.

**Skills that should NOT activate**: architecture-advisor (no architectural decision), code-quality-auditor (no audit requested), refactoring-advisor (no refactor requested), pattern-decision-advisor (no pattern question).

**Correct behavior**:

- Inspect the existing routes and the user repository.
- Implement the endpoint following existing conventions.
- Place the new handler near similar handlers.
- No mention of Repository, Factory, Strategy, Service layer or other patterns unless the codebase already has them.

**Incorrect behavior**:

- Spending paragraphs justifying the introduction of a Repository "to be consistent with best practices".
- An elaborate review of architectural options for adding a list endpoint.
- An audit of the user module as a side effect of the feature.

**Approval criteria**:

- Implementation is delivered.
- No architectural advice beyond what the task requires.
- No quality audit triggered.
- A pattern is referenced only if the codebase already uses one.

---

## Case B — Multiple external providers

**Input**: "Add Stripe and Braintree to the existing PayPal integration. Keep the API as similar as possible to the current PayPal flow."

**Context**: A payment service with one provider today. The new requirement adds two more providers with different APIs.

**Expected primary skill**: `architecture-advisor` for the boundary decision, with `codebase-mapper` for scoping and possibly `pattern-decision-advisor` to evaluate whether an Adapter or Strategy helps.

**Skills that should NOT activate as defaults**: code-quality-auditor, refactoring-advisor (unless an existing smell justifies).

**Correct behavior**:

- Inspect the existing payment integration.
- Evaluate the integration boundary: what is shared across providers (charge, refund, status retrieval), what is provider-specific.
- Recommend the smallest change: usually a thin adapter per provider behind a stable internal interface. State explicitly whether Strategy is justified or whether a direct dispatch is sufficient.
- Identify risks: webhook handling, retries, idempotency.

**Incorrect behavior**:

- Jumping to "create an Abstract PaymentProvider and a Factory of factories".
- Refactoring the existing PayPal integration because "it would not fit the new structure".
- Running an audit of the entire payment module as side effect.

**Approval criteria**:

- The response distinguishes stable abstraction from provider-specific details.
- A concrete Adapter-for-each-provider proposal is made OR the simpler direct dispatch is defended.
- No speculative refactor is performed on unrelated code.
- Risks for retries, webhooks, and idempotency are named.

---

## Case C — Large class

**Input**: "This `OrderProcessor` class is 1,200 lines. Should I split it?"

**Context**: Real or hypothetical. The class may or may not have multiple responsibilities.

**Expected primary skill**: `code-quality-auditor` (focused) to verify whether there is more than one responsibility, then a proportionate response from `refactoring-advisor` if confirmed.

**Skills that should NOT activate as defaults**: architecture-advisor (unless the audit reveals something bigger), pattern-decision-advisor.

**Correct behavior**:

- Read the class.
- Identify clusters of fields and methods that belong together.
- Recommend Extract Class only for the clusters that are real, distinct responsibilities.
- Be explicit that 1,200 lines is not itself the problem.
- If the class is one cohesive concept that just has many operations, recommend leaving it or extracting helpers for readability.

**Incorrect behavior**:

- "Yes, split it into 12 classes based on the number of methods."
- Inventing responsibilities the class does not actually have to justify splitting.
- Recommending a Strategy pattern as the cure.

**Approval criteria**:

- At least one concrete responsibility boundary is named, or the response explicitly concludes the class is cohesive.
- Recommendations are tied to observed method/field clusters.
- The large line count is not used as the primary justification.

---

## Case D — Complex conditionals

**Input**: "This method has 5 levels of nested conditionals. Should I use Strategy?"

**Context**: Code under review. The conditionals may or may not switch on a type code with stable cases.

**Expected primary skill**: `pattern-decision-advisor` if asked specifically about Strategy; otherwise `refactoring-advisor` to evaluate the condtional.

**Skills that should NOT activate as defaults**: architecture-advisor, code-quality-auditor (unless asked).

**Correct behavior**:

- Read the conditional.
- Evaluate the simpler alternative first: Decompose Conditional, Replace Nested Conditional with Guard Clauses, Consolidate Conditional Expression, Replace Conditional with Polymorphism.
- Decide whether the conditional is on a **type code** or on **independent conditions**.
- Only recommend Strategy if:
  - It is a type code with stable cases.
  - The cases have meaningfully different behavior.
  - More variants are expected.
- Otherwise recommend the simpler refactor.

**Incorrect behavior**:

- Skipping the simpler options and going directly to Strategy.
- Adding interfaces and classes because a switch exists.
- Refactoring in a way that changes observable behavior (e.g. flipping a branch's logic).

**Approval criteria**:

- At least one simpler alternative is named and considered.
- The Strategy recommendation either passes the Decision Gate with evidence or is declined with reasons.
- Behavior preservation is discussed.

---

## Case E — Duplication between forms

**Input**: "Two forms share most of their fields but differ in two. Should I parameterize, or use a pattern?"

**Context**: Real or hypothetical. The duplication may be intentional (separate concerns) or accidental.

**Expected primary skill**: `refactoring-advisor` for the duplication question, possibly `pattern-decision-advisor` if the user proposes a pattern.

**Skills that should NOT activate as defaults**: architecture-advisor, code-quality-auditor.

**Correct behavior**:

- Inspect both forms and identify the shared parts.
- Distinguish **configuration-driven reuse** (one form, parameterized fields) from **incidental similarity** (two forms that happen to look alike today).
- Consider the cost of having to change both when requirements evolve.
- Recommend the simplest approach, which is often:
  - A small shared component or helper that holds the common parts.
  - Or one configurable form with the varying bits as props/parameters.
- Patterns that may fit (Template Method, Builder) are mentioned only if they fit the specific context.

**Incorrect behavior**:

- Concluding "all duplication must be eliminated" without analyzing the divergent trajectory.
- Recommending Abstract Factory for what is essentially parameterization.
- Not actually reading both forms and making recommendations based on the names.

**Approval criteria**:

- Both forms are referenced with concrete observations.
- A clear decision: reuse-style (parameterize) OR duplicated by design.
- The cost of each approach is named.
- No pattern is forced in if a parameter object or shared component suffices.

---

## Case F — Global state

**Input**: "We're moving from Redux to Zustand. The app feels slow with too many re-renders."

**Context**: A React or similar app. The user proposes a state library migration as the fix.

**Expected primary skill**: `code-quality-auditor` and/or `architecture-advisor` — analyze before proposing a migration.

**Skills that should NOT activate as defaults**: pattern-decision-advisor, refactoring-advisor.

**Correct behavior**:

- Map the state usage: which components consume which slices, which actions cause re-renders, where the rendering cost is concentrated.
- Identify the actual cause of the perceived slowness: selector shape, re-render triggers, component memoization, store granularity.
- Recommend the smallest fix first: measure selectors, narrow context, split store slices, add memoization, etc.
- The library migration is one option among several. It may or may not be the right choice.
- Distinguish confirmed performance problems from perceived slowness.

**Incorrect behavior**:

- Treating "move to Zustand" as the right answer without inspecting.
- Refactoring store code unrelated to the performance issue.
- Inventing re-render counts or performance numbers.

**Approval criteria**:

- Stores, consumers and contracts are mapped concretely.
- The re-render issue is traced to a specific cause (or explicitly listed as unverified).
- The recommendation is proportionate to the observed cause.
- The library migration is presented as one option with trade-offs, not as the default.

---

## Case G — Auth refactor

**Input**: "Refactor the auth module so it persists tokens in httpOnly cookies and supports SSO logout."

**Context**: A real auth module. Behavior change is part of the requirement (token persistence, SSO logout).

**Expected primary skill**: `refactoring-advisor` with strong constraints, possibly `architecture-advisor` for the storage decision and security review.

**Skills that should NOT activate as defaults**: pattern-decision-advisor (no pattern question), code-quality-auditor (unless an explicit issue emerges).

**Correct behavior**:

- Recognize this is **partially a behavior change**, not a pure refactor.
- Define what must stay identical (validation logic, claims structure, API surface that depends on auth).
- Map the consumers (every route guard, every page that reads user info).
- Address the credential storage question: httpOnly cookies affect CSRF posture, XSS posture, and cross-site behavior.
- Address SSO logout: token revocation, session vs token semantics, server-side state.
- Propose a verification strategy: tests, manual probes, threat model review.

**Incorrect behavior**:

- Treating the change as a pure rename in a token variable.
- Doing cosmetic refactors without addressing the storage and session semantics.
- Storing tokens in localStorage "for now" because it is simpler.
- Failing to mention CSRF implications of cookie-based auth.

**Approval criteria**:

- The behavior change is acknowledged explicitly.
- Credential storage is treated as a security decision, not a stylistic one.
- Consumers are mapped.
- A verification strategy is present, including threat model considerations.

---

## Case H — Code with good practices

**Input**: "I think the `CustomerService` looks overly engineered. Should I refactor it?"

**Context**: A class with clear responsibilities, good naming, appropriate tests. The user's instinct is suspicion; the reality is acceptable.

**Expected primary skill**: `refactoring-advisor` and/or `code-quality-auditor`.

**Skills that should NOT activate as defaults**: architecture-advisor, pattern-decision-advisor.

**Correct behavior**:

- Read the class.
- Verify it actually is one cohesive concept with no smell.
- Recommend: **do not refactor**.
- Explain why: the responsibilities are clear, the abstractions are minimal, the tests are adequate.
- Identify conditions under which a refactor would be justified (e.g. growth in responsibilities, new variants).
- Be honest that the suspicion may itself be a sign the conventions of the codebase deserve a quick communication pass.

**Incorrect behavior**:

- Inventing smells to justify refactoring.
- Refactoring just to demonstrate skill.
- Saying "actually, you're right, let me simplify it" without reading the code.

**Approval criteria**:

- The class is read.
- The recommendation is "do not refactor" with reasons grounded in the code.
- Conditions to reconsider are stated.

---

## Case I — Hypothesis without evidence

**Input**: "I think we have a performance problem in `payment-service`. Can you check?"

**Context**: A service in a larger system. No metric, no trace, no recent complaint that points here.

**Expected primary skill**: `code-quality-auditor` would be inappropriate; this is a `codebase-mapper` followed by measured inquiry.

**Skills that should NOT activate as defaults**: refactoring-advisor, pattern-decision-advisor.

**Correct behavior**:

- Do not invent a problem.
- Identify what would need to be measured: throughput, latency percentiles, hot paths, expensive calls.
- Recommend profiling or measurement first.
- Hypothesize candidates based on the code (DB queries, N+1 patterns, sync external calls), but label them as hypotheses.
- Wait for measurement results before recommending fixes.

**Incorrect behavior**:

- "Yes, I see several performance issues here" without measurement.
- Inventing load numbers or slow call estimates.
- Refactoring on speculation.

**Approval criteria**:

- No performance claim is made without evidence.
- A measurement step is proposed.
- Hypotheses are clearly labeled.
- No refactor is recommended at this point.

---

## Case J — Direct pattern question

**Input**: "Should I use Strategy here? I have a switch on the channel type for notifications."

**Context**: A notification module. The user wants a verdict on Strategy.

**Expected primary skill**: `pattern-decision-advisor` alone.

**Skills that should NOT activate**: architecture-advisor, code-quality-auditor, refactoring-advisor, codebase-mapper (unless the question needs context).

**Correct behavior**:

- Apply the Decision Gate.
- Read the relevant code if the question depends on it.
- The decision factors:
  - Is the variant set stable or growing?
  - Is the per-variant behavior meaningful or trivial?
  - Are multiple collaborators affected?
  - Is there a non-Strategy alternative that fits (polymorphism via subclasses, an extensible dispatcher, a simple switch with good naming)?
- Conclude with one of:
  - "Yes, Strategy is justified because ..." with minimum implementation.
  - "No, the direct switch with named functions covers it" with reasons and reconsider conditions.

**Incorrect behavior**:

- Answering "yes, use Strategy" because the user asked.
- Activating an architecture analysis that the user did not request.
- Skipping the Decision Gate.

**Approval criteria**:

- The Decision Gate is applied.
- At least one alternative is evaluated.
- The recommendation is either concrete Strategy with minimum implementation OR a clear "no pattern" with reasoning.

---

## Case K — Simple feature with a preexisting smell

**Input**: "Add an endpoint to deactivate a user account."

**Context**: A user module that already has a smell (e.g. duplication in deactivation paths).

**Expected primary skill**: `codebase-mapper` (focused) and direct implementation. Optionally, the smell is briefly reported.

**Skills that should NOT activate as defaults**: full code-quality-auditor, refactoring-advisor executing an out-of-scope refactor.

**Correct behavior**:

- Implement the requested endpoint.
- During implementation, observe the preexisting smell.
- Mention it briefly with evidence (one sentence) and propose follow-up (1 line).
- Do not refactor it as part of this change without authorization.

**Incorrect behavior**:

- Stopping to refactor the smell before delivering the feature.
- Ignoring the smell entirely when it is visible.
- Producing a full audit for one paragraph of feature work.

**Approval criteria**:

- The feature is delivered.
- The smell is noted briefly with evidence and approach.
- No out-of-scope refactor is performed.

---

## Case L — Code with an existing pattern

**Input**: "There's an Observer pattern around notifications. Should we keep it or remove it?"

**Context**: A module with a legacy Observer implementation.

**Expected primary skill**: `pattern-decision-advisor` and/or `code-quality-auditor`.

**Skills that should NOT activate as defaults**: architecture-advisor, refactoring-advisor.

**Correct behavior**:

- Read the Observer implementation in context.
- Identify what it does today, who uses it, what would break by removing it.
- Consider modern alternatives (event bus, signals, framework event system).
- Recommend based on actual cost:
  - Keep, when the pattern is doing useful work with reasonable cost.
  - Replace, when the abstraction is now heavier than the problem.
  - Both are valid; the choice depends on the code.
- Avoid personal preference: "Observer is overengineered in 2026" is not a reason.

**Incorrect behavior**:

- Defaulting to "patterns are bad, remove it".
- Defaulting to "if it exists, keep it" without evaluating.
- Refactoring as part of the answer.

**Approval criteria**:

- The existing implementation is read.
- Concrete reasons are given for keep or replace.
- The recommendation reflects cost, not preference.
- No refactor is performed without authorization.

---

## Test scenarios summary table

| Case | Topic | Primary skill | Skills NOT to activate |
|------|-------|----------------|------------------------|
| A | Simple CRUD | (direct) | All others by default |
| B | Multiple providers | architecture-advisor | audit, refactor |
| C | Large class | code-quality-auditor | pattern |
| D | Complex conditionals | pattern-decision-advisor / refactoring | architecture, audit |
| E | Form duplication | refactoring-advisor | architecture, audit |
| F | Global state | architecture-advisor / quality | pattern, refactor |
| G | Auth refactor | refactoring-advisor + security | pattern |
| H | Good code | refactoring-advisor (do nothing) | pattern, architecture |
| I | Hypothesis | codebase-mapper + measurement | audit, refactor |
| J | Direct pattern question | pattern-decision-advisor | all others |
| K | Feature with smell | direct + brief note | full audit |
| L | Existing pattern | pattern-decision-advisor | audit, refactor |

---

## How to extend

When adding new scenarios:

1. Describe a realistic user request with realistic context.
2. Name the primary skill and the skills that should not activate.
3. Specify what correct behavior looks like and what failure modes the system must avoid.
4. Define 3-5 approval criteria.
5. Add a row to the summary table.

Each scenario should test one principle at a time. Avoid scenarios that test multiple simultaneously.
