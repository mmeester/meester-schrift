import SwiftUI

struct CompanionView: View {
    var celebrating: Bool
    @State private var bounce = false

    var body: some View {
        Text("🐻")
            .font(.system(size: 64))
            .scaleEffect(bounce ? 1.25 : 1.0)
            .rotationEffect(.degrees(bounce ? -6 : 6))
            .onAppear {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    bounce = true
                }
            }
            .onChange(of: celebrating) { _, c in
                if c {
                    SpeechService.shared.speak("Ik ben trots op je!")
                }
            }
    }
}
