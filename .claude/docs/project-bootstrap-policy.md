# Project Bootstrap Policy

This document defines how the skills system activates **when a new project is being created**.

It is an explicit exception to the default rule of "do not activate multiple skills automatically". For greenfield work, the system consults both **`architecture-advisor`** and **`pattern-decision-advisor`** in a *light, consultive* mode before the project structure is locked in.

## Detection of a greenfield project

A request is treated as greenfield when **most** of these signals are present and the user's intent is explicit:

- The user says "create a project", "new project", "from scratch", "bootstrap", "initialize", or equivalent.
- The user describes the first concrete tech choice (language, framework, infrastructure).
- The target workspace is empty, contains only scaffolding files, or holds no established structure.

These signals do **not** count as greenfield by themselves:

- Opening an existing project in a new session.
- Adding a new file, branch, or commit to an existing codebase.
- Reading an existing repo "for the first time".
- Resuming work after a previous interruption.

When in doubt, ask the user before triggering both advisors.

## Behavior on greenfield

The two advisors operate **briefly** together:

1. `architecture-advisor` evaluates confirmed requirements, the chosen stack, an initial organization, components, responsibility boundaries and reasonable growth. It proposes the **minimum viable** structure coherent with the context. When details are missing, it declares assumptions rather than expanding the analysis.
2. `pattern-decision-advisor` evaluates the initial design decisions. It may recommend a pattern when requirements justify one — or conclude *"no additional patterns are needed at this stage"*. Recommending a pattern **is not equivalent to implementing it**.
3. The two perspectives consolidate into **one short proposal**, not two full reports:
   - Recommended structure.
   - Justified decisions.
   - Patterns to use or avoid.
   - How to verify the bootstrap (one or two checks).
4. If the request includes building the application, proceed with creation after the essentials are decided. Do not wait for an extra approval unless changes are sensitive or the user has set explicit constraints.
5. Keep the record of initial decisions **concise**. Do not create extensive documentation.

## What the advisors must not do at bootstrap

- Add Repository, Strategy, Factory, CQRS, Hexagonal, microservices or other layers "because the project is new".
- Optimize for hypothetical scale.
- Lock the project into a pattern before any real requirement demands it.
- Replace the user's intent with a textbook example.

## When to re-trigger

Both advisors run **once** for the project's bootstrap, or for a subsequent foundational decision. They re-trigger when the project encounters:

- A new domain that changes the responsibility layout.
- An integration with confirmed architectural consequences.
- A new requirement that the initial design cannot satisfy.
- A demonstrated limitation (measured, not imagined).

For routine features, commits, sessions, or refactors, **both advisors remain dormant**.

## Mechanism for activation

The system does not assume any host-specific variable names. The currently supported activation paths in priority order:

1. **Skill descriptions.** The `description` of each `SKILL.md` includes the greenfield trigger phrase. Claude Code's skill system uses these descriptions to decide which skills to load for a given prompt. This is the most reliable mechanism because it is local and requires no host configuration.
2. **Project `CLAUDE.md`.** A short section pointing to the two skills. Modifying `CLAUDE.md` requires user permission — the system must not edit it without consent.
3. **Hooks (`SessionStart`, `UserPromptSubmit`).** Could in principle detect greenfield intent and inject a one-line prompt. Implementation depends on the host's hook API. Until that API is verified locally, the system **does not** install hooks.

The most reliable setup today is **(1)** plus, when the user agrees, **(2)**.

If the host does not support hooks or the project does not have a `CLAUDE.md`, the user is expected to invoke the skills explicitly by name when they want them.

## What is documented here

The system documentation states:

- Greenfield triggers a brief advisory note, **not** a long audit.
- The recommendation can validly be *"no additional patterns are needed"*.
- The decision is recorded concisely. It is not duplicated across multiple files unless the user requests it.

## Decision record template

When the user wants a brief written trace of the bootstrap decision:

```text
## Bootstrap decision (date, project)

- Stack: ...
- Project structure: ...
- Responsibilities: ...
- Patterns used: ... (or "none additional")
- Patterns explicitly avoided and why: ...
- Verification: ...
```

This file is created **only if the user asks** for a written record. Otherwise the decision is held in the conversation.

## Limits

- The bootstrap advisors cannot see beyond the user's confirmed requirements. If requirements are thin, they state assumptions and proceed with the lightest viable structure.
- The advisors do not own the project. They advise and exit.

## See also

- `script-contracts.md` — invariants for the analysis scripts.
- `efficient-analysis-policy.md` — how the system handles exploration and planning.
- [`skills/architecture-advisor/SKILL.md`](../skills/architecture-advisor/SKILL.md) and [`skills/pattern-decision-advisor/SKILL.md`](../skills/pattern-decision-advisor/SKILL.md) for the activation criteria, including the greenfield trigger phrase.
