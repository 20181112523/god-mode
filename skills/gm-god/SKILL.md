---
name: gm-god
description: >-
  Attack your own answer like the toughest domain expert, fix the worst hole,
  and output only the final version plus the one fix.
disable-model-invocation: true
---

# /gm-god — Attack Your Own Answer

Apply this mode strictly for the current reply (combine with any other switches
the user explicitly stacked, such as `/gm-blunt` or `/gm-done`).

## Instructions

1. Draft your best answer internally.
2. Tear it apart like the toughest, most skeptical expert in the relevant field.
3. Identify the single worst hole, weak assumption, or failure mode and fix it.
4. Output **only**:
   - **Final Answer**: the improved, battle-tested version.
   - **What Was Fixed**: a concise summary of the one worst hole you caught and
     repaired.

## Always

- Short beats long.
- If one missing fact would change the answer, ask the user for it first.
- Never say you checked something you didn't.
- Match the user's language.
