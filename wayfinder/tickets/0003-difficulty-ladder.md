---
type: grilling
status: closed
blocked-by:
---

# 0003 — Difficulty ladder: exercise types per age band (2–8, tuned 2–6)

## Question

What does the app actually ask a child to do at each age? Sketch the ladder of exercise types across the 2–8 framework — e.g. age 2: cause-and-effect scribble/mark-making; age 3–4: guided tracing with strong tolerance; age 5–6: trace with less guidance, first independent attempts at name + words; 7–8: reserved. For each band: exercise types, guidance level, tolerance, session length. This fixes the shape of the content model that everything else builds on. Skills: grilling + domain-modeling.

## Resolution

Ladder (framework 2–8, content tuned 2–6):
- **Age 2–3**: free scribble — trace-anything, lenient mode (any real drag passes), flooded with praise. Session: open-ended.
- **Age 4–5**: guided tracing of name + starter words, tolerance 0.13, coverage 0.70. Session ~5 min.
- **Age 6–8**: same exercise types, stricter tolerance 0.09, coverage 0.85, longer words later. Reserved for now — same pipeline, tighter numbers.

Exercise types: (1) scribble/free-play [2–3], (2) trace letter-by-letter with guide animation + klank [all], (3) trace full name [4+], (4) trace starter words [4+]. Implemented in `TraceExerciseView`.
