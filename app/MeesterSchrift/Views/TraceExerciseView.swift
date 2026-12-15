import SwiftUI

struct TraceExerciseView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let word: String
    @State private var letterIndex = 0
    @State private var engine: TracingEngine? = nil
    @State private var celebrated = false

    private var glyphs: [LetterGlyph] { StrokeData.glyphs(for: word) }
    private var profile: ChildProfile { store.activeProfile()! }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.blue.opacity(0.08).ignoresSafeArea()
                VStack(spacing: 12) {
                    // word progress
                    HStack(spacing: 10) {
                        ForEach(Array(word.uppercased().enumerated()), id: \.offset) { i, ch in
                            let done = i < letterIndex
                            Text(String(ch))
                                .font(.title2.bold())
                                .frame(width: 44, height: 44)
                                .background(done ? Color.green : Color.white)
                                .foregroundStyle(done ? .white : .primary)
                                .clipShape(Circle())
                        }
                    }

                    if let glyph = currentGlyph, let engine = engine {
                        LetterCanvasView(glyph: glyph, engine: engine)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        Text("Deze letter zit er nog niet in 🤷")
                            .font(.title2)
                    }

                    HStack(spacing: 20) {
                        Button {
                            engine = makeEngine()
                        } label: {
                            Label("Nog eens", systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(.bordered)
                        Button {
                            if let g = currentGlyph { SpeechService.shared.klank(for: Character(g.char)) }
                        } label: {
                            Label("Hoor de klank", systemImage: "speaker.wave.2")
                        }
                        .buttonStyle(.bordered)
                    }
                    CompanionView(celebrating: celebrated)
                        .frame(height: 90)
                }
                .padding()
            }
            .navigationTitle(word.capitalized)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Terug") { dismiss() }
                }
            }
            .onAppear {
                engine = makeEngine()
                // TEMP debug hook: MS_DEBUG_TRACE=1 auto-traces the current letter
                if ProcessInfo.processInfo.environment["MS_DEBUG_TRACE"] == "1" {
                    // simulate a real 60Hz finger drag through the current letter's strokes
                    var queue: [CGPoint] = []
                    var qi = 0
                    var lastLetter = -1
                    func tick() {
                        guard let e = engine else { return }
                        if letterIndex != lastLetter {
                            lastLetter = letterIndex
                            queue = (currentGlyph?.points ?? []).flatMap { resample($0, count: 120) }
                            qi = 0
                        }
                        if qi < queue.count {
                            let end = min(qi + 5, queue.count)
                            for p in queue[qi..<end] { e.addPoint(p) }
                            qi = end
                            e.endStroke()
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.016) { tick() }
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { tick() }
                }
            }
        }
    }

    private var currentGlyph: LetterGlyph? {
        guard !glyphs.isEmpty, letterIndex < glyphs.count else { return nil }
        return glyphs[letterIndex]
    }

    private func makeEngine() -> TracingEngine {
        guard let g = currentGlyph else {
            return TracingEngine(glyph: LetterGlyph(char: "?", strokes: []), tolerance: 0.2, coverageNeeded: 0.5, lenient: true)
        }
        let e = TracingEngine(
            glyph: g,
            tolerance: store.tolerance(for: profile.age),
            coverageNeeded: store.coverageNeeded(for: profile.age),
            lenient: store.isLenient(age: profile.age)
        )
        e.onComplete = { [self] in handleLetterComplete() }
        return e
    }

    private func handleLetterComplete() {
        guard let g = currentGlyph else { return }
        SpeechService.shared.klank(for: Character(g.char))
        store.markWordCompleted(word, letter: g.char, to: profile.id)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            if letterIndex < glyphs.count - 1 {
                letterIndex += 1
                engine = makeEngine()
            } else {
                // whole word done: sticker + praise + celebration
                store.addSticker(to: profile.id)
                SpeechService.shared.praise()
                celebrated = true
            }
        }
    }
}
