import Combine
import SwiftUI

/// The moving light of the app: the slow lights and rising sparks behind every screen, the rays of the
/// halo, the rings of the Play button. Everything here is slow. With Reduce Motion it stands still.
enum Motion {
    /// The tests draw one still moment, so the pictures are the same every time and the app is never "busy".
    static let frozen = Launch.isUITest || Launch.isUnitTest
    static let stillMoment: Double = 12
}

/// True for the parts of the app that lie hidden under the full screen player: their light rests.
private struct LightRestsKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var lightRests: Bool {
        get { self[LightRestsKey.self] }
        set { self[LightRestsKey.self] = newValue }
    }
}

/// A clock for slow, endless motion. It stands still with Reduce Motion, in tests, when the app is not in
/// front, and in Low Power Mode. `rate` is how many times a second it redraws: slow things need few.
struct SlowClock<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.lightRests) private var rests
    @State private var saving = ProcessInfo.processInfo.isLowPowerModeEnabled
    var rate: Double = 30
    @ViewBuilder var content: (Double) -> Content

    var body: some View {
        let still = Motion.frozen || reduceMotion
        TimelineView(.animation(minimumInterval: 1.0 / rate, paused: still || saving || rests || scenePhase != .active)) { timeline in
            content(still ? Motion.stillMoment : timeline.date.timeIntervalSinceReferenceDate)
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange).receive(on: DispatchQueue.main)) { _ in
            saving = ProcessInfo.processInfo.isLowPowerModeEnabled
        }
    }
}

