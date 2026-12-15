import SwiftUI

struct StickerAlbumView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    var profile: ChildProfile { store.activeProfile()! }
    var progress: Progress { store.progress(for: profile.id) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Stickerboek van \(profile.name) \(profile.avatar)")
                        .font(.largeTitle.bold())
                    if progress.stickers == 0 {
                        Text("Nog geen stickers — oefen een woordje! ⭐")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 14) {
                            ForEach(0..<progress.stickers, id: \.self) { i in
                                Text(Stickers.sticker(at: i))
                                    .font(.system(size: 56))
                                    .frame(width: 90, height: 90)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 18))
                                    .shadow(radius: 2)
                            }
                        }
                    }
                    if !progress.completedWords.isEmpty {
                        Text("Woorden geleerd: " + progress.completedWords.joined(separator: ", "))
                            .font(.title3)
                    }
                }
                .padding()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Klaar") { dismiss() }
                }
            }
        }
    }
}
