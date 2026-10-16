---
name: autopilot-reflect
description: Reflect on a completed Autopilot run and propose evidence-backed process improvements.
argument-hint: "[run folder] [optional focus]"
disable-model-invocation: true
---

# Autopilot reflect

Run a retrospective on a completed Autopilot implementation. Examine how the work moved through the process, distinguish workflow weaknesses from ordinary implementation findings, and propose only changes supported by the run.

Return the retrospective in the current conversation. Treat a handoff, skill edit, CLI edit, or commit as a separate follow-up that requires an explicit user request.

## Establish the run

Each run keeps a run record in its run folder under `~/.autopilot/runs/<repo>/`; the "Keep the run record" section of [`autopilot-implement`](../autopilot-implement/SKILL.md) lists its files. Use the run folder the user names; otherwise use the most recent one. Treat the remaining arguments as a focus for the retrospective, not as a conclusion to defend.

Read:

- the process version in the run folder's `process/`;
- every file in the run folder: the task, plan versions, review reports, implementer reports, babysit rounds, and `run.md`;
- the original spec, tickets, and Notion task when the run folder links them;
- the final diff or commit, and the PR when there is one;
- the transcripts in `transcripts/`, to reconstruct sequencing, user corrections, and failed commands that the reports leave out.

Build an evidence-backed timeline of phase transitions, candidate edits, review rounds, validation, ticket bookkeeping, and commit activity. Mark missing evidence instead of reconstructing it from assumptions.

Identify the exact process version that governed the run. When it is unavailable, use the current process only as a comparison baseline and label any compliance judgment as conditional. Distinguish task-path registration, working-tree mutation, staging, and committing; evidence of one does not prove the others.

This step is complete when the intended process, actual sequence, candidate-changing events, and user interventions are explicit.

## Get an independent reading

Start one fresh process reviewer in a separate context without inheriting this conversation. Give it a neutral brief containing the run goal, process contract, evidence timeline, and direct paths to raw artifacts when they exist. Include user interventions and failed commands. Keep your conclusions and proposed changes out of the brief.

Ask the reviewer to classify observations as:

- `Process worked`: an existing gate caught or contained a problem before completion;
- `Process weakness`: the workflow lacked or misplaced a gate, invariant, or stopping condition;
- `Execution mistake`: the operator failed to follow an existing instruction;
- `Run-specific issue`: the event does not justify a general process change.

For each process weakness and machine-observable execution mistake, ask whether it qualifies as an `Improvement candidate`: a repeatable change with evidence, a plausible benefit, and a regression case.

The reviewer examines the process, not the implementation for its own sake. It works read-only and reports concise evidence rather than editing files.

This step is complete when the independent report covers every material deviation, repetition, intervention, and improvised decision in the timeline.

## Decide what the run teaches

Check the reviewer's claims against raw evidence and make the final classification yourself.

Use these decision rules:

- A defect found and fixed by the intended review loop is evidence that the process worked unless the catch came needlessly late.
- Failure to follow an existing clear instruction is an execution mistake. Tighten the process only when the instruction or enforcement was too weak to be reliable.
- An unusual repository or task constraint is run-specific until there is a reusable mechanism to address it.
- Repeated work is waste only when the same evidence could have supported the same gate without rerunning it.
- A process proposal must name the observed cause, the behavior to change, its expected benefit, its cost, and a regression scenario.
- Prefer deterministic checks when the rule concerns state, ordering, identity, locking, retries, or completion gates. Keep judgment, tradeoffs, and evidence interpretation in agent instructions.
- Diagnose the run separately from choosing a response. An execution mistake may support deterministic enforcement of an existing rule without becoming a process weakness.
- One observed miss can support deterministic enforcement when the relevant state is machine-observable, the existing invariant is unambiguous, and a low-ambiguity gate can prevent the miss. Changing the invariant itself requires a demonstrated gap, contradiction, or repeated evidence.
- `No process change recommended` is a valid result.

Do not turn preferences, reviewer disagreement, or one-off implementation defects into universal workflow rules.

This step is complete when every material observation has one classification and every proposed change has a concrete regression case.

## Report the retrospective

Lead with the verdict. Then report:

1. a short actual-versus-intended run summary;
2. evidence that the process worked;
3. process weaknesses, execution mistakes, and run-specific issues;
4. improvement candidates, marked as a policy change, instruction clarification, or deterministic enforcement, each with evidence, mechanism, benefit, cost, regression case, confidence, and the proposed home in the relevant skill or helper script;
5. process rules that should stay unchanged despite apparent cost.

Keep evidence tied to commands, artifacts, decisions, or conversation events. State when the available trace cannot support a conclusion.

Stop after presenting the retrospective. The user may later request a handoff or ask to apply selected proposals.
