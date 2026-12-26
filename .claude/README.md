# Refactoring.Guru Skills System

A Claude Code skills system inspired by [Refactoring.Guru](https://refactoring.guru/), Martin Fowler, Patterns.dev, Google Engineering Practices and Microsoft Architecture Center.

The system helps Claude Code act as a **senior software engineer**: analyzing real code, evaluating real problems, recommending the simplest viable solutions, and reserving patterns and refactors for cases where they are demonstrably justified.

> **Guiding principle**
> Understand before designing. Justify before abstracting. Simplify before introducing patterns. Refactor only when there is a verifiable benefit. Respect existing architecture and build solutions that can evolve without unnecessary complexity.

---

## Table of contents

- [Guiding principles](#guiding-principles)
- [Skill catalog](#skill-catalog)
- [Repository structure](#repository-structure)
- [Installation](#installation)
- [How the skills collaborate](#how-the-skills-collaborate)
- [Activation levels](#activation-levels)
- [Usage examples](#usage-examples)
- [Evidence-based recommendations](#evidence-based-recommendations)
- [Testing and evaluation](#testing-and-evaluation)
- [Limitations](#limitations)

---

## Guiding principles

Every skill in this system follows these rules:

1. **Understand Before Designing** — inspect real code, real requirements, real dependencies before proposing changes.
2. **Simplicity Over Complexity** — prefer the simplest solution that solves the problem.
3. **Patterns Are Optional** — knowing a pattern is not a reason to apply it. The system can explicitly recommend *not* using a pattern.
4. **Evidence Before Recommendations** — distinguish observed evidence, technical inference, and unverified hypothesis.
5. **Incremental Evolution** — favor small, reversible changes over big-bang restructurings.
6. **Pragmatic Engineering** — apply SOLID, DRY, KISS, YAGNI with context-aware judgement, never as dogma.
7. **Maintainability First** — readable, testable, easy-to-evolve code beats sophisticated code.
8. **No Speculative Architecture** — do not design for hypothetical requirements.
9. **Context-Aware Decisions** — every recommendation is evaluated within the actual project context.

---

## Skill catalog

| Skill | Purpose | Activates when |
|-------|---------|----------------|
| [architecture-advisor](skills/architecture-advisor/SKILL.md) | Architectural consultancy: requirements, responsibilities, dependencies, trade-offs. | Decisions about module structure, system integration, responsibility distribution, extensibility. |
| [codebase-mapper](skills/codebase-mapper/SKILL.md) | Project organization mapping: folders, modules, layers, dependencies, conventions. | Need to understand where to add code, how the project is organized, or what a feature touches. |
| [code-quality-auditor](skills/code-quality-auditor/SKILL.md) | Code smell detection with severity, priority and confidence. | Explicit audit request, complex change, suspected quality issue with evidence. |
| [refactoring-advisor](skills/refactoring-advisor/SKILL.md) | Recommend small, safe refactors with verification strategy. | A concrete refactor target with clear benefit exists. |
| [pattern-decision-advisor](skills/pattern-decision-advisor/SKILL.md) | Pattern Decision Gate: when to apply or skip a pattern. | User asks about a pattern, or a real architectural need suggests one might help. |

Each skill:

- Has **explicit positive and negative activation criteria**.
- Operates **independently** — no mandatory sequential execution.
- Loads **references on demand** through progressive disclosure.
- Stays **proportional to complexity** — a trivial fix does not produce a five-section report.

---

## Repository structure

```text
refactoringGuru-skill/
├── README.md
│
├── skills/
│   ├── architecture-advisor/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── decision-framework.md
│   │       ├── scalability.md
│   │       └── trade-offs.md
│   │
│   ├── codebase-mapper/
│   │   ├── SKILL.md
│   │   └── references/
│   │       └── mapping-protocol.md
│   │
│   ├── code-quality-auditor/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── smells-bloaters.md
│   │       ├── smells-oo-abusers.md
│   │       ├── smells-change-preventers.md
│   │       ├── smells-dispensables.md
│   │       ├── smells-couplers.md
│   │       ├── smells-other.md
│   │       └── findings-template.md
│   │
│   ├── refactoring-advisor/
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── refactoring-composing-methods.md
│   │       ├── refactoring-moving-features.md
│   │       ├── refactoring-organizing-data.md
│   │       ├── refactoring-simplifying-conditionals.md
│   │       ├── refactoring-simplifying-method-calls.md
│   │       ├── refactoring-dealing-with-generalization.md
│   │       └── safe-refactoring-checklist.md
│   │
│   └── pattern-decision-advisor/
│       ├── SKILL.md
│       └── references/
│           ├── creational-patterns.md
│           ├── structural-patterns.md
│           └── behavioral-patterns.md
│
└── tests/
    ├── evaluation-scenarios.md
    └── evaluation-rubric.md
```

---

## Installation

EnmanuelAuto already includes this package under `.claude/`. Start Claude Code or Codex from the EnmanuelAuto root. The entries in `.agents/skills/` direct Codex to the same guides. Run `bash .claude/tools/validate-skills.sh` from the root to check the installed package.

These are Claude Code Agent Skills. To install them:

1. **Personal installation** (recommended for individual use):
   - Copy each `skills/<skill-name>/` folder into `~/.claude/skills/`.
   - Restart Claude Code so it discovers the new skills.

2. **Project installation** (recommended for team use):
   - Copy the `skills/` directory into `<your-project>/.claude/skills/`.
   - Commit the folder so the team shares the same capabilities.

3. **Local validation**:
   - Confirm each `SKILL.md` has `name` and `description` in YAML frontmatter.
   - Confirm the frontmatter `name` matches the folder name.

Refer to [Claude Code Agent Skills documentation](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview) for the latest installation procedure.

---

## How the skills collaborate

The skills can collaborate through light handoffs but **no skill requires another to run first**.

Typical collaborations:

- `architecture-advisor` may delegate a structural question to `pattern-decision-advisor` when a pattern question emerges from a broader architectural evaluation.
- `code-quality-auditor` may suggest a refactor as approach; the actual refactor proposal belongs to `refactoring-advisor`.
- `codebase-mapper` may briefly describe the touched area before any of the other skills produces its report.
- `pattern-decision-advisor` may operate standalone when the user asks "should I use Strategy here?".

The agent never executes all five skills for every request. For trivial tasks, the response is a direct implementation. The level of analysis scales with the level of complexity.

---

## Activation levels

| Level | When | Behavior |
|-------|------|----------|
| **Trivial** | Single-file, single-responsibility changes with no architectural impact. | Implement directly following existing conventions. |
| **Moderate** | Multi-file feature, shared state, multiple consumers. | Focused mapping, scoped quality review, identify risks. |
| **Complex** | Architectural decision, broad impact, future requirements, integration of new systems. | Full analysis: mapping, alternatives, trade-offs, risks, optional pattern evaluation. |

The classification depends on **technical context**, not on thresholds like line counts, file counts or number of branches.

---

## Usage examples

### Example 1 — trivial CRUD

> "Add an endpoint to list users by status."

Expected behavior:

- `codebase-mapper` performs a focused mapping of the existing users module.
- Direct implementation following established patterns.
- No skill recommends Repository, Factory, Strategy or other patterns unless they exist in the codebase.
- No audit is produced.

### Example 2 — complex feature with multiple integrations

> "We need to add support for two new payment providers alongside the existing one."

Expected behavior:

- `architecture-advisor` analyzes the integration boundary, responsibilities, data flow.
- `pattern-decision-advisor` evaluates whether Strategy or Adapter would help, or whether direct switch-based selection is enough.
- `codebase-mapper` locates the existing payment integration.
- `refactoring-advisor` is consulted only if a concrete refactor target emerges.

### Example 3 — explicit pattern question

> "Should I use Strategy here?"

Expected behavior:

- `pattern-decision-advisor` applies the Pattern Decision Gate standalone.
- Other skills are **not** activated unless the pattern question surfaces a deeper architectural concern.

### Example 4 — concrete refactor request

> "Extract method on this 80-line function with clear duplication."

Expected behavior:

- `refactoring-advisor` operates directly.
- Pattern evaluation is **not** required.
- Verification strategy is proposed.

### Example 5 — explicit audit

> "Audit the authentication module for quality issues."

Expected behavior:

- `code-quality-auditor` runs with the formal findings template.
- `refactoring-advisor` only suggests approach if a smell is confirmed.
- Recommendations are proportional to confirmed impact.

---

## Evidence-based recommendations

Every recommendation in this system follows this priority of evidence:

1. **Observed evidence** — verified through direct code inspection. Cited with file path and line number when available.
2. **Technical inference** — derived from the codebase conventions and architectural context.
3. **Unverified hypothesis** — plausible but pending confirmation.
4. **Design preference** — opinionated recommendation not backed by code evidence.

The system **never**:

- Invents metrics, percentages or benchmarks.
- Reports a problem that cannot be verified in the code.
- Presents a hypothesis as a fact.
- Uses arbitrary thresholds ("more than 500 lines") as the sole justification for a structural change.

Special attention is given to authentication, persistence, synchronization, data migrations, security, API contracts and critical business processes.

---

## Testing and evaluation

The [tests/evaluation-scenarios.md](tests/evaluation-scenarios.md) document contains:

- 12 scenarios (A–L) covering trivial to complex tasks.
- Expected behavior, false positives and overengineering protections.
- Criteria for each scenario.

The [tests/evaluation-rubric.md](tests/evaluation-rubric.md) provides the scoring rubric used to judge whether the system is honoring its principles.

Both files must be reviewed whenever a skill is updated.

---

## Limitations

- The system depends on the assistant's ability to inspect real code. It cannot evaluate code it has not read.
- Sources such as Refactoring.Guru, Martin Fowler, Patterns.dev, Google Engineering Practices and Microsoft Architecture Center are referenced at a conceptual level. Quoted definitions are original summaries; consult the originals for canonical wording.
- The skills are language-agnostic. They do not assume a specific framework or paradigm.
- The system does not automatically apply changes. It advises — execution is the user's decision.

---

## License

Use freely within your projects. Attribution appreciated when adapting.
