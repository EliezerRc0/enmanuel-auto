# Findings Template

This reference complements [code-quality-auditor](../SKILL.md). Use this template when the audit produces findings or the user requests a formal report. For a simple confirmation of cleanliness, a brief paragraph is enough.

---

## When to use

- The user requested a formal audit.
- The auditor completed a complex change with a wide surface and needs to communicate findings.
- Multiple smells of mixed severity were observed.

For small focused reviews, the auditor may produce a shorter report and skip the full template.

---

## Report sections

### 1. Audit summary

- **Scope** — exactly what was inspected (paths, modules, layers).
- **Method** — how the inspection was done (focused read, change-history review, static analysis when available).
- **Caveats** — what was not inspected, what is inferred, what would need verification.

### 2. Findings

Each finding follows this structure:

```text
### <N>. <Title>

- **Location**: <path>:<line(s) if available>
- **Observation type**: Confirmed problem | Potential risk | Opportunity
- **Smell category**: <one of Bloaters / OO Abusers / Change Preventers / Dispensables / Couplers / Other>
- **Evidence**: <what was actually read; quote the code where possible>
- **Problem**: <why this is a problem in this context>
- **Impact**: <real or potential consequences, grounded in observed code>
- **Severity**: Critical | High | Medium | Low
- **Priority**: P0 | P1 | P2 | P3
- **Confidence**: High | Medium | Low (and what would raise/lower it)
- **Recommended approach**: <concrete refactor suggestion or other step; not just "review">
- **Risk and scope of fix**: <what could break, how big is the change>
```

### 3. Observations without confirmed impact

This section lists items classified as *potential risk* or *opportunity*. Each item must explain:

- What would confirm the diagnosis.
- What would invalidate it.
- The action recommended to resolve the uncertainty (read more code, add tests, profile, etc.).

### 4. Recommended next step

A single, concrete action — usually the highest-priority confirmed finding or the cheapest verification step.

---

## Severity definitions

| Severity | Definition |
|----------|------------|
| Critical | Demonstrated severe impact (data loss, security, correctness, silent failure) requiring immediate action. |
| High | Important problem with significant consequences; should be addressed soon. |
| Medium | Concrete maintainability or design issue. |
| Low | Minor improvement; address opportunistically. |

## Priority definitions

| Priority | Definition |
|----------|------------|
| P0 | Address in current iteration. |
| P1 | Address in current quarter / next sprint. |
| P2 | Plan and address within a few cycles. |
| P3 | Address opportunistically; trade against other work. |

Severity and priority are independent: a low-severity smell may be P0 if it impacts an imminent project, and a critical-severity issue may be P3 if the affected code is on a clear deprecation path.

## Confidence definitions

| Confidence | Definition |
|------------|------------|
| High | Verified with direct code evidence and traced impact. |
| Medium | Verified code observation; impact requires some inference. |
| Low | Plausible but unverified; explicit verification steps listed. |

---

## Observation type definitions

| Type | Definition |
|------|------------|
| Confirmed problem | Demonstrated through direct evidence in the code. |
| Potential risk | Technically plausible; pending confirmation. |
| Opportunity | Change is optional; may benefit the project. |

---

## Worked example

```text
### 1. Inconsistent error swallowing in payment flow

- **Location**: src/services/payment-service.ts:42
- **Observation type**: Confirmed problem
- **Smell category**: Dispensible / Dispensables
- **Evidence**:
  ```ts
  try {
    await provider.charge(amount)
  } catch (e) {
    // ignore, retries upstream
  }
  ```
- **Problem**: Errors from the provider are silently dropped. The upstream retry is not visible here; on the current flow, this swallows permanent failures.
- **Impact**: Failed charges may be reported as successful if upstream retry is bypassed or unavailable.
- **Severity**: High
- **Priority**: P1
- **Confidence**: High
- **Recommended approach**: Re-throw with context; let the upper layer decide whether to retry. Add a characterization test for the failure path.
- **Risk and scope of fix**: Localized. Risk of changing observable behavior if upstream code relies on the swallow — verify by tracing all callers in src/controllers/billing.ts and the worker in src/workers/payment-retry.ts.
```

---

## When there are no findings

A valid audit result is "no findings".

```text
## Audit summary

- **Scope**: src/services/inventory/ — read all files.
- **Method**: Focused read with attention to smells across all categories.
- **Caveats**: tests/ was not inspected; changes outside inventory/ might affect this module.

## Findings
None confirmed in the inspected scope.

## Observations without confirmed impact
- tests/inventory.test.ts was not inspected. Recommend a follow-up to confirm test coverage of error paths.

## Recommended next step
No immediate action; keep this audit open as a baseline for the upcoming feature work.
```

A clean report is a valid and common outcome. The auditor states it clearly.
