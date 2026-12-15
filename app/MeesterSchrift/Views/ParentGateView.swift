import SwiftUI

/// Press-and-hold 3s + random math question (ticket 0006 decision).
struct ParentGateView: View {
    var onSuccess: () -> Void
    var onCancel: (() -> Void)? = nil

    @State private var holdProgress: CGFloat = 0
    @State private var showQuestion = false
    @State private var a = 0
    @State private var b = 0
    @State private var answer = ""
    @State private var attempts = 0
    @State private var failed = false

    var body: some View {
        ZStack {
            Color.orange.opacity(0.12).ignoresSafeArea()
            VStack(spacing: 32) {
                Text("Ouders only 👋")
                    .font(.largeTitle.bold())
                if !showQuestion {
                    holdButton
                } else if failed {
                    VStack(spacing: 16) {
                        Text("Probeer het nog eens!")
                            .font(.title2)
                        Button("Sluiten") { onCancel?() }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    questionView
                }
            }
            .padding()
        }
    }

    private var holdButton: some View {
        VStack(spacing: 16) {
            Text("Houd 3 seconden vast")
                .font(.title3)
            ZStack {
                Circle()
                    .stroke(Color.orange.opacity(0.3), lineWidth: 14)
                    .frame(width: 140, height: 140)
                Circle()
                    .trim(from: 0, to: holdProgress)
                    .stroke(Color.orange, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(-90))
                Text("👆").font(.system(size: 44))
            }
            .gesture(
                LongPressGesture(minimumDuration: 3)
                    .onChanged { _ in
                        withAnimation(.linear(duration: 3)) { holdProgress = 1 }
                    }
                    .onEnded { done in
                        if done { newQuestion() }
                    }
            )
            if let onCancel {
                Button("Annuleren") { onCancel() }.foregroundStyle(.secondary)
            }
        }
    }

    private var questionView: some View {
        VStack(spacing: 24) {
            Text("Reken uit: \(a) + \(b) = ?")
                .font(.system(size: 48, weight: .bold))
            Text(answer.isEmpty ? "…" : answer)
                .font(.system(size: 44, weight: .bold))
                .frame(minWidth: 120)
                .padding(.horizontal)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.4), lineWidth: 2))
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                ForEach(1...9, id: \.self) { n in
                    digitButton("\(n)") { answer.append("\(n)") }
                }
                digitButton("⌫") { if !answer.isEmpty { answer.removeLast() } }
                digitButton("0") { answer.append("0") }
                digitButton("OK") { check() }
            }
            .frame(maxWidth: 320)
        }
    }

    private func digitButton(_ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.title.bold())
                .frame(width: 88, height: 64)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(radius: 2)
        }
        .buttonStyle(.plain)
    }

    private func newQuestion() {
        a = Int.random(in: 2...9)
        b = Int.random(in: 2...9)
        answer = ""
        attempts = 0
        showQuestion = true
    }

    private func check() {
        if Int(answer) == a + b {
            onSuccess()
        } else {
            attempts += 1
            answer = ""
            if attempts >= 3 { failed = true }
        }
    }
}
