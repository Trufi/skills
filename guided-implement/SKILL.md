---
name: guided-implement
description: "Implement the explicitly provided issue, task file, or requested coding task with user-controlled checkpoints, current-stage reporting, and a diff walkthrough before handoff. Use when the user provides PRD/context files plus a specific issue/task to solve and wants Codex to implement only that target while keeping them oriented."
disable-model-invocation: true
---

# Guided Implement

Implement only the explicit task the user asked for, with a controlled checkpoint and diff walkthrough before handoff. This skill is for user-guided implementation, not autonomous completion. If the user wants a whole PRD or multi-task plan implemented without checkpoints, use `/implement` instead.

## Core Loop

Follow this loop exactly:

1. Read the provided context and the explicit implementation target.
2. Identify the target scope. Treat PRDs, design docs, and parent plans as context unless the user explicitly asks to implement them.
3. Present the target scope, then start working.
4. Implement exactly that target.
5. Run focused checks for that task.
6. Inspect the actual diff with `git diff --stat` and relevant `git diff` hunks.
7. Walk the user through the result using the template below.
8. Wait for the user before doing any follow-up work.

If the user explicitly provides multiple task files or asks for multiple tasks, process them one at a time in the order given and pause after each one. Continue only when the user gives clear approval such as "continue", "next", "looks good", "ok", "go on", or "proceed". If the user asks a question, requests a change, or expresses uncertainty, resolve that first and wait again.

Do not derive extra implementation tasks from a PRD or context document unless the user explicitly asks for that.

## Before Implementation

Report the current implementation target:

- Current explicit target.
- Context files being used.
- Progress across targets only if the user explicitly provided multiple targets.

Say whether `/tdd` fits the current task. If it fits, explain the test seam and start with the focused test. If it does not fit, explain the verification plan instead.

Do not ask for approval before starting the explicit target. The control point is after implementation, when the user reviews the diff walkthrough and decides any follow-up.

## During a Task

Keep the scope to the current task. Small follow-up fixes are allowed when a focused check fails because of the current task, such as type errors, imports, or test expectation mismatches. Include the failed check, cause, and fix in the walkthrough.

Pause and ask before continuing if:

- The task requires touching a different subsystem than expected.
- The implementation needs a refactor not implied by the task.
- The task depends on missing product, design, or architecture decisions.
- Tests reveal unrelated failures.
- Existing code contradicts the PRD, issue, or task.

Do not create a persistent implementation log by default. If the user asks for one, create or update a short log under the task or issue scratch directory, not product source.

## Task Walkthrough Template

After each task, inspect the diff before explaining the work. Anchor the explanation in what changed on disk, not memory.

Use this template every time, keeping sections short when the target is small:

```md
Target:
- ...

Status:
- ...

Progress:
- Include only when there are multiple explicit targets.

Task outcome:
- ...

Main idea:
- Briefly explain the core mechanism or design move behind the implementation.
- Prefer 1-3 bullets that help the user understand the code before opening the diff.

Implementation changes:
- ...

Supporting changes:
- ...

Files changed:
- path/to/file: why it changed

Suggested review path:
- List the best order to review the changed files or concepts.
- Name what to focus on first, especially behavior, edge cases, invariants, or risky interactions.

Checks:
- command: result
- failed command, if any: cause and fix

Not changed:
- ...

Risks / review notes:
- ...

Follow-up?
```

Use "Not changed" to name important boundaries that were intentionally preserved.
Keep "Main idea" and "Suggested review path" concise. They should guide the user's review, not restate every diff hunk.

## Verification

Run focused tests or checks during each task. Run typechecking regularly when TypeScript surfaces change.

After the explicit target is implemented:

1. Summarize the focused checks already run.
2. Recommend the final broad check, such as the full lint or test suite.
3. Ask before running broad or slow suites unless the user already requested a complete ready-to-merge pass.

## Final Handoff

After the explicit target is complete, present a final walkthrough:

- Target status.
- Behavior changes.
- Files changed.
- Checks run and checks still recommended.
- Remaining risks.
- Working tree status.

Ask whether to run `/review`. Do not start review-driven edits until the user confirms.

Do not stage, commit, push, open pull requests, or resolve review threads unless the user explicitly asks for that action.
