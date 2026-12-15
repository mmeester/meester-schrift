import Foundation
import AVFoundation

final class SpeechService {
    static let shared = SpeechService()

    private let synth = AVSpeechSynthesizer()
    var enabled = true

    private let praisePhrases = [
        "Goed gedaan!", "Super!", "Wat knap!", "Heel goed!",
        "Knap hoor!", "Prima!", "Geweldig!", "Wat een topper!"
    ]

    /// Dutch klanken (phonemes) per letter, IPA notation (ticket 0008: klanken, not letternamen).
    private let klanken: [Character: String] = [
        "A": "ɑ", "B": "b", "C": "k", "D": "d", "E": "e", "F": "f", "G": "x",
        "H": "h", "I": "i", "J": "j", "K": "k", "L": "l", "M": "m", "N": "n",
        "O": "o", "P": "p", "Q": "k", "R": "r", "S": "s", "T": "t", "U": "y",
        "V": "v", "W": "w", "X": "ks", "Y": "ɛi", "Z": "z"
    ]

    private func nlVoice() -> AVSpeechSynthesisVoice? {
        AVSpeechSynthesisVoice(language: "nl-NL")
            ?? AVSpeechSynthesisVoice.speechVoices().first { $0.language.hasPrefix("nl") }
    }

    func speak(_ text: String) {
        guard enabled, !text.isEmpty else { return }
        let u = AVSpeechUtterance(string: text)
        if let voice = nlVoice() { u.voice = voice }
        u.rate = 0.42
        u.pitchMultiplier = 1.2
        synth.speak(u)
    }

    /// Speak one letter's klank using IPA notation (falls back to the letter itself).
    func klank(for char: Character) {
        guard enabled else { return }
        let up = Character(String(char).uppercased())
        if up == "Ĳ" {
            speakIPA("ɛi")
            return
        }
        if let ipa = klanken[up] {
            speakIPA(ipa)
        } else {
            speak(String(up).lowercased())
        }
    }

    func praise() {
        speak(praisePhrases.randomElement() ?? "Goed gedaan!")
    }

    private func speakIPA(_ ipa: String) {
        let u = AVSpeechUtterance(string: "[[\(ipa)]]")
        if let voice = nlVoice() { u.voice = voice }
        u.rate = 0.42
        u.setValue(ipa, forKey: AVSpeechSynthesisIPANotationAttribute)
        synth.speak(u)
    }
}
