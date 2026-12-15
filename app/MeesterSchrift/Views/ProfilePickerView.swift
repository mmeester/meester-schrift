import SwiftUI

struct ProfilePickerView: View {
    @EnvironmentObject var store: AppStore
    @State private var showGate = false

    var body: some View {
        ZStack {
            Color.green.opacity(0.12).ignoresSafeArea()
            VStack(spacing: 28) {
                Text("Wie ben jij?")
                    .font(.largeTitle.bold())
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 140))], spacing: 20) {
                    ForEach(store.profiles) { p in
                        Button {
                            store.activeProfileId = p.id
                            store.save()
                        } label: {
                            VStack(spacing: 8) {
                                Text(p.avatar).font(.system(size: 56))
                                Text(p.name).font(.title2.bold())
                                Text("\(p.age) jaar").font(.subheadline).foregroundStyle(.secondary)
                            }
                            .frame(width: 160, height: 170)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                            .shadow(radius: 3)
                        }
                        .buttonStyle(.plain)
                    }
                    Button {
                        showGate = true
                    } label: {
                        VStack(spacing: 8) {
                            Text("➕").font(.system(size: 44))
                            Text("Nieuw profiel").font(.title3)
                        }
                        .frame(width: 160, height: 170)
                        .background(Color.white.opacity(0.6))
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .sheet(isPresented: $showGate) {
                ParentGateView(onSuccess: {
                    showGate = false
                    store.addProfile(name: "Kind \(store.profiles.count + 1)", age: 4, avatar: "🐼")
                }, onCancel: { showGate = false })
            }
        }
    }
}
