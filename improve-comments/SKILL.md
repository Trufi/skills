---
name: improve-comments
description: Write and rewrite code comments so they are clear, useful, and easy to scan. Use when the user asks for better comments, wants comments added to non-obvious code, asks whether a comment is readable, or wants a dense explanation reshaped into readable comment prose.
---

# Improve Comments

Use this skill to draft or revise code comments. The goal is not “more comments”; the goal is a **reader shortcut**: a comment that lets the next engineer understand the non-obvious decision faster than reading the surrounding code alone.

## Workflow

1. Identify the comment's subject and job.
   Name the concrete mechanism being explained: a function, subscription, state transition, event handler, invariant, or other nearby code entity. Then decide whether the comment explains a product rule, trigger, edge case, workaround, ordering constraint, or “why here” placement. If it only repeats the code, delete or avoid it.

   Read the comment together with only the declaration or statement that follows it. The reader should be able to answer:
   - what code entity the comment is about;
   - who invokes or triggers it;
   - what decision or responsibility it owns.

2. Find the smallest useful structure.
   Prefer this order when it fits:
   - why this exists;
   - when it runs or what triggers it;
   - why this location owns it;
   - what intentionally does not happen.

3. Rewrite for scanning.
   Use short paragraphs for separate ideas. Use bullets when there are multiple entry points, states, cases, or guarantees. Keep each bullet parallel and concrete.
   Before editing in place, check whether the draft contains:
   - more than one lifecycle/state case in a single paragraph;
   - a sentence with several “and/but/therefore” links;
   - semicolons joining different behaviors;
   - repeated nouns that hide separate responsibilities.

   If any are present, split the comment into short paragraphs or bullets before applying it.

4. Preserve technical meaning.
   Keep names of states, modes, events, APIs, and invariants exact. Do not soften important negatives such as “do not reopen,” “do not retry,” or “only on transition.”

5. Prune.
   Remove sentences that do not change behavior for the reader. A good comment should make a future edit safer, not merely make the code sound documented.

Completion criterion: the final comment has an identifiable subject, explains every non-obvious behavior that could prevent a future bug, and contains no sentence that merely narrates visible code.

## Comment Shapes

Use these shapes as starting points, not templates to fill mechanically.

### State Transition

```ts
/*
 * [Why the transition matters].
 *
 * Listen to [state A -> state B] because these entry points converge here:
 * - [entry point];
 * - [entry point];
 *
 * On exit, [intentional non-action or cleanup rule].
 */
```

### Invariant

```ts
/*
 * [Invariant] must stay true because [downstream assumption].
 * Keep this centralized so [future edit risk] does not drift across callers.
 */
```

### Workaround

```ts
/*
 * [Dependency/API/platform] cannot [expected behavior], so we [workaround].
 * Remove this only when [specific condition] changes.
 */
```

### Ordering Constraint

```ts
/*
 * [Step A] must happen before [step B], otherwise [observable failure].
 * Keep the order even if the calls look independent.
 */
```

## Style

- Match the repository's comment language.
- Keep comments close to the code they protect.
- Prefer concrete nouns over vague assurances: “idle -> editing transition” beats “correct behavior.”
- Avoid dramatic wording. Good comments feel like calm signs on sharp corners.
