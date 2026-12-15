import Foundation
import CoreGraphics

/// Resamples a polyline to `count` roughly equidistant points (arc-length based).
func resample(_ points: [CGPoint], count: Int = 80) -> [CGPoint] {
    guard points.count >= 2 else { return points }
    var cum: [CGFloat] = [0]
    for i in 1..<points.count {
        cum.append(cum.last! + points[i].distance(to: points[i - 1]))
    }
    let total = cum.last! 
    guard total > 0 else { return points }
    var out: [CGPoint] = []
    var seg = 0
    for k in 0..<count {
        let target = total * CGFloat(k) / CGFloat(count - 1)
        while seg < cum.count - 2 && cum[seg + 1] < target { seg += 1 }
        let t = (target - cum[seg]) / max(cum[seg + 1] - cum[seg], 0.0001)
        out.append(CGPoint(
            x: points[seg].x + (points[seg + 1].x - points[seg].x) * t,
            y: points[seg].y + (points[seg + 1].y - points[seg].y) * t
        ))
    }
    return out
}

extension CGPoint {
    func distance(to other: CGPoint) -> CGFloat {
        hypot(x - other.x, y - other.y)
    }
}

struct SampledStroke {
    let points: [CGPoint]

    /// Returns (distance, nearest sample index) from p to the polyline.
    func nearest(to p: CGPoint) -> (CGFloat, Int) {
        var best = CGFloat.greatestFiniteMagnitude
        var bestIdx = 0
        for (i, q) in points.enumerated() {
            let d = p.distance(to: q)
            if d < best { best = d; bestIdx = i }
        }
        return (best, bestIdx)
    }

    func distance(to p: CGPoint) -> CGFloat {
        guard points.count >= 2 else { return p.distance(to: points.first ?? p) }
        var best = CGFloat.greatestFiniteMagnitude
        for i in 1..<points.count {
            let a = points[i - 1], b = points[i]
            let abx = b.x - a.x, aby = b.y - a.y
            let len2 = abx * abx + aby * aby
            let t = len2 > 0 ? max(0, min(1, ((p.x - a.x) * abx + (p.y - a.y) * aby) / len2)) : 0
            let proj = CGPoint(x: a.x + abx * t, y: a.y + aby * t)
            best = min(best, p.distance(to: proj))
        }
        return best
    }
}

/// Tracing state machine for one letter. Coordinates are in the unit square (y down).
final class TracingEngine: ObservableObject {
    let glyph: LetterGlyph
    let tolerance: CGFloat
    let coverageNeeded: CGFloat
    let lenient: Bool

    @Published var strokeIndex = 0
    @Published var strokeProgress: CGFloat = 0
    @Published var isComplete = false
    /// Incremented (throttled) to tell the view to redraw; the points themselves
    /// are a plain var so a fast finger doesn't republish hundreds of times/sec.
    @Published var drawTick = 0
    var userPoints: [CGPoint] = []

    /// Called once when the letter is fully traced. Dispatched async so it never
    /// runs inside a SwiftUI gesture callback (which can freeze the UI).
    var onComplete: (() -> Void)?
    private var didComplete = false

    private let strokes: [SampledStroke]
    private var covered: [Bool]
    private var coveredCount = 0
    private var dragLength: CGFloat = 0
    private var lastPoint: CGPoint?

    init(glyph: LetterGlyph, tolerance: CGFloat, coverageNeeded: CGFloat, lenient: Bool) {
        self.glyph = glyph
        self.tolerance = tolerance
        self.coverageNeeded = coverageNeeded
        self.lenient = lenient
        self.strokes = glyph.points.map { SampledStroke(points: resample($0)) }
        self.covered = Array(repeating: false, count: strokes.first?.points.count ?? 0)
    }

    func addPoint(_ p: CGPoint) {
        guard !isComplete else { return }
        if let last = lastPoint { dragLength += p.distance(to: last) }
        lastPoint = p
        userPoints.append(p)
        // throttle republishing: every 4th point is enough for a smooth line
        if userPoints.count % 4 == 0 { drawTick += 1 }

        if lenient {
            // Age 2-3: a wild but non-trivial scribble passes the letter.
            if dragLength > 0.6 {
                isComplete = true
                strokeProgress = 1
            }
            return
        }

        let s = strokes[strokeIndex]
        let dist = s.distance(to: p)
        guard dist <= tolerance else { return }
        let (_, idx) = s.nearest(to: p)
        // Mark only the samples actually within tolerance of this finger point.
        for (i, q) in s.points.enumerated() where !covered[i] {
            if p.distance(to: q) <= tolerance {
                covered[i] = true
                coveredCount += 1
            }
        }
        strokeProgress = CGFloat(coveredCount) / CGFloat(max(covered.count, 1))
        // Reaching the final stretch of the stroke (within tolerance) finishes it.
        // This is the ONLY way a stroke advances in non-lenient mode — a coverage
        // percentage alone would move on before the letter is visually finished,
        // while a too-strict end check left kids stuck at ~90%.
        let endThreshold = Int(Double(covered.count) * 0.85)
        if idx >= endThreshold || strokeProgress >= 0.99 {
            for i in 0..<covered.count where !covered[i] {
                covered[i] = true
                coveredCount += 1
            }
            strokeProgress = 1
            advance()
        }
    }

    func endStroke() {
        lastPoint = nil
        drawTick += 1
    }

    private func advance() {
        if strokeIndex < strokes.count - 1 {
            strokeIndex += 1
            covered = Array(repeating: false, count: strokes[strokeIndex].points.count)
            coveredCount = 0
            strokeProgress = 0
        } else {
            isComplete = true
            strokeProgress = 1
            if !didComplete {
                didComplete = true
                let cb = onComplete
                DispatchQueue.main.async { cb?() }
            }
        }
    }
}
