---
name: autopilot-implement
description: Orchestrate an implementation task through a delegated plan and implementation, one plan review, one code review, ticket resolution, and one final commit.
disable-model-invocation: true
---

# Autopilot implement

You are the orchestrator. You gather the task, brief subagents, relay review findings, verify the result, and create the one final commit. Subagents write the plan and the code; you read, delegate, and decide when each phase is done.

## Run sequence

1. Gather the task, record the starting state, and claim tickets when the project uses ticket claiming.
2. Have an implementer subagent write the plan.
3. Have a fresh reviewer review the plan once; the implementer revises it.
4. Have the same implementer implement the revised plan.
5. Have a fresh reviewer review the code once; the implementer fixes findings and runs the complete checks.
6. Verify the acceptance criteria, resolve or release the tickets, and create the only commit.
7. Report the result.

Each review runs exactly once. The revision or fix batch that follows it closes the phase. One implementer carries the task from plan to fixes, so the code is explored once.

## Keep the run record

Every run keeps a **run record** so `autopilot-reflect` can analyze it later. It lives in its own run folder, `~/.autopilot/runs/<repo>/<YYYY-MM-DD-HHMM>-<task-slug>/`, outside the repository and outside every synchronized folder.

| File | Contents |
| --- | --- |
| `task.md` | The task brief. |
| `plan-v1.md` | The implementer's first plan. |
| `plan-review.md` | The plan reviewer's report, verbatim. |
| `plan-v2.md` | The revised plan, with each rejected finding and its reason. |
| `implementation.md` | The implementer's report, verbatim. |
| `code-review.md` | The code reviewer's report, verbatim. |
| `fixes.md` | The implementer's fix report, verbatim: a decision per finding and the complete checks. |
| `process/` | Copies of the Autopilot skill files this run follows. |
| `run.md` | The timeline and the outcome. |
| `transcripts/` | Raw harness transcripts of the orchestrator and every subagent. |

Each file is written once, when its phase produces it; later phases write new files. Give every subagent the run folder path in its brief, so its transcript can be found later.

Append one line to `run.md` for every event with [`scripts/log-event.sh`](scripts/log-event.sh) `<run-folder> <phase>`, passing what happened on stdin as a quoted heredoc; the script adds the timestamp. Write other run files with `cat > <file> <<'EOF'`, which passes any text through unchanged. Events are phase starts and ends, subagent spawns with their role, follow-ups sent, user interventions, failed commands, and stops. End `run.md` with the outcome: the commit SHA or the reason there is none, the ticket state, and the criteria met and unmet.

As the last action of the run, run [`scripts/collect-transcripts.sh`](scripts/collect-transcripts.sh) with the run folder path. It copies every Claude Code and Codex transcript that mentions the run folder into `transcripts/`.

## Gather the task

Read the repository guidance, the requested task, spec, and tickets, every link they provide, issue-tracker instructions, and relevant domain decisions. Identify every acceptance criterion and related spec checkbox. If the project uses ticket claiming, claim the relevant tickets according to its conventions.

Record the starting `HEAD` and `git status --short`. Paths dirty at the start are **protected**: they belong to the user, and task work leaves them untouched unless the user authorized including their complete contents.

Explicitly naming `autopilot-implement` authorizes the one final commit described by this skill. Implicit skill selection does not. When authorization is absent, run every phase and ask before staging.

Assemble the **task brief**: the user's goal, acceptance criteria, paths or links to the spec, tickets, and repository guidance, the starting `HEAD`, the protected paths, and the run folder path. Every subagent receives it.

Create the run folder, write the task brief to `task.md`, and copy this skill's `SKILL.md` to `process/autopilot-implement.md`.

This phase is complete when a subagent could start from the task brief alone, without asking for missing context.

## Delegate the plan

Spawn an implementer subagent with the task brief. It keeps this context through planning, implementation, and fixes, so send every later phase to it as a follow-up. Ask it to explore the code, call sites, tests, and repository patterns, then write a plan that maps each acceptance criterion to:

- concrete code and documentation changes;
- the interface or seam affected;
- tests that provide independent confidence;
- focused and complete checks.

When a criterion claims a security, isolation, authentication, or permission boundary, the plan names the protected asset, every process that can reach it, and the mechanism that separates them. A criterion the chosen components cannot meet is marked blocked with the reason, and the plan covers only safe, useful partial work toward it.

In this phase the implementer writes only `plan-v1.md` in the run folder, then stops for the review.

## Review the plan once

Start one fresh plan reviewer in a separate context without inheriting this conversation. Give it the task brief and the `plan-v1.md` path. Ask for ordered findings on feasibility, missed criteria, missing assumptions, failure modes, and simpler alternatives. The reviewer works read-only.

Save the report to `plan-review.md` and send it verbatim to the implementer as a follow-up. The implementer writes `plan-v2.md`: the plan amended for every valid finding, with each rejected finding and its reason. `plan-v2.md` is **the plan** from here on.

This phase is complete when every finding is applied or rejected with a reason, and every criterion has planned evidence or an explicit blocker.

## Delegate the implementation

Send the implementer a follow-up to implement `plan-v2.md`. Instruct it to:

- implement in coherent slices, formatting affected files and running focused tests plus typecheck after each slice;
- add tests only where they provide independent confidence, and use `/tdd` only when the user explicitly requested test-first work;
- report where code evidence invalidated the plan instead of editing it, and preserve safe partial work for a criterion it cannot meet;
- leave staging and committing to the orchestrator;
- report every path it created, modified, or deleted, the checks it ran, and any criterion it could not meet.

Save the report to `implementation.md`. The reported paths are the **task paths**. Compare `git status --short` with the starting state; every path changed since the start must be a task path or an explained exception.

## Review the code once

Start one fresh code reviewer in a separate context without inheriting this conversation. Tell it to load the `thorough-code-review` skill and review this exact target in place of the skill's own base discovery:

- tracked changes: `git diff <starting-HEAD> -- <task-paths>`;
- untracked task paths, read directly.

Give it the task brief and the plan path so it can judge design fit. The reviewer works read-only and runs only diagnostics that cannot modify the working tree.

Save the report to `code-review.md` and send it verbatim to the implementer as a follow-up. The implementer uses the `address-review-feedback` skill in local no-commit mode: it validates each finding, fixes the valid ones, and reports each declined finding with its reason. Then it runs the repository's complete checks, including typecheck, full tests, and production build when applicable, and fixes any failure they reveal.

Save the implementer's report to `fixes.md`. This phase is complete when it reports passing complete checks, an updated path list, and a decision for every finding.

## Verify, resolve, and commit

Check every acceptance criterion against the diff and the implementer's evidence. Check only satisfied items. Resolve completed tickets and spec items according to repository guidance. Release incomplete tickets with the completed work and remaining blockers recorded so they do not stay falsely claimed. Ticket and spec files you edit join the task paths.

Before committing:

1. Confirm commit authorization and that `HEAD` still equals the starting `HEAD`. Investigate any new commit before continuing.
2. Compare `git status --short` with the starting state: every changed path is a task path, and every protected path is left out.
3. Review the complete task diff.
4. Stage the task paths and commit them with `git commit --only -- <task-paths>` and a repository-compliant message.

Leave pushing to the user. Report the commit SHA, check results, resolved or released tickets, findings declined in either review, residual risks, and the run folder path. Then finish the run record.
