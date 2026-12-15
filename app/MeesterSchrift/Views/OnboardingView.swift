import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var store: AppStore
    @State private var gated = false
    @State private var name = ""
    @State private var age = 4
    @State private var avatar = "🦁"

    private let avatars = ["🦁", "🐘", "🦊", "🐼", "🐸", "🦄", "🐯", "🐵"]

    var body: some View {
        ZStack {
            Color.yellow.opacity(0.15).ignoresSafeArea()
            if !gated {
                ParentGateView(onSuccess: { gated = true })
            } else {
                VStack(spacing: 28) {
                    Text("Welkom bij MeesterSchrift! ✏️")
                        .font(.largeTitle.bold())
                        .multilineTextAlignment(.center)
                    Text("Voor wie gaan we oefenen?")
                        .font(.title2)

                    TextField("Naam", text: $name)
                        .font(.title)
                        .padding()
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .frame(maxWidth: 420)

                    Stepper("Leeftijd: \(age) jaar", value: $age, in: 2...8)
                        .font(.title3)
                        .frame(maxWidth: 420)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 12) {
                        ForEach(avatars, id: \.self) { av in
                            Button { avatar = av } label: {
                                Text(av).font(.system(size: 40))
                                    .frame(width: 72, height: 72)
                                    .background(avatar == av ? Color.orange.opacity(0.4) : Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Button("Aan de slag! 🎉") {
                        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        store.addProfile(name: name, age: age, avatar: avatar)
                    }
                    .font(.title2.bold())
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()
            }
        }
    }
}
