---
name: address-review-feedback
description: Analyze and address code review feedback from pasted comments or a GitHub PR link. Use when the user asks Codex to handle review comments, address reviewer feedback, fix PR review findings, triage review suggestions, or decide which comments are must-fix, should-fix, or won't-fix. Prioritize feedback, validate whether each item applies, make scoped fixes when necessary, and run relevant checks without committing, pushing, or posting PR comments unless the user explicitly asks otherwise.
---

# Address Review Feedback

## Goal

Turn review feedback into a clean local follow-up: understand each comment, classify priority, fix applicable items, validate the result, and summarize what changed and what was intentionally not changed.

## Inputs

- Pasted review comments, review summaries, or inline findings.
- A GitHub PR link, PR number, or repository context. When given a PR link, fetch the review comments and unresolved threads using available GitHub tools or `gh`.
- Mixed input is allowed: combine pasted comments with PR comments, deduplicate overlapping feedback, and preserve the strongest version of each issue.

## Workflow

1. Gather feedback.
   - Read the provided comments carefully.
   - For GitHub PR input, collect PR metadata, review comments, unresolved review threads, and relevant diff/context.
   - If the repository or PR cannot be inferred, ask one concise question.

2. Categorize every actionable item.
   - `Must fix`: blocking bugs, security issues, correctness problems, regressions, broken builds, or comments from required reviewers that clearly block merge.
   - `Should fix`: readability, maintainability, tests, local simplification, best practices, or reasonable reviewer requests that improve the code without expanding scope.
   - `Won't fix`: feedback that is wrong, obsolete, already handled, outside scope, conflicts with project direction, or is a style nit that does not improve the code.
   - If a comment is unclear, make the best judgment from code context and mention the assumption in the final summary.

3. Validate before editing.
   - Inspect the relevant code, nearby call sites, tests, and existing patterns before deciding.
   - Confirm whether each finding still applies to the current branch; comments can be stale after later commits.
   - Keep the scope to review feedback only. Do not add unrelated refactors or opportunistic cleanup.

4. Fix scoped items.
   - Address all `Must fix` items.
   - Address `Should fix` items when reasonable and low-risk.
   - Do not implement `Won't fix` items; preserve a clear justification.
   - Prefer direct, well-fitting changes. Avoid adding dead code, speculative exports, wrapper helpers, or over-defensive validation unless the review specifically requires it and the codebase supports it.

5. Validate after editing.
   - Run focused tests or type/lint checks that cover the touched area.
   - Run broader checks when the change has shared behavior or a wide blast radius.
   - If a check cannot run, report why and what static validation was done.

6. Leave repository state local and reviewable.
   - Do not commit unless the user explicitly asks for a commit.
   - Do not push to origin.
   - Do not post PR comments, resolve threads, request reviews, or mutate GitHub state unless the user explicitly asks.
   - If the user does ask for a commit, commit only files relevant to addressing review feedback and use a message like `fix: address review feedback` unless they requested a different message.

## Output

End with this shape:

```markdown
### Fixed
- Addressed [summary of item].
- Addressed [summary of item].

### Won't Fix
- [Summary of item]: [short justification].

### Validation
- `command` passed.
- `command` could not run: [reason].

### Commit
- No commit created.
```

Only include a commit SHA if the user explicitly requested a commit and it was created.
