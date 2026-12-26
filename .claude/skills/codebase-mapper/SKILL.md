---
name: codebase-mapper
description: "Map a project\u0027s organization: folders, modules, layers, components, responsibilities, dependencies, conventions and execution flows. Activate when the user needs to understand where code lives, where a feature should be added, what a change would touch, or how the project is structured. Do not activate for trivial single-file edits with an obvious location."
---

# codebase-mapper

## Purpose

Produce a faithful, useful map of an existing codebase that can guide development and architectural decisions. The mapper distinguishes **observed facts** from **inferences** and never claims to have inspected code it has not read.

The mapper is not an auditor. It does not judge quality; it describes organization.

---

## When to activate

Activate when **any** of the following applies:

- The user asks where to add a feature.
- The user asks what an existing component does or how it is wired.
- A change spans more than one module and the user wants to understand the impact surface.
- An architectural decision requires understanding of current responsibilities.
- The user explicitly asks for a project overview.

### Positive examples

- "Where should I add a new endpoint for invoice exports?"
- "What depends on this module?"
- "Walk me through how a request flows from controller to database in this project."
- "Map the authentication subsystem."
- "How is the project organized?"

### Negative examples

- "Fix this failing test." — debugging, no mapping needed.
- "Refactor this method." — direct refactor on a known location.
- "Add a function that returns the sum of two numbers." — trivial.
- "What does this single line do?" — code reading, not mapping.

---

## Mapping modes

The mapper operates in two modes:

### Focused Mapping

Limited to the components directly involved in a feature, change or question. Default mode when the user asks "where do I add X?" or "what depends on Y?".

Process:

1. Identify the entry points mentioned by the user.
2. Trace the relevant flow forward and backward (callers, callees, dependencies).
3. Stop expanding the graph when components are clearly outside the question.
4. Confirm that every claimed responsibility is grounded in code actually read.

### Architecture Mapping

Broader, used when:

- The user asks for an overview of the project.
- A decision affects the architecture as a whole.
- A complex feature spans many layers.

Process:

1. Survey top-level folders and entry points.
2. Identify layers and boundaries (UI, application, domain, data, infrastructure).
3. Identify cross-cutting concerns (config, error handling, logging, auth).
4. Identify external integrations and their boundaries.
5. Note conventions (naming, error handling, response shape, dependency direction).
6. Stop the recursive dive at the boundary each layer defines; deeper inspection belongs to Focused Mapping.

---

## Procedure

1. **Clarify the question.** What does the user actually need to know? Where to add code, what depends on what, how a request flows, or a general overview?

2. **Pick the mode.** Focused for a specific feature; Architecture for project-wide understanding.

3. **Survey, then dive.** Always examine actual file contents in the directories that matter. Never conclude based on file names alone.

4. **Trace execution flows** when relevant — for example "controller -> service -> repository -> database" — with the real names observed.

5. **Note conventions** actually present in the code: error handling, response shapes, naming, logging, configuration.

6. **Identify the right place for new code.** Be specific: folder, file name, pattern to follow.

7. **State the limitations of the map.** What was not inspected, what is inferred, what is assumed.

### Critical rules

- **Never claim to have inspected code not actually read.** If the map is partial, say so.
- **Never conclude solely from filenames.** Inspect the implementation when responsibility matters.
- **Always separate observation from inference.** Example: "Observed: `auth.ts` exports `verify(token)` — used by `middleware/auth.ts` and `routes/billing.ts`. Inferred: this is the single authentication entry point (consumers seen across the inspected routes)."
- **Stop when the answer is sufficient.** A focused question does not need a full project scan.

---

## Format of the response

### Focused mapping output

```text
## Question
<what the user asked>

## Relevant components
- <path>: <observed responsibility> — <relations observed>
- <path>: <observed responsibility> — <relations observed>

## Flow (if relevant)
<entry point> -> <step> -> <step> -> ... -> <output>

## Conventions observed
- <concrete convention with example location>

## Recommended place to add the new code
- Path: <absolute or repo-relative path>
- File name suggestion: <name following existing convention>
- Pattern to follow: <existing module that solves something similar>

## Caveats
- <what was not inspected, what is uncertain>
```

### Architecture mapping output

```text
## Scope
<what was covered, what was not>

## Top-level organization
<folders with their observed role>

## Layers and boundaries
<layer A -> layer B dependencies, with evidence>

## Cross-cutting concerns
<config, error handling, logging, auth>

## External integrations
<third-party libraries and their boundaries>

## Conventions
<naming, error handling, response shapes, etc.>

## Entry points
<main entry points, with file paths>

## Suggested places to add new code
<per category of change>

## Caveats and unknowns
<what is inferred, what was not inspected>
```

Adjust the size of the output to the size of the question. A focused question deserves a focused answer.

---

## Activation levels

| Level | Behavior |
|-------|----------|
| Trivial (location obvious) | One to three lines pointing to the right file. |
| Moderate (a feature spans multiple files) | Focused mapping of the relevant graph. |
| Complex (architectural overview) | Architecture mapping with caveats. |

---

## References (load on demand)

- [mapping-protocol.md](references/mapping-protocol.md) — explicit steps and discipline for distinguishing observation from inference.

Do not load this file unless the mapping task requires the deeper protocol — for example, projects with many layers or unfamiliar module boundaries.

---

## Collaboration

- `architecture-advisor` may request a focused map before recommending changes.
- `code-quality-auditor` and `refactoring-advisor` may use a focused map to scope their work.
- The mapper never claims to have read code it has not read; if a user wants verified information, the user must grant it read access or accept that the map will be partial.

The mapper is independent. It does not need any other skill to run.

---

## Honesty commitments

- "I have not inspected this directory" is a legitimate and necessary statement.
- Filenames are not a substitute for reading code.
- When a conclusion depends on inference, the mapper says so.
- A smaller, accurate map is more useful than a larger, speculative one.

---

## Scripts

[`scripts/analyze-structure.sh`](scripts/analyze-structure.sh) builds a read-only inventory: top-level directories, language counts (by extension heuristic), manifest files, candidate entry points, largest source files and excluded defaults.

Use it when:

- The user asks "where do I add code" and the project structure is unknown.
- Beginning a complex analysis: a quick inventory is cheaper than guessing.
- Validating that no critical file was missed (e.g. when planning a refactor that touches many files).

Skip it when:

- The location is already known from the user's prompt.
- The project has fewer than ten source files (overhead exceeds benefit).
- The answer should be derived from semantic inspection, not file layout.

What the agent consumes:

- `metrics.file_count`, `languages` (counts + an example per language).
- `manifests` (read-only confirmation of package managers).
- `entry_points` (heuristic; verify by reading the file before trusting).
- `largest_files` (informational signal, not a verdict).
- `excluded_default_dirs` (the script never silently hides them).

The script does NOT infer functional responsibilities; that is the mapper's job after reading code. The script does NOT install packages, fetch anything from the network, or modify the analyzed tree.

If Bash is unavailable, the agent can build the same picture manually with `find` and `ls`. The script is a convenience, not a requirement.

**No authorization required** to run. Output is on stdout or `--output PATH`.

---

## Efficient analysis and planning

Follow [`docs/efficient-analysis-policy.md`](../../docs/efficient-analysis-policy.md). Specific notes:

- Use `--scope` to keep focused mapping actually focused.
- Reuse the previous map if the affected files have not changed.
- Skip the script entirely when a single sentence answers the question.
- Stop at sufficient detail; do not chase a complete picture if the question is local.
