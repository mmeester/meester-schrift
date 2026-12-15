# Stroke data notes — Letters.json

Hand-authored uppercase print (blokschrift) stroke data for the Dutch alphabet, A–Z plus the digraph "IJ" as one two-stroke unit (I-stroke, then J-stroke). 27 entries total.

## Conventions

- **Format**: `{"letters": [{"char": "A", "strokes": [[{"x":..,"y":..}, ...], ...]}]}` — each stroke is a polyline; point order is the drawing order, so the first point of a stroke is its start point and direction is implied by the sequence.
- **Coordinates**: normalized to the letter's own bounding box in a unit square — x 0..1 left→right, y 0..1 TOP→BOTTOM (screen coordinates, y grows downward). Letters are drawn inside roughly 0.1..0.9 with a small margin; all values rounded to 2 decimals, every stroke has ≥ 2 points.
- **Style**: blokschrift — straight lines and simple elliptical arcs only, no serifs, single stroke weight; arcs use ~8–16 points so curves render smoothly.
- **Stroke order** follows how Dutch children are taught to write blokschrift capitals (pennestreken: start point + direction per letter): e.g. A = left diagonal down, right diagonal down, crossbar left→right; E/F = stem down then bars top→bottom; I = top bar, stem, bottom bar; J = top bar, stem hooking left at the bottom; B/D/P/R = stem first, then bowl(s) clockwise from the top; C/G/O/Q/S start at the top-right/top and curve counterclockwise (left first); Q = O + tail; K = stem, upper diagonal, lower diagonal; H = stems then crossbar; M/N/V/W are single continuous down-up polylines; X = diagonal down then up-crossing diagonal; Y = two diagonals to center then stem down; Z = top bar, diagonal, bottom bar. Most letters are 1–4 strokes.

See `wayfinder/findings/0001-uppercase-stroke-paths.md` for the research behind this data model (Hanzi Writer–style: ordered strokes with explicit start/direction).
