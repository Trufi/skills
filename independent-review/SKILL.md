---
name: independent-review
description: Get a fresh subagent to independently review the latest substantive proposal, analysis, or implementation.
disable-model-invocation: true
---

# Independent review

Dispatch a fresh reviewer, then evaluate its findings against the underlying evidence. The review is advisory: agreement is not proof, and disagreement is not automatically a defect.

## Resolve the review

Infer omitted details from the current conversation:

- **Target:** use the user's stated target; otherwise use the most recent substantive proposal, design, plan, analysis, conclusion, fix, implementation, or set of changes produced by the main agent. "It" means the immediately preceding substantive artifact. Ask only when no target can be identified responsibly.
- **Mode:** choose the closest review lens:
  - Proposal, design, or plan: test assumptions, feasibility, tradeoffs, missing requirements, failure modes, and credible alternatives.
  - Analysis or conclusion: test evidence, logic, uncertainty, and overlooked explanations.
  - Implementation, fix, or changes: inspect the actual diff and relevant verification evidence for correctness, regressions, and whether it realizes the intended behavior.
- **Focus:** honor any requested emphasis such as performance, UX, edge cases, or maintainability.
- **Count:** dispatch one reviewer by default. Interpret `xN` as N independent reviewers and run them in parallel when possible.

Every invocation creates new reviewer agents. For `again` or a repeated invocation, have the new reviewer form its own assessment before considering earlier reviews, then examine any remaining uncertainty or disputed findings.

Use implementation mode for a targeted second opinion on the solution. Use the `thorough-code-review` skill when the user asks for an exhaustive branch-wide diff review.

## Dispatch

Give each reviewer a neutral brief containing:

- the user's goal and the resolved review target;
- the selected mode and focus;
- the relevant raw artifacts or where to inspect them;
- a request for a verdict, evidence-backed findings ordered by impact, unresolved uncertainties, and recommended changes.

Avoid telling the reviewer what conclusion to reach or defending the main agent's position. Ask it to inspect source material directly rather than judge only a summary when the files, diff, tests, logs, or other evidence are available.

Keep the reviewer read-only. It may inspect artifacts and run safe diagnostic checks; edits, commits, and external mutations remain with the main agent and require the user's authorization.

## Reconcile

Wait for every requested reviewer. Check consequential claims against the raw evidence when practical, then report:

1. the bottom line;
2. where the review confirms or changes the main agent's position;
3. confirmed risks and actionable improvements;
4. disagreements or residual uncertainty.

If reviewers disagree, resolve the disagreement from evidence or present the decision tradeoff explicitly. Stop after the requested review and synthesis; further reviewers require another explicit invocation.
