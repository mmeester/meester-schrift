import SwiftUI

/// One letter: guide animation, finger tracing with age-tuned tolerance, klank on completion.
struct LetterCanvasView: View {
    let glyph: LetterGlyph
    @ObservedObject var engine: TracingEngine
    var lineWidth: CGFloat = 26

    @State private var demoProgress: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height) * 0.92
            let origin = CGPoint(
                x: (geo.size.width - side) / 2,
                y: (geo.size.height - side) / 2
            )
            ZStack {
                // faint full-letter guide
                ForEach(0..<glyph.strokes.count, id: \.self) { i in
                    StrokeShape(points: glyph.points[i], side: side, origin: origin, lineWidth: lineWidth)
                        .stroke(Color.gray.opacity(0.18), style: strokeStyle)
                }
                // already-traced strokes
                ForEach(0..<min(engine.strokeIndex, glyph.strokes.count), id: \.self) { i in
                    StrokeShape(points: glyph.points[i], side: side, origin: origin, lineWidth: lineWidth)
                        .stroke(Color.blue.opacity(0.85), style: strokeStyle)
                }
                // current stroke: demo animation + user coverage
                if engine.strokeIndex < glyph.strokes.count {
                    StrokeShape(points: glyph.points[engine.strokeIndex], side: side, origin: origin, lineWidth: lineWidth)
                        .trim(from: 0, to: demoProgress)
                        .stroke(Color.orange.opacity(0.55), style: strokeStyle)
                    StrokeShape(points: glyph.points[engine.strokeIndex], side: side, origin: origin, lineWidth: lineWidth)
                        .trim(from: 0, to: max(engine.strokeProgress, 0.001))
                        .stroke(Color.green, style: strokeStyle)
                }
                // the child's finger path
                UserPath(points: engine.userPoints, side: side, origin: origin, lineWidth: lineWidth * 0.55)
                    .stroke(Color.purple.opacity(0.9), style: StrokeStyle(lineWidth: lineWidth * 0.55, lineCap: .round, lineJoin: .round))
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 2)
                    .onChanged { v in
                        engine.addPoint(normalize(v.location, origin: origin, side: side))
                    }
                    .onEnded { _ in engine.endStroke() }
            )
            .onAppear { replayDemo() }
            .onChange(of: engine.strokeIndex) { _, _ in replayDemo() }
        }
    }

    var strokeStyle: StrokeStyle {
        StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
    }

    func replayDemo() {
        demoProgress = 0
        withAnimation(.easeInOut(duration: 1.1)) { demoProgress = 1 }
    }

    func normalize(_ p: CGPoint, origin: CGPoint, side: CGFloat) -> CGPoint {
        CGPoint(x: (p.x - origin.x) / side, y: (p.y - origin.y) / side)
    }
}

private struct StrokeShape: Shape {
    let points: [CGPoint]
    let side: CGFloat
    let origin: CGPoint
    let lineWidth: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let scaled = points.map { CGPoint(x: origin.x + $0.x * side, y: origin.y + $0.y * side) }
        guard let first = scaled.first else { return path }
        path.move(to: first)
        for p in scaled.dropFirst() { path.addLine(to: p) }
        return path
    }
}

private struct UserPath: Shape {
    let points: [CGPoint]
    let side: CGFloat
    let origin: CGPoint
    let lineWidth: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let scaled = points.map { CGPoint(x: origin.x + $0.x * side, y: origin.y + $0.y * side) }
        guard let first = scaled.first else { return path }
        path.move(to: first)
        for p in scaled.dropFirst() { path.addLine(to: p) }
        return path
    }
}
