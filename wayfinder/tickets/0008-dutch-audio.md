---
type: research
status: closed
blocked-by:
---

# 0008 — Dutch audio: letter sounds, praise, and voice quality

## Question

What audio does the app need and how do we get it? Research: Can AVSpeechSynthesizer with nl-NL produce child-appropriate letter names/sounds, word pronunciations, and praise phrases — and is the quality good enough, or do we need recorded audio? Also: letter *sounds* vs letter *names* in Dutch early-literacy teaching (klanken vs letternameen) and which the app should use; and the option of the parent recording praise in their own voice. Recommend an approach.

## Resolution

Resolved by research; full write-up in [findings/0008-dutch-audio.md](../findings/0008-dutch-audio.md).

- **Praise: recorded audio** bundled with the app; in-app parent recording (`AVAudioRecorder` → `.m4a` → `AVAudioPlayer`, needs `NSMicrophoneUsageDescription`) as a stretch goal. TTS praise sounds synthetic.
- **Klanken & words: recorded first, TTS fallback.** Compact `nl-NL` voices render isolated phonemes inconsistently; enhanced/premium voices (Xander) need a user download. Fallback: `AVSpeechSynthesizer` with the best runtime-discovered `nl-NL` voice, forcing pronunciation via `AVSpeechSynthesisIPANotationAttribute` (SSML unreliable below iOS 16).
- **Use klanken, not letternamen, for the 4-year-old** — one klank per letter/stroke — per SLO kerndoel 4 (groep 1–2: alfabetisch principe, fonemen) and the klankzuivere tradition; letter names only as a later optional mode.
