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
            // TEMP debug hook: MS_DEBUG_SKIP=1 auto-creates/selects a profile (for simulator testing)
            if ProcessInfo.processInfo.environment["MS_DEBUG_SKIP"] == "1" {
                if store.profiles.isEmpty {
                    store.addProfile(name: "Debug", age: 4, avatar: "🦁")
                }
                if store.activeProfileId == nil {
                    store.activeProfileId = store.profiles.first?.id
                    store.save()
                }
            }
        }
        .onChange(of: store.soundOn) { _, on in
            SpeechService.shared.enabled = on
        }
    }
}
