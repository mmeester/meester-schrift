# 0001 — Uppercase print stroke paths for A–Z (incl. Dutch letters)

## Question

Where do the tracing letterforms come from? For each uppercase print letter A–Z (plus Dutch-specific needs: the IJ digraph and accented letters if needed), the app needs (a) vector outline/path data for each letterform and (b) a stroke order definition (start point, direction, number of strokes) matching how young children are taught to write print letters. This ticket compares concrete options for a SwiftUI app and recommends one.

## Findings

### What the app actually needs (and why fonts alone don't provide it)

A tracing app needs three things per letter, in one data model:

1. **Glyph shape** — a vector path for the letter's visible form.
2. **Stroke decomposition** — the letter split into its writing strokes (e.g. `E` = 4 strokes, `A` = 3).
3. **Per-stroke order, start point and direction** — so the demo animation and the "trace this way" guidance match how children are taught.

Dutch didactics matter here. Dutch early-years writing instruction uses **blokschrift** (separate print letters built from circles and lines) and explicitly teaches the **start- and endpoint and writing direction** of each letter ("pennestreken") to prevent wrong letter habits — there is no national rule forcing one script, but blokschrift is the common starting point because it matches the print letters children already see in reading books ([taal-oefenen.nl](https://www.taal-oefenen.nl/werkbladen/schrijven/blokschrift), [deschrijfvriend.nl](https://www.deschrijfvriend.nl/groep-3/blokschrift), [derolfgroep.nl](https://www.derolfgroep.nl/inspiratie/waarom-leren-we-kinderen-nog-schrijven/)). Internationally the same structure is used: Handwriting Without Tears groups capitals by start point (Frog Jump Capitals, Starting Corner Capitals, Center Starting Capitals) and teaches them straight-line-letters → curves → diagonals ([theottoolbox.com](https://www.theottoolbox.com/handwriting-without-tears-letter-order/)). Any stroke data we ship must encode start point + direction per stroke, or the pedagogy is lost.

### Approach A — Extract glyph outlines from a font (CoreText at runtime, or fonttools offline)

**Runtime (SwiftUI/iOS):** `CTFontCreatePathForGlyph(_:_:_:)` in CoreText returns the glyph's outline as a `CGPath` for a given glyph (Core Text must have access to the font, e.g. via `CTFontManagerRegisterFontsForURL` for bundled fonts) — [Apple Developer Documentation](https://developer.apple.com/documentation/coretext/ctfontcreatepathforglyph(_:_:_:)).

**Offline (Python):** fontTools can dump any glyph as SVG path data with `SVGPathPen` (pass a `glyphSet` to resolve composite glyphs; flip Y with a `TransformPen` because font coordinates grow up and SVG grows down) ([fontTools.pens.svgPathPen](https://fonttools.readthedocs.io/en/latest/_modules/fontTools/pens/svgPathPen.html)), or as recorded segment operations with `RecordingPen` ([fontTools.pens.recordingPen](https://fonttools.readthedocs.io/en/stable/pens/recordingPen.html), [pens index](https://fonttools.readthedocs.io/en/latest/pens/index.html)).

**The fatal limitation:** a font glyph outline is a set of **closed fill contours** (a double line around the stroke body). It contains **no stroke order, no start point, and no direction**, and animating "drawing" over a closed contour with `trim(from:to:)` looks wrong (the outline appears as two parallel lines, not one pen stroke).

Deriving a centerline from an outline is possible but painful: rasterize the glyph, skeletonize to a 1-px medial axis (`skimage.morphology.skeletonize`), then re-vectorize the skeleton pixels into smooth paths ([scikit-image skeletonize patterns](https://gis.stackexchange.com/questions/495732/skeletonize-or-extract-lines-from-segmentation-image), [svg-png: PNG → centerline SVG](https://github.com/NCHzzz/svg-png)). The result is noisy at junctions (X, A, T all meet in a vertex), produces wrong or ambiguous stroke ordering, and still needs per-letter hand correction. You'd spend build effort on a pipeline whose output you must hand-fix anyway.

- **Effort:** low to extract outlines; high (and fragile) to get correct centerlines + stroke order.
- **Quality:** glyph shapes perfect; stroke data essentially absent.
- **License:** depends entirely on the font; plenty of OFL fonts allow bundling in a commercial app as long as the font isn't sold by itself and the license/copyright notice ships with it ([SIL OFL 1.1 text](https://interoperable-europe.ec.europa.eu/licence/sil-open-font-license-11)).
- **Verdict:** good for the *display* font of the app, wrong as the source of tracing strokes.

### Approach B — Single-stroke ("monoline/open path") fonts + hand-annotated stroke order

Some fonts are designed so each letter **is** a single open stroke path — exactly the tracing geometry we want:

- **Hershey fonts** (Allen V. Hershey, U.S. National Bureau of Standards): the classic single-stroke vector set, used by Inkscape's Hershey Text extension for engraving/pen plotting since v0.91 ([Evil Mad Scientist: Hershey Text](https://www.evilmadscientist.com/2011/hershey-text-an-inkscape-extension-for-engraving-fonts/), [Hershey Text v3.0](https://www.evilmadscientist.com/2019/hershey-text-v30/)). The core font data is generally treated as public domain (a work of the U.S. Government; only some NTIS distributions carry restrictions) ([Ghostscript Hershey notes](https://web.mit.edu/ghostscript/www/Hershey.htm), [kamalmostafa/hershey-fonts](https://github.com/kamalmostafa/hershey-fonts/blob/master/hershey-fonts/hershey.txt)).
- **Relief SingleLine** (isdat-type, SIL OFL): a modern open-source single-line sans designed for fabrication software ([github.com/isdat-type/Relief-SingleLine](https://github.com/isdat-type/Relief-SingleLine)); not on Google Fonts.

**Advantages:** the path data is already a stroke centerline, so `trim` animation and per-stroke decomposition are nearly free; pipeline is "load font → fontTools → SVG per letter".

**Problems:**
- The letterforms are **engineering/engraving style, not schoolbook print**. Hershey Simplex in particular has proportions that don't match blokschrift/schoolbook capitals (and Dutch teachers would object to some forms).
- They still **don't tell you stroke order or start direction** — even single-stroke fonts encode one contour per letter with an arbitrary pen start, and multi-stroke letters (E, H) may be a single path with jumps.
- Dutch coverage: no Ĳ, accents vary; you'd compose Ĳ from I+J yourself.

- **Effort:** low-medium (extraction easy; re-drawing non-schoolbook letterforms is the hidden cost).
- **Quality:** geometry great, pedagogy and style mismatched.
- **License:** clean (public domain / OFL).
- **Verdict:** a great *starting point* for path data, not a finished solution.

### Approach C — Hand-authored stroke paths (the Hanzi Writer data model, applied to Latin)

The best existing proof that stroke-order tracing works is **Hanzi Writer** ([hanziwriter.org](https://hanziwriter.org/), [github.com/chanind/hanzi-writer](https://github.com/chanind/hanzi-writer)): per character it stores, for each stroke, an SVG path for the visible stroke **plus** a "median" polyline for the animated centerline, with explicit stroke order — data from the open-source Make Me a Hanzi project ([github.com/skishore/makemeahanzi](https://github.com/skishore/makemeahanzi), [hanzi-writer-data](https://chanind.github.io/hanzi-writer-data/)). There is **no equivalent open dataset for Latin uppercase**, which is precisely why this ticket exists. Closest Latin artifacts found: [@tscircuit/alphabet](https://github.com/tscircuit/alphabet) (SVG paths for A–Z, but these are DejaVu Sans Mono *outlines*, no stroke order) and small exploratory repos (e.g. [eieye/anfangsschrift](https://github.com/eieye/anfangsschrift), a German center-line alphabet for animation/tracing) — none combine schoolbook print forms with curated stroke order.

So the practical version of this approach for us: **author ~26 letter definitions by hand as JSON/SVG**, each with an ordered list of strokes; each stroke = an SVG path (the visible printed stroke) + its start point and direction. This is exactly what blokschrift worksheets draw: circles and lines with arrows for start and direction ([taal-oefenen.nl](https://www.taal-oefenen.nl/werkbladen/schrijven/blokschrift)). Scope is small: Dutch print capitals decompose into 1–4 strokes each (L=1, T=2, E=4, A=3, IJ=2 strokes as one letter unit), so roughly 60–80 short path segments total. Accented capitals (Á, É, Ó — needed once kids trace their names) = base letter + accent stroke; Ĳ = I + J drawn as one unit, matching how Dutch children learn it as a single letter of the alphabet.

**In SwiftUI this data plugs in directly:** a custom `Shape` renders each stroke path; `.trim(from:to:)` combined with `animatableData` animates a stroke being drawn start → end, and multi-stroke letters animate stroke-by-stroke by chaining progress windows ([objc.io: SwiftUI Path Animations](https://www.objc.io/blog/2020/03/10/swiftui-path-animations/), [Hacking with Swift: animatableData](https://www.hackingwithswift.com/books/ios-swiftui/animating-simple-shapes-with-animatabledata)). Hit-testing for tracing feedback can use `CGPath` (e.g. `applyWithBlock`/point sampling or stroked-path `contains`) with a tolerance band around the median.

- **Effort:** medium (a focused day or two to author 26 + Ĳ + accents; a designer or careful hand-authoring with an SVG editor over an OFL schoolbook font as template).
- **Quality:** highest — letterforms exactly match Dutch blokschrift teaching, stroke order/start/direction curated and reviewable, accent and Ĳ handled deliberately.
- **License:** fully owned, no third-party constraints (if traced from an OFL font, keep the tracing as our own artwork; use the font only as visual reference).
- **Verdict:** best fit for a pedagogy-driven family app.

### Approach D — Existing Swift/letter-tracing libraries

There is no mature open-source Swift/SwiftUI letter-tracing library with curated Latin stroke order. Existing options are either CJK-specific (Hanzi Writer — JavaScript, but its **data model is the blueprint to copy**) or toy repos (e.g. [princejoseph/alphabet_trace](https://github.com/princejoseph/alphabet_trace)) without pedagogically reviewed stroke data. Building the tracing interaction (Shape + trim + hit-test) is a few hundred lines of SwiftUI; the durable asset is the **data**, which no library supplies for Latin print letters.

## Recommendation

**Hand-author stroke-path data per letter (Approach C), modeled on the Hanzi Writer data format, bootstrapped by tracing letterforms from a single-stroke or OFL schoolbook font.** Concretely:

1. Define a JSON asset per letter: ordered strokes, each with an SVG path (visible form), a median/start point, and a direction — for A–Z, Ĳ (two strokes, one letter unit), and accented capitals (base letter + accent stroke).
2. Author the letterforms as Dutch **blokschrift** print capitals; use an OFL single-stroke font (e.g. [Relief SingleLine](https://github.com/isdat-type/Relief-SingleLine)) or Hershey Simplex ([public domain](https://web.mit.edu/ghostscript/www/Hershey.htm)) extracted via fontTools' `SVGPathPen` as a **starting template**, then adjust forms to schoolbook conventions. Keep stroke order/start/direction curated by hand against Dutch writing instruction (start point, direction, and pennestreken per letter).
3. Render and animate in SwiftUI with a custom `Shape` per stroke using `.trim(from:to:)` + `animatableData`; drive multi-stroke letters stroke-by-stroke; do tracing hit-testing against a stroked `CGPath` with tolerance.

Why this over the alternatives: font outline extraction (CoreText/fontTools) gives perfect shapes but no stroke order and wrong-looking trim animation; single-stroke fonts give geometry but engineering-style letterforms and no pedagogy; no existing library provides Latin print stroke data. Hand-authored data is a bounded one-off effort (~26 + extras), fully owned and license-clean, and it is the only option where the pedagogy — the product's core value — is under our control.

## Sources

- CTFontCreatePathForGlyph(_:_:_:) — Apple Developer Documentation: https://developer.apple.com/documentation/coretext/ctfontcreatepathforglyph(_:_:_:)
- fontTools pens index: https://fonttools.readthedocs.io/en/latest/pens/index.html
- fontTools SVGPathPen source/docs: https://fonttools.readthedocs.io/en/latest/_modules/fontTools/pens/svgPathPen.html
- fontTools recordingPen docs: https://fonttools.readthedocs.io/en/stable/pens/recordingPen.html
- SIL Open Font License 1.1 (embedding/bundling in commercial apps permitted): https://interoperable-europe.ec.europa.eu/licence/sil-open-font-license-11
- Hershey Text (Inkscape single-stroke fonts): https://www.evilmadscientist.com/2011/hershey-text-an-inkscape-extension-for-engraving-fonts/ and https://www.evilmadscientist.com/2019/hershey-text-v30/
- Hershey fonts public-domain status: https://web.mit.edu/ghostscript/www/Hershey.htm and https://github.com/kamalmostafa/hershey-fonts/blob/master/hershey-fonts/hershey.txt
- Relief SingleLine (OFL single-line font): https://github.com/isdat-type/Relief-SingleLine
- Hanzi Writer (stroke-order data model): https://hanziwriter.org/ and https://github.com/chanind/hanzi-writer
- Make Me a Hanzi (stroke path + median data): https://github.com/skishore/makemeahanzi
- @tscircuit/alphabet (Latin SVG paths, outline-based): https://github.com/tscircuit/alphabet
- Anfangsschrift (Latin center-line alphabet exploration): https://github.com/eieye/anfangsschrift
- Handwriting Without Tears capital letter order/start groups: https://www.theottoolbox.com/handwriting-without-tears-letter-order/
- Dutch blokschrift didactics (start/end point, direction): https://www.taal-oefenen.nl/werkbladen/schrijven/blokschrift, https://www.deschrijfvriend.nl/groep-3/blokschrift, https://www.derolfgroep.nl/inspiratie/waarom-leren-we-kinderen-nog-schrijven/
- Skeletonization for centerline extraction: https://gis.stackexchange.com/questions/495732/skeletonize-or-extract-lines-from-segmentation-image, https://github.com/NCHzzz/svg-png
- SwiftUI path drawing animation: https://www.objc.io/blog/2020/03/10/swiftui-path-animations/, https://www.hackingwithswift.com/books/ios-swiftui/animating-simple-shapes-with-animatabledata
