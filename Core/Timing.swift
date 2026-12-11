import Foundation

/// The parts of one name, in the order they sound.
enum Phase: Equatable {
    case title
    case listen
    case repeating(Int)   // 1, 2, 3 ...
    case meaning
    case pause
}

struct Segment: Equatable {
    let phase: Phase
    let start: Double
    let duration: Double
    /// The sound file for this part, if it has one.
    let clip: String?
    /// True when the soft bell sounds at the start of this part.
    let bell: Bool
    var end: Double { start + duration }
}

/// One name as one unbroken stretch of audio time.
struct NamePlan: Equatable {
    let segments: [Segment]
    var total: Double { segments.last?.end ?? 0 }
    func start(of phase: Phase) -> Double? { segments.first { $0.phase == phase }?.start }
    func segment(at time: Double) -> Segment? { segments.last { $0.start <= time } }
}

enum Timing {
    /// The bell sounds first; the spoken title begins this long after it.
    static let titleLead = 0.9
    static let titleTail = 0.6
    static let titleSilent = 2.5

    /// The silent time for one repeat.
    static func slot(clip: Double, pace: Pace) -> Double {
        max(AppConfig.shortestSlot, clip * pace.factor)
    }

    /// - Parameters:
    ///   - leadDuration: length of the first clip (the name, or the short line in "My language only").
    ///   - meaningDuration: length of the short line clip, when it is spoken after the repeats.
    ///   - titleDuration: length of the spoken category title; 0 when the title has no clip yet.
    ///   - repeats: 0 is "Listen only".
    static func plan(item: QueueItem, leadDuration: Double, meaningDuration: Double?, titleClip: String? = nil,
                     titleDuration: Double = 0, repeats: Int, pace: Pace, bell: Bool) -> NamePlan {
        var segments: [Segment] = []
        var t = 0.0
        func add(_ phase: Phase, _ d: Double, clip: String? = nil, bell: Bool = false) {
            segments.append(Segment(phase: phase, start: t, duration: d, clip: clip, bell: bell))
            t += d
        }
        if item.startsCategory {
            let d = titleClip == nil ? titleSilent : titleLead + titleDuration + titleTail
            add(.title, d, clip: titleClip, bell: bell)
        }
        add(.listen, leadDuration, clip: item.leadClip)
        if repeats > 0 {
            let s = slot(clip: leadDuration, pace: pace)
            for n in 1...repeats { add(.repeating(n), s, bell: bell) }
        }
        if let m = item.meaningClip, let d = meaningDuration { add(.meaning, d, clip: m) }
        add(.pause, AppConfig.pauseAfterName)
        return NamePlan(segments: segments)
    }
}
