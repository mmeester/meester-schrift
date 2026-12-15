import Foundation
import CoreGraphics

struct LetterGlyph: Codable, Hashable, Identifiable {
    let char: String
    let strokes: [[CGPointCodable]]

    var id: String { char }

    var points: [[CGPoint]] {
        strokes.map { $0.map { $0.cgPoint } }
    }
}

struct CGPointCodable: Codable, Hashable {
    let x: Double
    let y: Double

    var cgPoint: CGPoint { CGPoint(x: x, y: y) }
    init(_ p: CGPoint) { self.x = p.x; self.y = p.y }
}

private struct LetterFile: Codable {
    let letters: [LetterGlyph]
}

enum StrokeData {
    private static var cache: [String: LetterGlyph] = [:]

    static func load() -> [String: LetterGlyph] {
        if !cache.isEmpty { return cache }
        guard let url = Bundle.main.url(forResource: "Letters", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let file = try? JSONDecoder().decode(LetterFile.self, from: data) else {
            return [:]
        }
        cache = Dictionary(uniqueKeysWithValues: file.letters.map { ($0.char, $0) })
        return cache
    }

    static func glyph(for char: Character) -> LetterGlyph? {
        let s = String(char).uppercased()
        let glyphs = load()
        if let g = glyphs[s] { return g }
        // Dutch IJ digraph
        if s == "Ĳ" || s == "IJ" { return glyphs["IJ"] }
        return nil
    }

    static func glyphs(for word: String) -> [LetterGlyph] {
        word.uppercased().compactMap { glyph(for: $0) }
    }
}
