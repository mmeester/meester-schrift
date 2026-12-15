# 0008 — Dutch audio: letter sounds, praise, and voice quality

## Question

For a Dutch-language SwiftUI iPad app that helps toddlers/preschoolers (groep 1-2, ~4 years old) trace their names and easy Dutch words:

1. Can `AVSpeechSynthesizer` with an `nl-NL` voice produce child-appropriate letter names, letter sounds ("klanken"), word pronunciations and praise phrases at acceptable quality, or is recorded audio needed? Which Dutch voices exist (Xander, Ellen, …), in which quality tiers, on which iOS versions — and how do we control pronunciation of single letters (letter name vs. letter sound; SSML vs. IPA attribute)?
2. In Dutch early literacy (groep 1-2), do children learn letter *sounds* (klanken) before letter *names* (letternamen)? What should a 4-year-old hear while tracing?
3. Is in-app parent recording of praise phrases (AVAudioRecorder → sandbox → AVAudioPlayer) feasible and worth it vs. TTS praise?

## Findings

### 1. AVSpeechSynthesizer with nl-NL

- `AVSpeechSynthesizer` (AVFAudio, available since iOS 7.0) speaks `AVSpeechUtterance` objects; voices are `AVSpeechSynthesisVoice` instances selected by BCP-47 language code (`"nl-NL"`) and enumerated at runtime with `AVSpeechSynthesisVoice.speechVoices()`. The voice roster is device- and iOS-version-dependent, so the app must query it at runtime and pick the best available `nl-NL` voice rather than hard-coding an identifier.
- Quality tiers (`AVSpeechSynthesisVoiceQuality`, iOS 9.0+): `.default` (compact, ships on-device), `.enhanced` and `.premium` (higher quality but **must be downloaded by the user**; enhanced voices can be 100 MB+, downloaded over Wi-Fi via Settings > Accessibility > Spoken Content/VoiceOver). Implication: TTS quality is only good if the user has downloaded an enhanced/premium voice; the default compact voice is noticeably robotic — a real caveat for a toddler-facing app.
- Dutch voices: for `nl-NL` the roster includes **Xander** (male, standard Netherlands Dutch/ABN) with compact/enhanced/premium variants and **Claire** (female, nl-NL); **Ellen is nl-BE (Belgian Dutch)**, not nl-NL, so it will not match `language == "nl-NL"`. Exact names/tiers vary across iOS versions — verify with `speechVoices()` filtered on `nl-NL`.
- Pronunciation control of single letters:
  - SSML is **not** supported by `AVSpeechSynthesizer` on iOS in the classic sense; an `AVSpeechUtterance.init(ssmlRepresentation:)` initializer exists only from **iOS 16.0+** (macOS 13+), and support is limited — do not rely on full SSML.
  - The reliable iOS mechanism is the **`AVSpeechSynthesisIPANotationAttribute`** (iOS 10+): set an attributed string on the utterance (`attributedSpeechString`) and attach an IPA string to the letter's range to force the pronunciation — e.g. letter "b" with IPA `/beː/` is heard as the letter *name* "bee", while plain "b" in word context is read as the *klank* /b/.
  - Practical trick for letter names without IPA: spelled-out repetition with pauses. Caveat: single-letter behavior differs per voice/quality tier and must be verified on-device; isolated phonemes ("klanken") from compact voices are especially inconsistent.
- For whole words and short praise phrases, nl-NL TTS (especially enhanced/premium Xander) is intelligible and child-appropriate in content, but intonation of praise ("Goed zo!") sounds synthetic; isolated letter sounds are the weakest point. Recorded audio is the quality benchmark here.

### 2. Klanken before letternamen (groep 1-2 didactics)

- SLO (the Dutch institute for curriculum development), TULE elaboration of **kerndoel 4** (Nederlands, "voorbereiding op technisch lezen"), groep 1-2: *taalbewustzijn* (words in sentences, dividing words into klankgroepen, rhyming), **distinguishing fonemen as the smallest sound units** ("zoals bij p-e-n"), and the **alfabetisch principe** — discovering that words are built from klanken and that letters correspond to those klanken. Only in groep 3-4 is **"fonetisch benoemen van de letters"** added, together with decoding klankzuivere words. Kerndoel 12 lists the groep 1-2 meta-language: *letter, klank, woord*.
- Dutch reading methods in groep 3 follow the **klankzuivere benadering** (e.g. Veilig Leren Lezen): children first learn the *klank* of each letter and learn to "hakken en plakken" (segment/blend sounds); letter *names* come later. The letter-name-based approach (letterbenoemend, e.g. Methode De Haan) is not the standard in Dutch schools.
- Implication for the app: a 4-year-old tracing their name should hear the **klank per letter/stroke** (e.g. /m/ for "m"), not the letter name. Letter names can be offered as a later/optional mode.

### 3. Parent-recorded praise phrases (AVAudioRecorder)

