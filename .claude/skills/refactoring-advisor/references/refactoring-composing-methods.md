# Composing Methods

This reference complements [refactoring-advisor](../SKILL.md). Most refactors start here. The techniques in this category reduce complexity inside a single method or compose it from smaller, well-named pieces.

Source: [Refactoring.Guru — Composing Methods](https://refactoring.guru/refactoring/composing-methods).

---

## Extract Method

Pull a code fragment into a new method whose name describes its purpose.

**Use when**:

- A block of code can be grouped and named.
- The grouping makes the calling method shorter and clearer.
- Parameters can be passed cleanly (or the block already reads from local state).

**Avoid when**:

- Extracting would force a long parameter list or a shared mutable structure.
- The block is one or two lines and the name adds little.
- The block has subtle coupling to its surroundings that the name would hide.

**Steps**:

1. Create the new method with a name that reads as a phrase at the call site.
2. Copy the code.
3. Pass dependencies as arguments; return what the caller needs.
4. Replace the original block with the call.
5. Run tests.

**Verification**:

- Existing tests pass.
- Caller's observable behavior is identical.
- Read the call site: it should now read near-prose.

---

## Inline Method

Replace a method call with the method body.

**Use when**:

- The method body is as clear as its name.
- The method is used in one place and the indirection adds no value.
- Refactoring methods crowded with too much delegation.

**Avoid when**:

- The method has multiple callers and the duplication would be reintroduced.

---

## Extract Variable

Replace a complex expression with a named local.

**Use when**:

- The expression is hard to read.
- The named variable documents intent.
- The expression is used multiple times in the same scope.

**Avoid when**:

- The expression is already short and obvious.
- The name is ambiguous or misleading.

---

## Inline Temp

Inline a variable that is assigned once and used once.

**Use when**:

- The variable adds no documentation value.
- Replacing it simplifies the method.
- It unblocks a subsequent refactor (e.g. Extract Method).

---

## Replace Temp with Query

Replace a temporary variable with the result of an extracted method.

**Use when**:

- The temp holds the result of an expression.
- The expression is non-trivial and could be its own method.
- Replacing enables Extract Method and clarifies the flow.

**Avoid when**:

- The expression has side effects.
- The expression is expensive and the temp intentionally memoizes it.

---

## Split Temporary Variable

When the same temporary variable is assigned more than once for unrelated reasons, use separate variables.

**Use when**:

- A temp is reused for distinct purposes.
- The variable name conflicts with the new use.
- The reader is forced to track multiple roles for the same name.

---

## Remove Assignments to Parameters

Stop mutating parameters; use a local variable instead.

**Use when**:

- A parameter is reassigned, making the method harder to follow.
- Reassignment hides side effects or causes accidental aliasing.

---

## Replace Method with Method Object

Wrap a long method in an object whose fields hold the local state, then extract methods on that object.

**Use when**:

- Local variables span the whole method and resist Extract Method.
- Splitting the method requires passing too many parameters.

---

## Decompose Conditional

Extract the branches and the condition of a complex conditional into named methods.

**Use when**:

- A conditional has a complex condition, branches, or both.
- Reading the conditional requires the reader to mentally simulate each branch.
- The names will aid future conditionals on the same concept.

---

## Common pitfalls

- Extracting too eagerly: methods that make sense in isolation but lose cohesion with the calling method.
- Naming with implementation details rather than purpose (`computeThenMap` instead of `scoreDiscount`).
- Treating Extract Method as a way to reduce line counts — it must reduce **reader effort**.

A method that became smaller but no clearer has not been improved.

---

## Verification strategy

- The existing tests are the first line of defense. If they are absent, write characterization tests before refactoring.
- Read the refactored code aloud. If the call sites now read as a story, the refactor succeeded.
- Diff the method's input/output and any side effects. They must be unchanged.
