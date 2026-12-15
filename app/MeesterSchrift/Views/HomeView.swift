import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: AppStore
    @State private var showNameExercise = false
    @State private var wordToTrace: String? = nil
    @State private var showAlbum = false
    @State private var showSettings = false
    @State private var showGate = false

    var profile: ChildProfile { store.activeProfile()! }
    var progress: Progress { store.progress(for: profile.id) }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .topTrailing) {
                Color.blue.opacity(0.08).ignoresSafeArea()
                VStack(spacing: 24) {
                    HStack {
                        Text("\(profile.avatar) Hoi \(profile.name)!")
                            .font(.largeTitle.bold())
                        Spacer()
                        Button { showAlbum = true } label: {
                            Label("\(progress.stickers) stickers", systemImage: "star.fill")
                                .font(.title3.bold())
                                .padding(10)
                                .background(Color.yellow.opacity(0.35))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }

                    CompanionView(celebrating: false)

                    Button {
                        showNameExercise = true
                    } label: {
                        Label("Oefen mijn naam: \(profile.name.uppercased())", systemImage: "pencil")
                            .font(.title2.bold())
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                    .buttonStyle(.plain)

                    Text("Kies een woord")
                        .font(.title3.bold())
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 130))], spacing: 14) {
                        ForEach(Words.starter, id: \.self) { word in
                            Button { wordToTrace = word } label: {
                                VStack(spacing: 4) {
                                    Text(word).font(.title.bold())
                                    if progress.completedWords.contains(word) {
                                        Text("⭐").font(.title3)
                                    }
                                }
                                .frame(width: 140, height: 90)
                                .background(progress.completedWords.contains(word) ? Color.green.opacity(0.35) : Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                                .shadow(radius: 2)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Spacer()

                    HStack {
                        Button { store.activeProfileId = nil; store.save() } label: {
                            Label("Wissel profiel", systemImage: "person.2")
                        }
                        .buttonStyle(.bordered)
                        Spacer()
                        Button { showGate = true } label: {
                            Label("Instellingen", systemImage: "gearshape")
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding()
            }
            .onAppear {
                // TEMP debug hook: MS_DEBUG_WORD=BAL opens that word's exercise directly
                if let w = ProcessInfo.processInfo.environment["MS_DEBUG_WORD"] {
                    wordToTrace = w
                }
            }
            .sheet(isPresented: $showNameExercise) {
                TraceExerciseView(word: profile.name.uppercased())
            }
            .sheet(item: Binding(get: { wordToTrace.map { WordID(id: $0) } }, set: { wordToTrace = $0?.id })) { w in
                TraceExerciseView(word: w.id)
            }
            .sheet(isPresented: $showAlbum) {
                StickerAlbumView()
            }
            .sheet(isPresented: $showGate) {
                ParentGateView(onSuccess: {
                    showGate = false
                    showSettings = true
                }, onCancel: { showGate = false })
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }

    private struct WordID: Identifiable { let id: String }
}
