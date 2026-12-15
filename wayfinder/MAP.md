# Map: Kids' writing app (working title)

Tracker: local markdown. Tickets live in `tickets/NNNN-slug.md`, each with a metadata header (`type`, `status`, `blocked-by`), a `## Question` and a `## Resolution` section. Findings from research tickets land in `findings/<slug>.md` and are linked from the ticket. Claim a ticket by setting `status: claimed`. Close it by filling `## Resolution` and setting `status: closed`.

## Destination

A working SwiftUI iPad app installed on the family iPad (free personal provisioning): per-child profiles with a parent onboarding flow and a gated parent-settings screen (age framework 2–8, content tuned for 2–6), where the 2-year-old can free-play/scribble and the 4-year-old traces their own name and a small set of easy Dutch words in uppercase print letters — rewarded with stickers and a character companion. Done means: both kids use it happily on the real iPad.

## Notes

- Builder: Maurits + Vibe coding sessions; decisions on this map should be hand-off-able to a fresh coding session.
- Stack: native SwiftUI, iPad first, finger input only (no Apple Pencil).
- Persistence: local-only (no accounts, no iCloud sync for v1).
- Gamification: both stickers/stars AND a character companion.
- Letterforms: uppercase print (A B C).
- Words: small fixed starter set + the kids' names.
- Parent gate: press-and-hold 3s + simple math question.
- All UI and audio content in Dutch; app grows with the child from age 2 to 8 (framework), content tuned for 2–6.
- App name: **MeesterSchrift** (family lastname + schrift/notebook for practicing writing).
- Repo: `git@github.com:mmeester/meester-schrift.git` (local clone at `~/Sites/meester-schrift`, branch `main`).
- Skills every session should consult: `grilling` and `domain-modeling` for grilling tickets, `prototype` for prototype tickets, `research` for research tickets.
- Kids' names: **pending** — Maurits will share the spellings; record them here when they arrive (needed for letter-coverage decisions).
- Blocked-by references ticket numbers, e.g. `blocked-by: 0003`.

## Decisions so far

<!-- one line per closed ticket, then zoom the link for detail -->

- [0001 — Uppercase print stroke paths for A–Z (incl. Dutch letters)](tickets/0001-uppercase-stroke-paths.md): **hand-authored stroke data** (Hanzi-Writer-style JSON/SVG per letter: path, median, order, start, direction) tuned to Dutch blokschrift; font extraction only for display font. Findings: [findings/0001-uppercase-stroke-paths.md](findings/0001-uppercase-stroke-paths.md).
- [0002 — Tracing engine prototype](tickets/0002-tracing-engine-prototype.md): in-app engine (`Tracing/TracingEngine.swift`), per-sample tolerance marking; age 2–3 lenient scribble, 4–5 tol 0.13/cov 0.70, 6–8 tol 0.09/cov 0.85. Verified in simulator (`findings/sim-gate.png`) + standalone harness.
- [0003 — Difficulty ladder](tickets/0003-difficulty-ladder.md): 2–3 scribble/lenient, 4–5 guided tracing (tol 0.13), 6–8 same types stricter (tol 0.09); ~5 min sessions from age 4.
- [0004 — Reward economy](tickets/0004-reward-economy.md): klank per letter, +1 sticker per completed word, praise + 🐻 companion celebration; sticker album screen.
- [0005 — Look & feel prototype](tickets/0005-look-and-feel-prototype.md): bright/round/flat, big targets, emoji-first; verified in simulator. Kids' reaction session pending.
- [0006 — Parent onboarding + settings](tickets/0006-parent-onboarding-settings.md): hold-3s + math gate; profiles (name/age/avatar) in a JSON file; gated settings (age, sound, reset, add/delete profile).
- [0007 — Starter word set](tickets/0007-starter-word-set.md): MAMA, PAPA, BAL, KAT, VIS, HOND, BOEK, HUIS.
- [0008 — Dutch audio: letter sounds, praise, and voice quality](tickets/0008-dutch-audio.md): recorded Dutch audio for praise/klanken (TTS nl-NL as fallback via `AVSpeechSynthesisIPANotationAttribute`); the 4-year-old hears **klanken per letter**, not letter names (SLO kerndoel 4); parent-recorded praise as stretch goal. Findings: [findings/0008-dutch-audio.md](findings/0008-dutch-audio.md).

## Build status

- v1 app exists and runs: `app/MeesterSchrift.xcodeproj` (SwiftUI, iPad-only, no dependencies, signing-free Debug builds). Build/run instructions in `app/README.md`.
- Verified: `xcodebuild -target MeesterSchrift -sdk iphonesimulator` builds; installs and launches in the iPad simulator (screenshot: `findings/sim-gate.png`); tracing engine covered by a standalone Swift test harness.
- Fixes after first simulator run: IPA klank crash (use attributed-string IPA, not KVC setValue); letter completion now fires via `TracingEngine.onComplete` (onChange on a @State-held ObservableObject never fired); stroke completes when the finger reaches its final stretch within tolerance.

## Not yet specified

- App architecture & local persistence model (profiles, progress, rewards storage — SwiftData?) — graduates once the difficulty ladder (0003) and onboarding (0006) fix what data exists.
- Progression rules: when/how a profile levels up within the 2–8 framework; how the app adapts difficulty.
- Scribble/free-play mode design for the 2-year-old band.
- App icon (name settled: MeesterSchrift).
- Usability sessions with the kids: how to run them, what to observe (once a prototype exists).
- 7–8 age-band content: the framework must accommodate it, but no content is designed yet.
- Audio asset production: which praise phrases to record, klank recordings for the letters, and the parent-recording stretch flow (decided *how* in 0008; the assets themselves are build work).
- Letter stroke-data authoring: the ~60–80 hand-authored path assets per 0001 are build work; how to review/validate them against blokschrift conventions is still undesigned.

## Out of scope

- App Store release, monetization, ads, analytics — personal family app.
- Android / iPhone versions, Apple Pencil support.
- iCloud sync, accounts, multi-device.
- Parent-editable word lists (revisit later if the fixed set proves limiting).
