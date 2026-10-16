---
name: add-first-reader-comments
description: First-reader comments for branch and PR diffs. Use when the user asks where architectural comments belong in changed code or asks to add comments that help reviewers understand cross-module design.
---

# Add First-Reader Comments

Make changed code legible to an engineer who knows the repository but is new to the work. Add comments only where understanding the local code requires facts from another file, lifecycle, or subsystem.

## Steps

### 1. Establish the review surface

Read the repository instructions. Resolve the comparison base from PR or git context, then inspect the complete diff and working-tree status. Distinguish committed branch changes, pre-existing user edits, generated outputs, tests, and documentation.

Completion criterion: account for every changed non-generated source file by architectural area, and record the existing staged and unstaged state before editing.

### 2. Build the reader map

Trace each changed workflow end to end:

- entry points and callers;
- producers and consumers;
- state owners and side-effect owners;
- data or command flow across modules;
- lifecycle transitions, cancellation, ordering, and race guards;
- effects on navigation, persistence, or other features outside the originating module.

Use changed tests and documentation to verify intent. Follow call sites beyond the diff when ownership or behavior is otherwise ambiguous.

Completion criterion: explain every new abstraction and cross-module effect in terms of who triggers it, who owns it, and how its lifecycle ends.

### 3. Find reader cliffs

A reader cliff is a changed location whose code is locally readable but whose role or constraint depends on the reader already knowing the reader map. Look especially at contexts and providers, controllers and orchestrators, feature adapters, command or state variants, similar methods with different contracts, and shared math that encodes a product rule.

For each candidate, identify:

- the exact symbol or block that owns the explanation;
- the concrete subject of the comment;
- the non-obvious decision, invariant, or responsibility;
- the caller, trigger, or consumer that makes it relevant.

Keep comments that remain useful after the branch is merged. Prefer self-explanatory code when no reader cliff exists.

Completion criterion: every retained candidate has an unambiguous placement and a durable reason to exist; every changed architectural boundary has been considered.

### 4. Draft or report

Use the `improve-comments` skill for every retained candidate.

Write about the merged system rather than the history of the change. Place each comment at the narrowest declaration or block that owns the explanation.

If the user asks only where comments belong, report the candidates and stop here. If the user asks to add comments, apply them while preserving runtime behavior.

Completion criterion: every proposed comment satisfies the `improve-comments` completion criterion and its scope is clear from its placement.

### 5. Cold-read the comment diff

Review each comment with only its nearby declaration or block visible. Then verify every claim against the actual callers, consumers, and state transitions. Confirm that the patch changes comments only and preserves the user's staged and unstaged state.

Completion criterion: a first reader can identify the subject, trigger, owner, and reason without reconstructing the branch, and every statement is supported by code.

### 6. Validate

Run the repository's formatting and static checks in proportion to a comment-only change, including `git diff --check`. Report the comment locations and any checks that could not run.

Completion criterion: relevant checks pass or their exact tooling gap is stated, and the final handoff names every file changed by this skill.