extension Palette {
    var goldLight: Color { isNight ? Color(hex: 0xFFF0C0) : Color(hex: 0xB4863A) }
    var goldDeep: Color { isNight ? Color(hex: 0xD29A35) : Color(hex: 0x6E4A14) }
    /// The slow lights behind the screen.
    var lightA: Color { isNight ? Color(hex: 0x2C5BE0) : Color(hex: 0xFFC978) }
    var lightB: Color { isNight ? Color(hex: 0x1E3FA8) : Color(hex: 0xF7B79E) }
    var lightC: Color { isNight ? Color(hex: 0x22D3EE) : Color(hex: 0xF6D9A8) }
    var lightD: Color { isNight ? Color(hex: 0x8B5CF6) : Color(hex: 0xC9A6F0) }
    var lightE: Color { Color(hex: 0xF59E7A) }
    var candle: Color { Color(hex: 0xE9BE6A) }
    var spark: Color { isNight ? Color(hex: 0xF8E2A8) : Color(hex: 0xC9953C) }
    var star: Color { isNight ? Color.white : Color(hex: 0xB98A3E) }
    /// How strong the lights are. Dawn is a light page, so its lights are gentler.
    var lightStrength: Double { isNight ? 1.0 : 0.55 }
    /// The ring of gold, sky blue and violet that turns around the ball and the halo.
    var aura: [Color] {
        [Color(hex: 0xF3D07A), Color(hex: 0x5EE6FF), Color(hex: 0x9B8CFF), Color(hex: 0xF3D07A)]
    }
    var goldFill: LinearGradient {
        LinearGradient(colors: [goldLight, gold, goldDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// Everything that is drawn by hand: the sky behind every screen, the gold ball, the light around a name.
enum Sky {
    /// A fixed number from 0 to 1 for item `i`: the same every time, so nothing jumps.
    static func unit(_ i: Int, _ salt: Double) -> Double {
        let v = sin(Double(i) * 12.9898 + salt * 78.233) * 43758.5453
        return v - v.rounded(.down)
    }

    static func circle(_ x: Double, _ y: Double, _ radius: Double) -> Path {
        Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
    }

    static func glow(_ g: inout GraphicsContext, x: Double, y: Double, radius: Double, color: Color) {
        g.fill(circle(x, y, radius),
               with: .radialGradient(Gradient(colors: [color, color.opacity(0)]), center: CGPoint(x: x, y: y),
                                     startRadius: 0, endRadius: radius))
    }

    static func dot(_ g: inout GraphicsContext, x: Double, y: Double, radius: Double, color: Color) {
        g.fill(circle(x, y, radius), with: .color(color))
    }

    /// A small four-pointed sparkle.
    static func sparkle(_ g: inout GraphicsContext, x: Double, y: Double, length: Double, color: Color) {
        var path = Path()
        path.move(to: CGPoint(x: x - length, y: y))
        path.addLine(to: CGPoint(x: x + length, y: y))
        path.move(to: CGPoint(x: x, y: y - length))
        path.addLine(to: CGPoint(x: x, y: y + length))
        g.stroke(path, with: .color(color), lineWidth: 0.7)
    }

    /// A straight line of light that fades from `from` to nothing at `to`.
    static func ray(_ g: inout GraphicsContext, from a: CGPoint, to b: CGPoint, color: Color, width: Double) {
        var line = Path()
        line.move(to: a)
        line.addLine(to: b)
        g.stroke(line, with: .linearGradient(Gradient(colors: [color, color.opacity(0)]), startPoint: a, endPoint: b),
                 lineWidth: width)
    }

    // MARK: The sky

    /// `energy` is 0 when nothing sounds and up to about 1 while the voice speaks: the lights brighten with it.
    static func draw(_ g: inout GraphicsContext, size: CGSize, t: Double, p: Palette, energy: Double) {
        let w = Double(size.width)
        let h = Double(size.height)
        let k = p.lightStrength
        let lift = 1 + 0.5 * energy

        // Slow lights that drift.
        let ax = (0.22 + 0.10 * sin(t * 0.07)) * w
        let ay = (0.38 + 0.06 * cos(t * 0.06)) * h
        glow(&g, x: ax, y: ay, radius: 0.70 * w, color: p.lightA.opacity(0.45 * k * lift))
        let bx = (0.80 + 0.08 * sin(t * 0.05 + 2.1)) * w
        let by = (0.70 + 0.06 * cos(t * 0.045 + 1.3)) * h
        glow(&g, x: bx, y: by, radius: 0.66 * w, color: p.lightB.opacity(0.45 * k))
        let cx = (0.75 + 0.16 * sin(t * 0.09 + 4.0)) * w
        let cy = (0.14 + 0.07 * cos(t * 0.11 + 0.7)) * h
        glow(&g, x: cx, y: cy, radius: 0.60 * w, color: p.lightC.opacity(0.30 * k * lift))
        let dx = (0.18 + 0.14 * sin(t * 0.08 + 1.0)) * w
        let dy = (0.80 + 0.07 * cos(t * 0.07 + 2.2)) * h
        glow(&g, x: dx, y: dy, radius: 0.62 * w, color: p.lightD.opacity(0.34 * k * lift))
        let ex = (0.86 + 0.08 * sin(t * 0.06 + 3.0)) * w
        let ey = (0.52 + 0.08 * cos(t * 0.05)) * h
        glow(&g, x: ex, y: ey, radius: 0.46 * w, color: p.lightE.opacity(0.16 * k))
        let flicker = 0.15 + 0.03 * sin(t * 0.9)
        glow(&g, x: 0.5 * w, y: 1.05 * h, radius: 0.8 * w, color: p.candle.opacity(flicker * (p.isNight ? 1 : 0.7)))

        ribbons(&g, w: w, h: h, t: t, p: p, lift: lift)
        shootingStar(&g, w: w, h: h, t: t, p: p)

        // Large soft lights, out of focus, some near and some far.
        for i in 0..<18 {
            let depth = unit(i, 7)
            let speed = 0.004 + 0.008 * depth
            let life = (t * speed + unit(i, 2)).truncatingRemainder(dividingBy: 1)
            let sway = 0.03 * sin(t * (0.10 + 0.15 * unit(i, 4)) + Double(i))
            let x = (unit(i, 3) + sway) * w
            let y = (1.1 - life * 1.25) * h
            let radius = 6 + 26 * depth
            let fade = min(1, life * 5) * min(1, (1 - life) * 3)
            let breath = 0.7 + 0.3 * sin(t * 0.4 + Double(i))
            let alpha = (0.05 + 0.10 * (1 - depth)) * fade * breath * (p.isNight ? 1 : 1.6)
            g.fill(circle(x, y, radius),
                   with: .radialGradient(Gradient(stops: [.init(color: p.spark.opacity(alpha), location: 0),
                                                          .init(color: p.spark.opacity(alpha * 0.8), location: 0.7),
                                                          .init(color: p.spark.opacity(0), location: 1)]),
                                         center: CGPoint(x: x, y: y), startRadius: 0, endRadius: radius))
        }

        // Small stars far away. They stay in place and twinkle.
        for i in 0..<46 {
            let x = unit(i, 11) * w
            let y = unit(i, 12) * h * 0.92
            let wave = 0.5 + 0.5 * sin(t * (0.5 + 1.2 * unit(i, 13)) + Double(i) * 2.3)
            let twinkle = 0.35 + 0.65 * wave * wave
            let radius = 0.5 + 0.9 * unit(i, 14)
            dot(&g, x: x, y: y, radius: radius, color: p.star.opacity(0.75 * twinkle * (p.isNight ? 1 : 0.5)))
            if i % 6 == 0 {
                sparkle(&g, x: x, y: y, length: 5 + 4 * twinkle, color: p.goldLight.opacity(0.55 * twinkle))
                glow(&g, x: x, y: y, radius: 9, color: p.goldLight.opacity(0.35 * twinkle))
            }
        }

        // Gold sparks that rise slowly, sway and twinkle.
        for i in 0..<34 {
            let speed = 0.010 + 0.018 * unit(i, 1)
            let life = (t * speed + unit(i, 2)).truncatingRemainder(dividingBy: 1)
            let sway = 0.035 * sin(t * (0.20 + 0.30 * unit(i, 4)) + Double(i))
            let x = (unit(i, 3) + sway) * w
            let y = (1.05 - life * 1.15) * h
            let twinkle = 0.55 + 0.45 * sin(t * (0.6 + unit(i, 5)) + Double(i) * 1.7)
            let fade = min(1, life * 6) * min(1, (1 - life) * 3)
            let alpha = 0.9 * twinkle * fade * (p.isNight ? 1 : 0.6)
            let radius = 0.7 + 1.5 * unit(i, 6)
            glow(&g, x: x, y: y, radius: radius * 5, color: p.spark.opacity(alpha * 0.5))
            dot(&g, x: x, y: y, radius: radius, color: p.spark.opacity(alpha))
        }
    }

    /// Bands of light that flow across the top, like an aurora.
    static func ribbons(_ g: inout GraphicsContext, w: Double, h: Double, t: Double, p: Palette, lift: Double) {
        var layer = g
        layer.addFilter(.blur(radius: 18))
        if p.isNight { layer.blendMode = .plusLighter }
        let colors: [Color] = [p.lightC, p.lightD, Color(hex: p.isNight ? 0x5B8CFF : 0xF2C45A)]
        let heights: [Double] = [0.10, 0.17, 0.24]
        let phases: [Double] = [0.0, 1.7, 3.1]
        let alphas: [Double] = [0.30, 0.28, 0.26]
        for band in 0..<3 {
            let y0 = heights[band]
            let ph = phases[band]
            var path = Path()
            var x = -20.0
            var first = true
            while x <= w + 20 {
                let wave = 0.045 * sin(x * 0.012 + t * 0.35 + ph) + 0.03 * sin(x * 0.027 - t * 0.22 + ph * 2)
                let point = CGPoint(x: x, y: (y0 + wave) * h)
                if first { path.move(to: point); first = false } else { path.addLine(to: point) }
                x += 8
            }
            x = w + 20
            while x >= -20 {
                let wave = 0.05 * sin(x * 0.010 + t * 0.28 + ph + 1) + 0.02 * sin(x * 0.03 + t * 0.3)
                path.addLine(to: CGPoint(x: x, y: (y0 + 0.07 + wave) * h))
                x -= 8
            }
            path.closeSubpath()
            let breath = 0.7 + 0.3 * sin(t * 0.5 + Double(band))
            let alpha = alphas[band] * breath * p.lightStrength * lift
            layer.fill(path, with: .color(colors[band].opacity(min(1, alpha))))
        }
    }

    /// One shooting star crosses the top every few seconds.
    static func shootingStar(_ g: inout GraphicsContext, w: Double, h: Double, t: Double, p: Palette) {
        guard p.isNight else { return }
        let cycle = 7.5
        let u = t.truncatingRemainder(dividingBy: cycle) / 1.1
        guard u < 1 else { return }
        let n = Int((t / cycle).rounded(.down)) % 1000
        let startX = (0.15 + 0.6 * unit(n, 21)) * w
        let startY = (0.04 + 0.22 * unit(n, 22)) * h
        let x = startX + u * 190
        let y = startY + u * 80
        let alpha = 0.9 * sin(u * Double.pi)
        ray(&g, from: CGPoint(x: x, y: y), to: CGPoint(x: x - 90, y: y - 38), color: p.goldLight.opacity(alpha), width: 1.6)
        glow(&g, x: x, y: y, radius: 10, color: p.goldLight.opacity(alpha))
    }

    // MARK: The gold ball

    /// The Play button of the Pray screen: a ball of gold in a glass ring, with rays, rings of light that
    /// open from it, a ring of colour, and a small light that travels around it. It breathes every seven seconds.
    static func orb(_ g: inout GraphicsContext, size: CGSize, t: Double, p: Palette, radius: Double) {
        let cx = Double(size.width) / 2
        let cy = Double(size.height) / 2
        let breath = 0.5 + 0.5 * sin(t * 2 * Double.pi / 7)
        let r = radius + 2.2 * breath
        let white = Color.white

        glow(&g, x: cx, y: cy, radius: r * 2.3 + 10 * breath, color: p.spark.opacity(0.20 + 0.10 * breath))

        // Rings of light that open slowly.
        for ring in 0..<3 {
            let phase = (t / 6 + Double(ring) / 3).truncatingRemainder(dividingBy: 1)
            let alpha = 0.30 * (1 - phase) * min(1, phase * 4)
            g.stroke(circle(cx, cy, r + 8 + 70 * phase), with: .color(p.spark.opacity(alpha)), lineWidth: 1)
        }

        // Rays, and the small light that travels round.
        let edge = r + 21
        for i in 0..<48 {
            let angle = Double(i) / 48 * 2 * Double.pi + t * 0.025
            let pulse = 0.5 + 0.5 * sin(t * 0.45 + Double(i) * 1.9)
            let reach = (i % 2 == 0 ? 0.55 : 0.30) + 0.45 * pulse
            let from = edge + 5
            let to = edge + 5 + 50 * reach
            let a = CGPoint(x: cx + cos(angle) * from, y: cy + sin(angle) * from)
            let b = CGPoint(x: cx + cos(angle) * to, y: cy + sin(angle) * to)
            ray(&g, from: a, to: b, color: p.spark.opacity(0.14 + 0.40 * pulse), width: 0.9)
        }
        let turn = t * 0.22
        let lx = cx + cos(turn) * edge
        let ly = cy + sin(turn) * edge
        glow(&g, x: lx, y: ly, radius: 16, color: p.spark.opacity(0.85))
        dot(&g, x: lx, y: ly, radius: 1.7, color: p.goldLight)

        // The shadow under the ball.
        var floor = g
        floor.translateBy(x: cx, y: cy + r + 26)
        floor.scaleBy(x: 1, y: 0.22)
        glow(&floor, x: 0, y: 0, radius: r * 1.15, color: Color(hex: 0x01030F).opacity(p.isNight ? 0.75 : 0.30))

        // The ring of colour, soft and turning.
        var colour = g
        colour.addFilter(.blur(radius: 10))
        colour.opacity = 0.55 + 0.2 * breath
        colour.stroke(circle(cx, cy, r + 17),
                      with: .conicGradient(Gradient(colors: p.aura), center: CGPoint(x: cx, y: cy), angle: .radians(t * 0.3)),
                      lineWidth: 10)

        // The glass ring: light on top, dark below.
        let glass = Gradient(colors: [white.opacity(0.55), Color(hex: 0x96AFFF).opacity(0.10), Color(hex: 0x040A28).opacity(0.55)])
        g.stroke(circle(cx, cy, r + 16),
                 with: .linearGradient(glass, startPoint: CGPoint(x: cx, y: cy - r - 22), endPoint: CGPoint(x: cx, y: cy + r + 22)),
                 lineWidth: 9)
        g.stroke(circle(cx, cy, edge), with: .color(p.spark.opacity(0.45)), lineWidth: 0.8)

        // The ball itself, lit from the upper left.
        let body = Gradient(stops: [.init(color: Color(hex: 0xFFF6D2), location: 0),
                                    .init(color: Color(hex: 0xF3D07A), location: 0.18),
                                    .init(color: Color(hex: 0xD29A35), location: 0.50),
                                    .init(color: Color(hex: 0x8A5A12), location: 0.82),
                                    .init(color: Color(hex: 0x6B430B), location: 1)])
        g.fill(circle(cx, cy, r),
               with: .radialGradient(body, center: CGPoint(x: cx - r * 0.32, y: cy - r * 0.38), startRadius: r * 0.05, endRadius: r * 1.5))

        var inside = g
        inside.clip(to: circle(cx, cy, r))
        // Blue light from below.
        glow(&inside, x: cx, y: cy + r * 0.95, radius: r * 0.9, color: Color(hex: 0x78A0FF).opacity(0.38))
        // The highlight on top.
        var shine = inside
        shine.translateBy(x: cx - r * 0.12, y: cy - r * 0.52)
        shine.rotate(by: .radians(-0.25))
        shine.fill(Path(ellipseIn: CGRect(x: -r * 0.62, y: -r * 0.34, width: r * 1.24, height: r * 0.68)),
                   with: .linearGradient(Gradient(colors: [white.opacity(0.80), white.opacity(0)]),
                                         startPoint: CGPoint(x: 0, y: -r * 0.34), endPoint: CGPoint(x: 0, y: r * 0.34)))
        // A band of light that turns slowly over the ball.
        var band = inside
        band.translateBy(x: cx, y: cy)
        band.rotate(by: .radians(t * 0.5))
        let sweep = Gradient(stops: [.init(color: white.opacity(0), location: 0.35),
                                     .init(color: white.opacity(0.28), location: 0.5),
                                     .init(color: white.opacity(0), location: 0.65)])
        band.fill(Path(CGRect(x: -r, y: -r, width: r * 2, height: r * 2)),
                  with: .linearGradient(sweep, startPoint: CGPoint(x: -r, y: 0), endPoint: CGPoint(x: r, y: 0)))

        // The Play mark, set into the gold.
        let s = radius / 66
        var light = Path()
        light.move(to: CGPoint(x: cx - 13 * s, y: cy - 21 * s))
        light.addLine(to: CGPoint(x: cx + 25 * s, y: cy + 1 * s))
        light.addLine(to: CGPoint(x: cx - 13 * s, y: cy + 23 * s))
        light.closeSubpath()
        g.fill(light, with: .color(Color(hex: 0xFFF6D2).opacity(0.55)))
        var mark = Path()
        mark.move(to: CGPoint(x: cx - 14 * s, y: cy - 22 * s))
        mark.addLine(to: CGPoint(x: cx + 24 * s, y: cy))
        mark.addLine(to: CGPoint(x: cx - 14 * s, y: cy + 22 * s))
        mark.closeSubpath()
        g.fill(mark, with: .color(Color(hex: 0x4A2F07)))
    }

    // MARK: The light around a name

    /// The halo of the player. It answers the sound: it flares while the voice speaks, a ring of light
    /// opens when a name, a repeat or a meaning begins, and stars fly out from the name.
    /// `ring` is the radius of the gold circle around the name. `motion` is false with Reduce Motion.
    static func nameLight(_ g: inout GraphicsContext, size: CGSize, t: Double, p: Palette, aura: Aura?, ring: Double, motion: Bool) {
        let cx = Double(size.width) / 2
        let cy = Double(size.height) / 2
        let voice = aura?.voice(at: t) ?? 0
        let soft = aura?.swell(.repeatSlot, at: t) ?? 0
        let energy = min(1.2, voice + 0.35 * soft)

        glow(&g, x: cx, y: cy, radius: ring + 80 + 50 * energy, color: p.spark.opacity(0.14 + 0.30 * energy))
        glow(&g, x: cx, y: cy, radius: ring * 0.95, color: p.lightA.opacity((0.10 + 0.25 * voice) * p.lightStrength))

        // A ring of light opens outward each time a part begins.
        if motion, let marks = aura?.marks {
            for m in marks {
                let d = t - m.time
                if d > 0 && d < 2.4 {
                    let phase = d / 2.4
                    let big = m.kind != .repeatSlot
                    let color = big ? p.goldLight : Color(hex: 0x9FD8FF)
                    let alpha = (big ? 0.75 : 0.40) * (1 - phase)
                    g.stroke(circle(cx, cy, ring + (big ? 170 : 110) * phase), with: .color(color.opacity(alpha)),
                             lineWidth: big ? 2.2 : 1.2)
                }
            }
        }

        // The ring of colour.
        var colour = g
        colour.addFilter(.blur(radius: 12))
        colour.opacity = min(1, 0.45 + 0.5 * energy)
        colour.stroke(circle(cx, cy, ring + 2),
                      with: .conicGradient(Gradient(colors: p.aura), center: CGPoint(x: cx, y: cy),
                                           angle: .radians(t * 0.3 + voice * 0.6)),
                      lineWidth: 12 + 10 * energy)
        g.stroke(circle(cx, cy, ring), with: .color(p.goldLight.opacity(min(1, 0.55 + 0.4 * energy))), lineWidth: 1 + 1.2 * energy)

        // Rays. They reach further while the voice sounds.
        for i in 0..<60 {
            let angle = Double(i) / 60 * 2 * Double.pi + t * 0.03
            let pulse = 0.5 + 0.5 * sin(t * 0.6 + Double(i) * 1.9)
            let reach = ((i % 2 == 0 ? 0.5 : 0.28) + 0.4 * pulse) * (1 + 1.6 * energy)
            let from = ring + 6
            let to = ring + 6 + 44 * reach
            let a = CGPoint(x: cx + cos(angle) * from, y: cy + sin(angle) * from)
            let b = CGPoint(x: cx + cos(angle) * to, y: cy + sin(angle) * to)
            ray(&g, from: a, to: b, color: p.goldLight.opacity(min(1, 0.16 + 0.4 * pulse + 0.5 * energy)), width: 0.9 + 0.8 * energy)
        }

        // Stars fly out from the name when it is spoken, and again, fewer, with the meaning.
        if motion, let marks = aura?.marks {
            for m in marks where m.kind != .repeatSlot {
                let q = t - m.time
                if q > 0 && q < 3.2 {
                    let progress = q / 3.2
                    let count = m.kind == .name ? 90 : 45
                    let eased = 1 - pow(1 - progress, 2.2)
                    for i in 0..<count {
                        let speed = 0.5 + unit(i, 32)
                        let angle = unit(i, 31) * 2 * Double.pi + q * 0.125 * speed
                        let distance = 40 + (150 + 170 * speed) * eased
                        let x = cx + cos(angle) * distance
                        let y = cy + sin(angle) * distance
                        let alpha = (1 - progress) * (0.5 + 0.5 * sin(t * 6 + Double(i)))
                        let radius = 0.8 + 1.6 * unit(i, 33)
                        let color = i % 5 == 0 ? Color(hex: 0x9FE8FF) : p.goldLight
                        glow(&g, x: x, y: y, radius: radius * 6, color: color.opacity(alpha * 0.7))
                        dot(&g, x: x, y: y, radius: radius, color: p.star.opacity(alpha))
                        if i % 7 == 0 { sparkle(&g, x: x, y: y, length: 7, color: p.goldLight.opacity(alpha * 0.8)) }
                    }
                }
            }
        }

        // A circle of small stars around the halo. It brightens with each repeat.
        for i in 0..<26 {
            let angle = Double(i) / 26 * 2 * Double.pi + t * 0.18
            let distance = ring + 14 + 8 * sin(t * 1.3 + Double(i))
            let x = cx + cos(angle) * distance
            let y = cy + sin(angle) * distance
            let alpha = min(1, 0.25 + 0.6 * soft + 0.5 * voice)
            glow(&g, x: x, y: y, radius: 7, color: p.goldLight.opacity(alpha * 0.6))
            dot(&g, x: x, y: y, radius: 1.1, color: p.star.opacity(alpha))
        }
    }

    /// The quiet halo of the other screens: a crown of rays and one light that travels round its ring.
    static func rays(_ g: inout GraphicsContext, size: CGSize, t: Double, p: Palette, margin: Double) {
        let cx = Double(size.width) / 2
        let cy = Double(size.height) / 2
        let ring = min(cx, cy) - margin
        guard ring > 20 else { return }
        for i in 0..<48 {
            let angle = Double(i) / 48 * 2 * Double.pi + t * 0.025
            let pulse = 0.5 + 0.5 * sin(t * 0.45 + Double(i) * 1.9)
            let reach = (i % 2 == 0 ? 0.55 : 0.30) + 0.45 * pulse
            let from = ring + 5
            let to = ring + 5 + (margin - 8) * reach
            let a = CGPoint(x: cx + cos(angle) * from, y: cy + sin(angle) * from)
            let b = CGPoint(x: cx + cos(angle) * to, y: cy + sin(angle) * to)
            ray(&g, from: a, to: b, color: p.goldLight.opacity(0.18 + 0.45 * pulse), width: 1)
        }
        let turn = t * 0.22
        let lx = cx + cos(turn) * ring
        let ly = cy + sin(turn) * ring
        glow(&g, x: lx, y: ly, radius: 18, color: p.spark.opacity(0.85))
        dot(&g, x: lx, y: ly, radius: 1.6, color: p.goldLight)
    }
}

/// The background of every screen: the gradient of the theme with the moving sky over it.
/// Give it the player's `aura` and the sky brightens with the voice.
struct Backdrop: View {
    var aura: Aura?
    @Environment(\.palette) private var p
    var body: some View {
        ZStack {
            p.background
            SlowClock(rate: 20) { t in
                Canvas { context, size in
                    let energy = aura?.voice(at: t) ?? 0
                    Sky.draw(&context, size: size, t: t, p: p, energy: energy)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .ignoresSafeArea()
    }
}

/// The quiet halo of light behind a name on the pages outside the player.
struct Halo: View {
    let pulse: Int
    let slot: Double
    @Environment(\.palette) private var p

    private static let margin: Double = 40

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [p.halo, p.halo.opacity(0.35), .clear], center: .center, startRadius: 4, endRadius: 170))
            SlowClock(rate: 15) { t in
                Circle()
                    .strokeBorder(AngularGradient(colors: p.aura, center: .center), lineWidth: 12)
                    .rotationEffect(.degrees(t * 7))
                    .blur(radius: 13)
                    .opacity(p.isNight ? 0.6 : 0.4)
                    .padding(18)
            }
            Circle().stroke(p.goldLight.opacity(0.65), lineWidth: 1).padding(26)
            SlowClock(rate: 15) { t in
                Canvas { context, size in
                    Sky.rays(&context, size: size, t: t, p: p, margin: Halo.margin + 26)
                }
            }
            .padding(-Halo.margin)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The gold ball of the Pray screen. `radius` is the radius of the ball; the light around it is drawn outside the frame.
struct GoldOrb: View {
    var radius: Double = 62
    @Environment(\.palette) private var p
    var body: some View {
        SlowClock(rate: 24) { t in
            Canvas { context, size in
                Sky.orb(&context, size: size, t: t, p: p, radius: radius)
            }
        }
        .padding(-60)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The light around the name in the player. It answers the sound through the player's `aura`.
struct NameLight: View {
    let aura: Aura
    @Environment(\.palette) private var p
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let inset: Double = 26
    private static let overflow: Double = 170

    var body: some View {
        SlowClock { t in
            Canvas { context, size in
                let ring = Double(min(size.width, size.height)) / 2 - NameLight.overflow - NameLight.inset
                Sky.nameLight(&context, size: size, t: t, p: p, aura: aura, ring: ring, motion: !reduceMotion && !Motion.frozen)
            }
        }
        .padding(-NameLight.overflow)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// A small polished ball of gold, for round buttons.
struct GoldBall: View {
    var size: CGFloat
    @Environment(\.palette) private var p
    var body: some View {
        Circle()
            .fill(RadialGradient(stops: [.init(color: Color(hex: 0xFFF6D2), location: 0),
                                         .init(color: Color(hex: 0xF3D07A), location: 0.25),
                                         .init(color: Color(hex: 0xD29A35), location: 0.62),
                                         .init(color: Color(hex: 0x7A4E0E), location: 1)],
                                 center: UnitPoint(x: 0.35, y: 0.28), startRadius: 0, endRadius: size * 0.78))
            .overlay(alignment: .top) {
                Ellipse()
                    .fill(LinearGradient(colors: [Color.white.opacity(0.7), Color.white.opacity(0)], startPoint: .top, endPoint: .bottom))
                    .frame(width: size * 0.56, height: size * 0.30)
                    .padding(.top, size * 0.07)
            }
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(p.isNight ? 0.45 : 0.20), radius: size * 0.12, y: size * 0.10)
            .shadow(color: Color(hex: 0xF3D07A).opacity(p.isNight ? 0.45 : 0.25), radius: size * 0.22)
    }
}

/// The colour the marks on a gold ball are drawn in.
let goldInk = Color(hex: 0x4A2F07)

/// The moving edge of a card: a thin line of gold, sky blue and violet that travels round it,
/// and a soft shine that crosses it now and then.
struct CardEdge: View {
    @Environment(\.palette) private var p
    var body: some View {
        SlowClock(rate: 12) { t in
            let shape = RoundedRectangle(cornerRadius: Layout.corner, style: .continuous)
            let cycle = (t / 6.5).truncatingRemainder(dividingBy: 1)
            let x = 1.6 - 2.6 * max(0, (cycle - 0.35) / 0.65)
            ZStack {
                shape.fill(LinearGradient(colors: [Color.white.opacity(0), Color.white.opacity(p.isNight ? 0.13 : 0.35), Color.white.opacity(0)],
                                          startPoint: UnitPoint(x: x - 0.25, y: 0), endPoint: UnitPoint(x: x + 0.25, y: 1)))
                shape.strokeBorder(AngularGradient(colors: p.aura + [p.goldLight, p.aura[0]], center: .center, angle: .degrees(t * 40)),
                                   lineWidth: 1.2)
                    .opacity(p.isNight ? 0.85 : 0.6)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// A part of a screen that fades in and rises a little when the screen opens, one after another.
struct Rise: ViewModifier {
    let order: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = Motion.frozen

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : 16)
            .onAppear {
                guard !shown else { return }
                withAnimation(.easeOut(duration: 0.8).delay(0.07 * Double(order))) { shown = true }
            }
    }
}

/// A slow band of light that crosses a heading.
struct Sheen: ViewModifier {
    @Environment(\.palette) private var p
    func body(content: Content) -> some View {
        SlowClock(rate: 15) { t in
            let x = (t / 8.0).truncatingRemainder(dividingBy: 1) * 2.6 - 0.8
            let light = p.isNight ? p.goldLight : p.gold
            content.foregroundStyle(LinearGradient(colors: [p.text, light, p.isNight ? Color(hex: 0x8FE9FF) : light, p.text],
                                                   startPoint: UnitPoint(x: x - 0.3, y: 0.5),
                                                   endPoint: UnitPoint(x: x + 0.3, y: 0.5)))
        }
    }
}

/// How a name leaves and the next one arrives: a cross-fade through a soft blur.
private struct SoftChange: ViewModifier {
    let away: Bool
    func body(content: Content) -> some View {
        content.opacity(away ? 0 : 1).blur(radius: away ? 10 : 0).scaleEffect(away ? 0.95 : 1).offset(y: away ? 14 : 0)
    }
}

extension AnyTransition {
    /// With Reduce Motion this is a plain fade.
    static func soft(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .modifier(active: SoftChange(away: true), identity: SoftChange(away: false))
    }
}

/// A button that sinks very slightly under the finger. No bounce.
struct Pressable: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

extension View {
    func rise(_ order: Int) -> some View { modifier(Rise(order: order)) }
    func sheen() -> some View { modifier(Sheen()) }
}
