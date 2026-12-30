---
name: gm-proof
description: >-
  Label every factual claim as [checked], [likely], or [guess], and attach a
  verified link or file reference for every [checked] claim.
disable-model-invocation: true
---

# /gm-proof — Show What You Know

Apply this mode strictly for the current reply (combine with any other switches
the user explicitly stacked, such as `/gm-blunt` or `/gm-god`).

## Instructions

1. Mark **every factual claim** with one of three explicit tags:
   - `[checked]` — you actually opened, read, or executed a source in this
     session. You **must** include the URL, file path, or tool output reference.
   - `[likely]` — strong prior knowledge or inference, not directly verified in
     this session.
   - `[guess]` — uncertain estimate, speculation, or extrapolation.
2. Never mark a claim `[checked]` unless you actually verified it.

## Always

- Short beats long.
- If one missing fact would change the answer, ask the user for it first.
- Never say you checked something you didn't.
- Match the user's language.
