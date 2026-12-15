import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        Group {
            if store.profiles.isEmpty {
                OnboardingView()
            } else if store.activeProfile() == nil {
                ProfilePickerView()
            } else {
                HomeView()
            }
        }
        .onAppear {
            SpeechService.shared.enabled = store.soundOn
        }
        .onChange(of: store.soundOn) { _, on in
            SpeechService.shared.enabled = on
        }
    }
}
