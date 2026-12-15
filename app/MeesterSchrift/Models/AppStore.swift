import Foundation
import Combine

struct ChildProfile: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var age: Int
    var avatar: String // emoji

    init(id: UUID = UUID(), name: String, age: Int, avatar: String) {
        self.id = id
        self.name = name
        self.age = age
        self.avatar = avatar
    }
}

struct Progress: Codable, Equatable {
    var stickers: Int = 0
    var completedWords: [String] = []
    var completedLetters: [String] = []
}

private struct PersistedState: Codable {
    var profiles: [ChildProfile] = []
    var progress: [String: Progress] = [:]
    var soundOn: Bool = true
}

final class AppStore: ObservableObject {
    @Published var profiles: [ChildProfile] = []
    @Published var progress: [String: Progress] = [:]
    @Published var soundOn: Bool = true
    @Published var activeProfileId: UUID?

    private let fileURL: URL

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.fileURL = docs.appendingPathComponent("meester-schrift-state.json")
        load()
    }

    // MARK: - Persistence

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let state = try? JSONDecoder().decode(PersistedState.self, from: data) else { return }
        self.profiles = state.profiles
        self.progress = state.progress
        self.soundOn = state.soundOn
    }

    func save() {
        let state = PersistedState(profiles: profiles, progress: progress, soundOn: soundOn)
        if let data = try? JSONEncoder().encode(state) {
            try? data.write(to: fileURL)
        }
    }

    // MARK: - Profiles

    func addProfile(name: String, age: Int, avatar: String) {
        let p = ChildProfile(name: name.trimmingCharacters(in: .whitespacesAndNewlines), age: age, avatar: avatar)
        profiles.append(p)
        progress[p.id.uuidString] = Progress()
        activeProfileId = p.id
        save()
    }

    func deleteProfile(_ id: UUID) {
        profiles.removeAll { $0.id == id }
        progress[id.uuidString] = nil
        if activeProfileId == id { activeProfileId = profiles.first?.id }
        save()
    }

    func updateAge(_ age: Int, for id: UUID) {
        if let i = profiles.firstIndex(where: { $0.id == id }) {
            profiles[i].age = age
            save()
        }
    }

    func activeProfile() -> ChildProfile? {
        profiles.first { $0.id == activeProfileId }
    }

    // MARK: - Progress

    func progress(for id: UUID) -> Progress {
        progress[id.uuidString] ?? Progress()
    }

    func addSticker(to id: UUID) {
        var p = progress[id.uuidString] ?? Progress()
        p.stickers += 1
        progress[id.uuidString] = p
        save()
    }

    func markWordCompleted(_ word: String, letter: String, to id: UUID) {
        var p = progress[id.uuidString] ?? Progress()
        if !p.completedWords.contains(word) { p.completedWords.append(word) }
        if !p.completedLetters.contains(letter) { p.completedLetters.append(letter) }
        progress[id.uuidString] = p
        save()
    }

    func resetProgress(for id: UUID) {
        progress[id.uuidString] = Progress()
        save()
    }

    // MARK: - Difficulty tuning per age band

    /// Allowed distance off-path, in unit-square coordinates.
    func tolerance(for age: Int) -> CGFloat {
        switch age {
        case 2...3: return 0.20
        case 4...5: return 0.13
        default:    return 0.09
        }
    }

    /// Fraction of the current stroke that must be covered to advance.
    func coverageNeeded(for age: Int) -> CGFloat {
        switch age {
        case 2...3: return 0.45
        case 4...5: return 0.70
        default:    return 0.85
        }
    }

    /// Age 2: free scribble — any sufficiently long drag passes.
    func isLenient(age: Int) -> Bool { age <= 3 }
}
