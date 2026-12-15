---
type: research
status: closed
blocked-by:
---

# 0001 — Uppercase print stroke paths for A–Z (incl. Dutch letters)

## Question

Where do the tracing letterforms come from? For each uppercase print letter A–Z (plus Dutch-specific needs: IJ, and letters with accents if names require them), we need (a) vector outline/path data and (b) a stroke order (start point, direction, number of strokes) matching how young children are taught to write print letters. Research concrete options: extracting glyph outlines + stroke centers from fonts (e.g. via CoreText / fonttools), hand-authored SVG stroke paths from open sources, libraries, or generating them in code. Recommend one approach for a SwiftUI app and note licensing.

## Resolution

Resolved by research; full write-up in [findings/0001-uppercase-stroke-paths.md](../findings/0001-uppercase-stroke-paths.md).

- **Hand-author the stroke data**: one JSON/SVG asset per letter (A–Z, Ĳ as a two-stroke unit, accented capitals = base + accent stroke), modeled on the Hanzi Writer format (path + median per stroke, explicit order, start point, direction), bootstrapped from a single-stroke OFL font and adjusted to Dutch blokschrift conventions. Font outlines alone give no stroke order/direction; skeletonizing outlines is fragile.
- Render each stroke as a custom `Shape`, animate with `.trim(from:to:)` + `animatableData`, hit-test tracing against a stroked `CGPath` with tolerance.
