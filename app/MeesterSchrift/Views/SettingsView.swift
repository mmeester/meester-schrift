import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var showAddProfile = false

    var body: some View {
        NavigationStack {
            List {
                Section("Profielen") {
                    ForEach(store.profiles) { p in
                        if let i = store.profiles.firstIndex(where: { $0.id == p.id }) {
                            VStack(alignment: .leading) {
                                Text("\(p.avatar) \(p.name)")
                                Stepper("Leeftijd: \(store.profiles[i].age) jaar",
                                        value: Binding(
                                            get: { store.profiles[i].age },
                                            set: { store.updateAge($0, for: p.id) }
                                        ), in: 2...8)
                                .font(.subheadline)
                            }
                        }
                        Button("Verwijder \(p.name)", role: .destructive) {
                            store.deleteProfile(p.id)
                        }
                    }
                    Button("Voeg profiel toe") { showAddProfile = true }
                }

                Section("Algemeen") {
                    Toggle("Geluid aan", isOn: Binding(
                        get: { store.soundOn },
                        set: { store.soundOn = $0; store.save() }
                    ))
                    if let id = store.activeProfileId {
                        Button("Reset voortgang", role: .destructive) {
                            store.resetProgress(for: id)
                        }
                    }
                }
            }
            .navigationTitle("Instellingen")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Klaar") { dismiss() }
                }
            }
            .sheet(isPresented: $showAddProfile) {
                ParentGateView(onSuccess: {
                    showAddProfile = false
                    store.addProfile(name: "Kind \(store.profiles.count + 1)", age: 4, avatar: "🦊")
                }, onCancel: { showAddProfile = false })
            }
        }
    }
}
