---
type: prototype
status: closed
blocked-by:
---

# 0002 — Tracing engine prototype: finger tracing with age-tuned tolerance

## Question

How should finger tracing actually feel? Build a cheap SwiftUI prototype (dummy letters are fine until the stroke-paths research lands): show a letter path, let a child trace it with a finger, and score completion with adjustable tolerance (distance off-path allowed, strictness of order/direction, minimum coverage). Tune per age: a 2yo's wild scribble should sometimes succeed; a 4yo's should be meaningfully checked. Link the prototype as an asset and record what tolerance settings felt right.

## Resolution

Built into the app (`app/MeesterSchrift/Tracing/TracingEngine.swift` + `Views/LetterCanvasView.swift`): guide stroke auto-animates with `.trim`, the child traces with a finger, and each stroke is resampled to 80 arc-length samples; a finger point within tolerance marks nearby samples, and a stroke advances at the age-tuned coverage threshold.

Tolerance settings (unit-square coords): age 2–3 **lenient** — any scribble longer than ~0.6 units passes the letter; age 4–5 tolerance 0.13 / coverage 0.70; age 6–8 tolerance 0.09 / coverage 0.85. Verified with a standalone Swift harness (on-path passes, +0.08 offset passes, +0.3 offset fails, half-traced fails, lenient scribble passes) and by running the app in the iPad simulator (see `findings/sim-gate.png`).
