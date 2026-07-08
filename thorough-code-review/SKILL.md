---
name: thorough-code-review
description: Thorough code review for branch diffs with a strict zero-dead-code, low-ceremony, and good-fit design focus. Use when the user asks for a review, thorough review, dead-code review, simplification review, complexity review, refactor-fit review, or wants Codex to inspect changes for unused variables, fields, functions, arguments, exports, types, stale tests, redundant helpers, over-defensive validation, wrapper helpers, awkward minimal patches, leftover debug code, or unreachable branches before merge.
---

# Thorough Code Review

## Review Goal

Review changed code with a zero dead code policy, low ceremony, and a bias toward code that fits the current system well. Prioritize unused or newly redundant code introduced by the diff, needless abstraction/validation ceremony near changed code, awkward smallest-diff changes that add complexity, and serious correctness risks discovered during the same pass.

Default output should include all confirmed findings, not only the issues that would block a merge. If a finding is valid under this skill's standards, report it even when it is low severity, a small cleanup, or a "nit"; use priority to communicate impact instead of omitting it.

## Workflow

1. Identify the review base and changed files.
   - Prefer the PR/base branch if obvious from git context.
   - Otherwise compare the working tree and recent branch commits against the likely base.
   - Inspect tests and generated files only as needed to understand changed behavior.

2. Build a symbol map from the diff.
   - List added, modified, and removed variables, parameters, object fields, types, functions, components, hooks, exports, constants, and test helpers.
   - Include renamed symbols; verify the old name disappeared and the new name is used.
   - Include non-code surfaces that can hide dead code: route params, query keys, JSON/schema fields, CSS classes, feature flags, env vars, and public API props.
   - Keep a short candidate-finding ledger while reviewing. Before finalizing, revisit every candidate and either report it or consciously discard it as invalid/out of scope.

3. Trace each changed symbol to real use.
   - Use `rg` for exact identifiers and likely string keys.
   - For TypeScript/JavaScript, prefer typecheck/lint output when available, but do not rely on it alone: exported members, object fields, optional props, string keys, and test helpers can evade unused checks.
   - Distinguish legitimate externally consumed APIs from speculative exports. If an export is not used inside the repo, verify package boundaries, route contracts, generated schemas, storybook usage, or documented external consumption before accepting it.

4. Look for dead-code patterns.
   - Unused locals, imports, function parameters, destructured fields, React props, hook return values, context fields, enum members, type aliases, test factories, mocks, fixtures, and constants.
   - Fields returned from helpers but never read by any caller.
   - Trivial wrapper helpers that only restate an inline expression, such as `const hasX = (x) => !!x`, one-call predicates, one-line mappers, or "validator" helpers used only to support one local branch.
   - Over-defensive validation for trusted internal/backend data when the surrounding code already assumes the shape, especially repeated `Number.isFinite`, tuple-length checks, positive checks, or type guards that only make the code noisier.
   - Compatibility/fallback branches whose inputs can no longer occur after the diff.
   - Debug overrides, temporary files, console traces, commented-out code, stale TODO scaffolding, and leftover migration code.
   - Tests that assert unused output only because the implementation exposes it.

5. Look just outside the diff.
   - Inspect the changed function's immediate helpers, types, tests, comments, and call sites.
   - Flag nearby stale comments or helper names that still describe the old behavior.
   - Prefer removing ceremony over creating new abstractions when the code path is local and the data contract is already clear.

6. Check design fit, not only diff size.
   - Ask whether the new code feels native to the current module boundaries, naming, data flow, and existing abstractions.
   - Flag changes that preserve a tiny diff by adding awkward adapters, extra flags, special-case branches, duplicated paths, or leaky temporary structure.
   - When the existing shape resists the feature, prefer a focused refactor that makes the final code simpler and more coherent over layering more local exceptions.
   - Do not recommend broad architecture churn by default; the point is a better-fitting implementation, not a larger one.

7. Validate with commands when practical.
   - Run the repo's focused lint/typecheck/test commands if available and safe.
   - If dependencies or tooling are unavailable, report that clearly and continue with static review.
   - Do not auto-fix or edit unless the user asked for implementation, not just review.

## Finding Standards

- Lead with findings, ordered by severity.
- Report every confirmed finding that matches this skill, including P3/P4 cleanup findings. Do not suppress valid low-priority findings just because higher-priority findings exist.
- Use precise file and line references.
- Explain why the code is dead or why keeping it violates zero-dead-code policy.
- Prefer actionable fixes: remove the symbol, stop returning the field, narrow the interface, or add the missing real usage.
- Report needless validation/wrapper ceremony when it obscures a simple trusted-data path, creates test-only API surface, or encourages future dead code.
- Report complexity that exists only to avoid a small refactor. If a focused refactor would make the change fit the current code better, say so directly.
- Do not report purely stylistic cleanup unless it creates dead code, misleading API surface, validation noise, or maintenance risk.
- If you choose not to report a plausible low-priority candidate, it must be because it fails the standards above, not because it feels too small. Mention notable discarded candidates only when the user asks about them.
- If no issues are found, say so clearly and mention any residual test/tooling gaps.

## Output Shape

Use normal code-review style:

```markdown
Findings
- [P1] Remove unused returned projection fields
  `helper()` returns `hfov` and `aspectRatio`, but all callers only read `focalScale` and `principalPoint`. Keeping these fields creates misleading API surface and tests that assert unused output.

- [P3] Inline trivial presence helper
  `hasFrameSize(frameSize)` only returns `!!frameSize` and is used next to the only call sites. Inline `if (frameSize)` and remove the helper.

- [P2] Refactor the call path instead of adding a special-case adapter
  The new branch keeps the old API shape by adding a one-off adapter and an extra mode flag, but every caller now wants the new payload shape. Update the shared call path to pass the new shape directly and remove the compatibility layer.

Verification
- `pnpm lint` passed
- Focused tests passed
```

Use inline review directives if the host app supports them and the user asked for review findings.