- Fully feasible with stock APIs: `AVAudioRecorder` (iOS 3.0+) records to a file URL in the app sandbox (e.g. `.m4a` container with AAC, via `AVFormatIDKey`/`AVEncoderAudioQualityKey` settings); playback with `AVAudioPlayer` (iOS 2.2+). Configure `AVAudioSession` with category `.playAndRecord`/`.record`.
- Permission flow is mandatory: add **`NSMicrophoneUsageDescription`** to Info.plist (required since iOS 10 — the app crashes without it) and call `AVAudioSession.requestRecordPermission` to trigger the system prompt.
- Pitfalls: handle audio-session interruptions (incoming call, other audio) via `AVAudioSession` notifications/delegate and consider `.duckOthers`; recordings accumulate in the sandbox so old takes must be cleaned up; pick a fixed format (AAC in .m4a) for small files; no background recording. Overall this is a small, well-documented feature — simple and worth doing.

## Recommendation

- **Praise phrases: recorded audio.** Ship a small set of professionally/parent-quality recorded Dutch praise phrases as bundled audio files, and add **in-app parent recording as a stretch goal** (AVAudioRecorder → sandbox `.m4a` → AVAudioPlayer, with `NSMicrophoneUsageDescription` + `requestRecordPermission`, interruption handling and cleanup). TTS praise sounds synthetic and adds little warmth.
- **Klanken and word pronunciations: recorded audio first, TTS as fallback.** Ship short recorded audio per klank (26 Dutch letter sounds) and per word for the tracing flow, because compact-voice TTS renders isolated phonemes inconsistently and premium voices require a user download. If a recording is missing, fall back to `AVSpeechSynthesizer` with the best available `nl-NL` voice (prefer `.premium`/`.enhanced` Xander if downloaded, else `.default`), using `AVSpeechSynthesisIPANotationAttribute` to force letter-name pronunciations where needed (SSML is not a reliable option below iOS 16).
- **Use klanken, not letternamen, for the 4-year-old** tracing their name — one klank per letter/stroke — consistent with SLO kerndoel 4 (groep 1-2: alfabetisch principe, fonemen) and the klankzuivere reading tradition; expose letter names only as a later/optional mode.

## Sources

- AVSpeechSynthesizer | Apple Developer Documentation — https://developer.apple.com/documentation/avfaudio/avspeechsynthesizer
- AVSpeechSynthesisVoice | Apple Developer Documentation — https://developer.apple.com/documentation/avfaudio/avspeechsynthesisvoice
- AVSpeechSynthesisVoiceQuality (default / enhanced / premium; iOS 9.0+) — https://developer.apple.com/documentation/avfaudio/avspeechsynthesisvoicequality
- AVSpeechUtterance (incl. `init(ssmlRepresentation:)`, iOS 16.0+) — https://developer.apple.com/documentation/avfaudio/avspeechutterance
- AVSpeechSynthesisIPANotationAttribute (IPA pronunciation control, iOS 10+) — https://developer.apple.com/documentation/avfaudio/avspeechsynthesisipanotationattribute
- Adjust voice and speed for VoiceOver and Speak Screen (enhanced voices 100 MB+, Wi-Fi download) — https://support.apple.com/en-us/111798
- Apple Developer Forums: default voice per language / nl-NL voice roster (Xander; Ellen is nl-BE) — https://developer.apple.com/forums/thread/109572
- SLO, TULE bij kerndoel 4 Nederlands (groep 1-2: taalbewustzijn, fonemen, alfabetisch principe; groep 3-4: fonetisch benoemen van letters) — https://www.slo.nl/thema/meer/tule/nederlands/kerndoel-4-0/
- SLO, TULE bij kerndoel 12 (groep 1-2 meta-begrippen: letter, klank, woord) — https://www.slo.nl/thema/meer/tule/nederlands/kerndoel-12/
- SLO leerstoflijnen begrippenlijst (begrippen beginnende geletterdheid) — https://www.slo.nl/publish/pages/2926/leerstoflijnen-begrippenlijst-taalverzorging.pdf
- Klankzuivere benadering in groep 3 (klanken eerst, letternaam later; hakken en plakken) — https://www.zwijsen.nl/leren-lezen/leren-lezen-in-groep-3/ and https://delubas.nl/kennis-en-inspiratie/letters-en-klanken-de-verborgen-uitdaging-in-groep-3
- Methode De Haan (letterbenoemend, niet standaard) — https://nl.wikipedia.org/wiki/Methode_De_Haan
- AVAudioRecorder | Apple Developer Documentation — https://developer.apple.com/documentation/avfaudio/avaudiorecorder
- AVAudioPlayer | Apple Developer Documentation — https://developer.apple.com/documentation/avfaudio/avaudioplayer
- AVAudioSession | Apple Developer Documentation — https://developer.apple.com/documentation/avfaudio/avaudiosession
- NSMicrophoneUsageDescription (required Info.plist key since iOS 10) — https://developer.apple.com/documentation/bundleresources/information-property-list/nsmicrophoneusagedescription
- Requesting authorization to capture and save media — https://developer.apple.com/documentation/avfoundation/requesting-authorization-to-capture-and-save-media
- Stack Overflow: IPA attribute for letter-name pronunciation with AVSpeechUtterance — https://stackoverflow.com/questions/55009246/text-to-speech-conversion-in-swift-4
