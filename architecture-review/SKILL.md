---
name: architecture-review
description: "Architecture review of a branch, PR, or diff: judges whether each design decision leaves the codebase better or worse. Use when the user asks for an architecture or design-fit review, or asks whether a change puts state, a rule, or a dependency in the right module."
---

# Architecture Review

Answer one question: does this change leave the architecture better or worse than it found it? The unit of review is a **decision**: a choice the diff makes about where state lives, which module owns a rule, how modules communicate, or which mechanism carries a behaviour. Report a bug, dead code, or style issue only when it is a symptom of a decision; the decision is the finding.

## Workflow

1. **Scope.** Resolve the base (the PR base, or the merge-base with the target branch) and list the commits. For a PR, read its description, linked task, and review threads. Read the architecture docs and ADRs that the repository's agent guidance points to for the touched areas. Done when you can state the problem the change solves and the documented rules that govern the touched modules.

2. **Inventory decisions.** Walk the whole diff and list every decision:
   - state added or moved: where it lives, how long it lives, who sets and resets it
   - calls, imports, events, and shared markers added between modules
   - modules, hooks, abstractions, and helpers added
   - mechanisms added (flags, locks, registries, subscriptions, imperative DOM writes) and copies of existing ones
   - departures from how sibling modules already solve the same problem

   Read past the hunks: each touched module's other consumers and the sibling modules it should resemble. Done when every changed file maps to a decision or is marked local implementation.

3. **Find compensating code.** Look for fallbacks, re-checks, resets repeated at many exits, and commits that patch an earlier commit's fix. Where compensating code or several review findings cluster around one mechanism, attach them to that mechanism's decision: the mechanism is the finding, the cluster is its evidence.

4. **Judge.** Apply every lens item to every decision, and compare each decision with the simplest alternative that solves the same problem inside the existing architecture, including adding no mechanism at all. Verdict per decision: improves, neutral, or worsens. Done when every inventoried decision has a verdict and a reason.

5. **Report** in the output shape below. Keep the review read-only unless the user asks for changes.

## Lens

Where the repository documents a rule for the same question, apply the repository's rule.

- **Owner.** Each rule and piece of state belongs to the module whose concept it is; that module makes the decisions about it, and the state lives exactly as long as its owner. UI state lives in framework state or a store scoped to its owner; a module-level variable lives as long as the page. Test: who resets it on every exit, and what breaks elsewhere when one exit is missed?
- **Direction.** Specific modules depend on general ones. A general module (input handling, rendering infrastructure, shared components, data access, services) exposes a fact, event, callback, or marker, and each consumer decides how to react. Composition roots (routes, providers, app or scene assembly) name features by design. Tests: if a second consumer needed the same reaction, would it add code only in itself? If the consumer were deleted, would the general module need more than removing one wiring point?
- **Messages.** A call across modules states a fact about the caller or reads the receiver's public state. Test: a call named in the receiver's vocabulary (a data service calling `showErrorToast`) means the caller is making the receiver's decision.
- **One mechanism.** Each behaviour runs through one mechanism. Two mechanisms producing one effect, or another copy of an existing mechanism, is a finding even when every copy is correct.
- **Depth.** A module's interface includes its ordering rules and invariants. When callers must call things in a set order, undo them on some paths, or work around the module's side effects, the interface is shallow and its knowledge has leaked into callers. If `codebase-design` is installed, load it when a finding turns on depth, seam placement, or locality; otherwise apply this lens directly.
- **Premise.** Name the constraint that forced the chosen shape and verify it in code, platform behaviour, or the spec. When the constraint does not hold, the finding is the design built for it, and the alternative is the design without it.

## Finding standards

- Report decisions the diff introduces or extends. When the diff extends an existing pattern that fails the lens, report the extension and list the pattern under follow-up.
- Write each finding for a colleague who hasn't read this skill: what the change does, why that is a problem in this code, and what to do instead. Use the lens to find problems; explain them through their consequences in the codebase's own terms.
- Every finding carries a concrete cost: a bug the decision caused or invites, an edit a second consumer would force, or state that outlives its owner. A candidate whose only cost is taste is discarded.
- Size alternatives to the change; an alternative larger than the change is follow-up. End each suggestion with which of the two it is.
- Check each alternative against the lens and the code paths it changes before recommending it.
- Priorities: P1, the decision causes bugs now or blocks the right design; P2, the next change in this area pays for it; P3, local fit.
- Few findings is the normal outcome. A change with no architectural concerns says so in the overall line and lists what was checked.

## Output shape

```markdown
Overall: the upload service now decides how failures are shown to the user, so every screen that uploads inherits its error toast.

**[P1] The upload service shows its own error toast**

`uploadFile` calls `showErrorToast` when an upload fails (services/upload.ts:42).

Why this is a problem:
- The batch-import screen retries silently, but now shows a toast for every failed file.
- Every new caller of `uploadFile` gets the toast whether it wants one or not.

Suggestion: `uploadFile` throws `UploadError`, and each screen decides how to show it. Fits this change.

Also checked, no concerns
- Retry in `uploadFile` reuses the existing `withRetry` helper.
- The new `UploadQueue` store is scoped to the upload provider and replaces a module-level queue that outlived the upload screen.

Follow-up
- `exportFile` and `deleteFile` show toasts the same way.
```
