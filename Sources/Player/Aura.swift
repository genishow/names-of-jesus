import Foundation

/// What the light on the screen needs to know about the sound: when a name, a repeat or a meaning
/// began, and how loud the voice is right now. The player writes it; the drawing reads it once a frame.
/// It is not observed, so writing to it never redraws a screen by itself.
final class Aura {
    enum Kind { case name, repeatSlot, meaning }
    struct Mark {
        let time: Double
        let kind: Kind
        let length: Double
    }

    private(set) var marks: [Mark] = []
    /// The loudness of the voice, 0 to 1, written from the sound engine about ten times a second.
    var level: Float = 0
    private var shown: Double = 0
    private var shownAt: Double = 0

    func mark(_ kind: Kind, length: Double) {
        marks.append(Mark(time: Date().timeIntervalSinceReferenceDate, kind: kind, length: max(0.4, length)))
        if marks.count > 8 { marks.removeFirst(marks.count - 8) }
    }

    func clear() {
        marks.removeAll()
        level = 0
    }

    /// The loudness, smoothed so the light swells and settles instead of flickering.
    func voice(at t: Double) -> Double {
        if t != shownAt {
            shownAt = t
            let target = Double(level)
            shown += (target - shown) * (target > shown ? 0.30 : 0.10)
        }
        return min(1, max(0, shown))
    }

    /// 0 → 1 → 0 across the newest part of this kind, while it sounds.
    func swell(_ kind: Kind, at t: Double) -> Double {
        guard let m = marks.last(where: { $0.kind == kind }) else { return 0 }
        let d = t - m.time
        guard d > 0, d < m.length else { return 0 }
        return sin(Double.pi * d / m.length)
    }
}
