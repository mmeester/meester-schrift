import Foundation

enum Words {
    /// Starter set: 2-4 letters, klankzuiver, familiar objects (ticket 0007).
    static let starter: [String] = ["MAMA", "PAPA", "BAL", "KAT", "VIS", "HOND", "BOEK", "HUIS"]
}

enum Stickers {
    static let pool = ["⭐", "🐶", "🌈", "🍎", "🚗", "🐝", "🌸", "🦋", "⚽", "🎈"]

    static func sticker(at index: Int) -> String {
        pool[index % pool.count]
    }
}
