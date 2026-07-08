---
name: debug-bug
description: Debug an unclear known bug with fast, disposable probes.
disable-model-invocation: true
---

Run a probe loop for a bug whose symptom is known but whose cause is unclear.

## Workflow

1. Restate the symptom and any reproduction facts the user gave.

   Completion criterion: the symptom is specific enough to search for likely code paths, or one precise blocker question has been asked.

2. Explore the codebase before asking for more input.

   Use fast local search and file reads to find the smallest plausible area. Ask a question only when the relevant area cannot be identified, or when two very different reproduction paths would require different probes.

   Completion criterion: either the likely code path is identified, or the run is blocked on one precise question.

3. Decide whether the cause is already clear.

   If the cause is clear, explain the likely root cause and cite the exact code evidence. Do not patch it unless the user explicitly asked for a fix.

   Completion criterion: the explanation names the failing mechanism and the code evidence that supports it.

4. If doubt remains, add disposable probes.

   Add the quickest useful instrumentation. The code may be rough, visibly intrusive, and inconsistent with production style when that gets evidence faster. Prefer the easiest evidence path for the runtime:

   - Browser/UI: console logs, a `window.__...` capture buffer, visible counters/debug panels, DOM markers, or a `copy(...)` command when cheap.
   - Server/CLI: grep-able log prefixes, temporary prints, existing logger calls, or a concrete command/file to copy from.
   - Existing debug path: use it if it is already easier than inventing a buffer.

   Keep labels disciplined even when the implementation is rough: use a unique prefix or obvious global name so output is easy to collect and cleanup is easy later.

   Completion criterion: the probes can distinguish the live hypotheses, and the user has the easiest available way to collect the evidence.

5. Stop after adding probes.

   Do not run tests, lint, formatters, quality checks, or cleanup commands after adding probe code. This code is temporary and intentionally draft.

   Completion criterion: the response tells the user what changed, how to reproduce the bug, how to collect the logs or visible evidence, and reminds them the probes are temporary.

## Follow-up Logs

When the user invokes this skill with pasted probe output, analyze the evidence against the instrumented code.

End in one of three states:

- Cause found: explain the likely root cause and cite the code/log evidence.
- More probes needed: adjust or add disposable probes, then give fresh reproduction and collection steps.
- Blocked: ask one precise question that would unblock the next probe.

Do not automatically remove probes unless the user asks for cleanup.
