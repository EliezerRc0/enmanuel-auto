# Mapping Protocol

This reference complements [codebase-mapper](../SKILL.md). It documents the discipline for producing an accurate, useful map of a project.

---

## Purpose

Avoid the most common mapping failures:

- Concluding based on filenames alone.
- Producing a sprawling map when the question is focused.
- Producing a tiny map when the question is structural.
- Confusing observation with inference.
- Claiming to have inspected code that was not read.

A good map distinguishes what was **read**, what was **inferred**, and what was **not inspected**.

---

## Three layers of mapping

### Layer 1 — Survey

Goal: identify what exists and where.

- Top-level folders with their observed role.
- Top-level config files (build, package, manifest, etc.).
- Entry points (main, server bootstrap, route registration).
- Documented conventions (README, contributing guide, style guide).

Output: a directory tree with annotations, with explicit notes where the role is inferred.

### Layer 2 — Boundaries

Goal: identify which code can affect which other code.

- Module / package boundaries.
- Layer boundaries (UI, app, domain, data, infra).
- Public vs internal interfaces.
- Cross-cutting concerns: config, logging, error handling, auth.
- External integrations and their boundaries (third-party SDKs, message brokers, databases).

Output: a relationship map with concrete examples (e.g. "controller X calls service Y via interface Z").

### Layer 3 — Conventions

Goal: identify the patterns the codebase expects.

- Naming conventions.
- Error handling patterns (exceptions? result types? error callbacks?).
- Response shapes (envelope vs raw?).
- Test style (unit, integration, e2e).
- Logging and tracing conventions.
- Configuration loading pattern.
- Code style that affects structure (e.g. dependency injection style, async style).

Output: a short list of "this codebase does X this way", each backed by a concrete example.

---

## Discipline rules

### Rule 1 — Observation vs inference

Every claim in the map is labeled:

- **Observed** — verified by reading code. Cite the path and (when relevant) line number.
- **Inferred** — derived from observed evidence plus reasoning. State the basis.
- **Unknown** — out of scope of this map, or not inspected.

A map with fewer claims but better labels is more useful than one with many claims and weak labels.

### Rule 2 — Filenames are not responsibility

A file named `controller.ts` is not automatically "the controller". The mapper inspects the file to confirm what it actually does.

### Rule 3 — Stop when the answer is sufficient

A focused question does not require a full project scan. The mapper stops expanding the graph when:

- Components are clearly outside the question.
- The relationships become repetitive and add no new signal.
- Inspection starts requiring deep reads that are not justified by the user's need.

### Rule 4 — Concrete recommendations

When the user asks "where do I add X", the map ends with a concrete suggestion:

- Folder.
- File name following the codebase convention.
- Existing module that solves something similar (template to follow).

A vague "probably somewhere under services" is not enough.

### Rule 5 — Never claim more than was read

If the mapper scanned only `src/`, it does not claim anything about `tests/`. If it only read three controllers, it does not generalize about controller architecture.

The map states its scope explicitly.

---

## When the project is large

For large codebases, the mapper does not scan the whole thing. Instead:

1. Start from a known entry point or directory.
2. Survey one layer at a time.
3. Stop at the first layer where the question is answered.
4. Hand control back to the user with explicit caveats about what was not inspected.

A partial map delivered quickly is more useful than a complete map delivered late.

---

## Sample discipline: a focused map

```text
## Question
Where should I add a new invoice export endpoint?

## Relevant components observed
- src/routes/index.ts — registers all routes; observed imports and use of `registerRoute()` helper.
- src/routes/billing.ts — existing billing endpoints; observed imports of `BillingService` and pattern `router.get('/...', handler)`.
- src/services/billing-service.ts — exports `BillingService` with `getInvoices`, `charge`; uses repository from `data-access/`.

## Flow observed
GET /billing/invoices -> routes/billing.ts -> BillingService.getInvoices -> data-access/invoice-repo.ts

## Conventions observed
- Response shape: `{ data: T, error: null }` envelope with HTTP status on failure.
- Errors: thrown `AppError(code, message)`; translated to HTTP status by global handler.
- New modules: existing examples in src/services/, src/routes/, src/data-access/.

## Recommended place to add the code
- Path: src/routes/billing.ts
- Add the handler following the pattern of `getInvoices` (same file).
- New service method on BillingService: exportInvoices(format) if it crosses business logic. Otherwise a small handler.
- Tests: tests/routes/billing.test.ts, follow existing endpoint tests.

## Caveats
- I did not inspect tests/ structure beyond reading the imports of routes/billing.ts.
- I inferred that the global error handler exists; verify at src/server.ts if it matters.
```

This format is concise, evidence-based, and actionable.

---

## Common mapping failures

| Failure | Symptom | Fix |
|---------|---------|-----|
| Scope creep | A focused question produces a 40-section map. | Set the scope in the first paragraph; stop when the question is answered. |
| Filename conclusions | "This must be the entry point because it is called `server.ts`." | Read the file. |
| Inference presented as fact | "The codebase uses repository pattern everywhere." | Find at least three concrete examples and label the statement as "observed in ...", or downgrade. |
| Missing caveats | The map sounds complete but missed half the project. | State the scope explicitly; list what was not inspected. |
| Vague recommendations | "Add the code in the appropriate folder." | Name the folder, the file, the convention, and the existing template to follow. |

---

## Sources used to build this protocol

- [Refactoring.Guru](https://refactoring.guru/) — code organization heuristics.
- [Martin Fowler](https://martinfowler.com/) — readability, naming, architectural mapping.
- [Google Engineering Practices](https://google.github.io/eng-practices/) — review hygiene around claims about code.

This is an original synthesis.
