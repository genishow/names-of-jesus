import SwiftUI

/// The moving light of the app: the slow lights and rising sparks behind every screen, the rays of the
/// halo, the rings of the Play button. Everything here is slow. With Reduce Motion it stands still.
enum Motion {
    /// The tests draw one still moment, so the pictures are the same every time and the app is never "busy".
    static let frozen = Launch.isUITest || Launch.isUnitTest
    static let stillMoment: Double = 12
}

/// A clock for slow, endless motion. It stands still with Reduce Motion, in tests, and when the app is not in front.
struct SlowClock<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @ViewBuilder var content: (Double) -> Content

    var body: some View {
        let still = Motion.frozen || reduceMotion
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: still || scenePhase != .active)) { timeline in
            content(still ? Motion.stillMoment : timeline.date.timeIntervalSinceReferenceDate)
        }
    }
}

extension Palette {
    var goldLight: Color { isNight ? Color(hex: 0xFFE39A) : Color(hex: 0xB4863A) }
    var goldDeep: Color { isNight ? Color(hex: 0xD99A2B) : Color(hex: 0x6E4A14) }
    /// The two slow lights behind the screen, and the candle light that rises from the bottom.
    var lightA: Color { isNight ? Color(hex: 0x2F6BFF).opacity(0.55) : Color(hex: 0xFFC978).opacity(0.60) }
    var lightB: Color { isNight ? Color(hex: 0xE08A2E).opacity(0.36) : Color(hex: 0xF7A38E).opacity(0.45) }
    var lightC: Color { isNight ? Color(hex: 0x24B5E8).opacity(0.30) : Color(hex: 0xC9A6F0).opacity(0.32) }
    /// The ring of coloured light that turns around the halo.
    var aura: [Color] {
        isNight ? [Color(hex: 0xFFD166), Color(hex: 0xFF9A4D), Color(hex: 0x4DD6FF), Color(hex: 0x4D7CFF), Color(hex: 0xFFD166)]
                : [Color(hex: 0xE9A93C), Color(hex: 0xF08A6C), Color(hex: 0xB98AE8), Color(hex: 0xF2C45A), Color(hex: 0xE9A93C)]
    }
    var candle: Color { isNight ? Color(hex: 0xF2B84A) : Color(hex: 0xE9B96A) }
    var spark: Color { isNight ? Color(hex: 0xF8E2A8) : Color(hex: 0xC9953C) }
    var goldFill: LinearGradient {
        LinearGradient(colors: [goldLight, gold, goldDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// Drawing of the sky behind every screen.
enum Sky {
    /// A fixed number from 0 to 1 for spark `i`: the same every time, so nothing jumps.
    static func unit(_ i: Int, _ salt: Double) -> Double {
        let v = sin(Double(i) * 12.9898 + salt * 78.233) * 43758.5453
        return v - v.rounded(.down)
    }

    static func glow(_ g: inout GraphicsContext, x: Double, y: Double, radius: Double, color: Color) {
        let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
        g.fill(Path(ellipseIn: rect),
               with: .radialGradient(Gradient(colors: [color, color.opacity(0)]), center: CGPoint(x: x, y: y),
                                     startRadius: 0, endRadius: radius))
    }

    static func draw(_ g: inout GraphicsContext, size: CGSize, t: Double, p: Palette) {
        let w = Double(size.width)
        let h = Double(size.height)

        // Two slow lights that drift, one cool and one warm.
        glow(&g, x: (0.20 + 0.12 * sin(t * 0.11)) * w, y: (0.40 + 0.07 * cos(t * 0.09)) * h, radius: 0.62 * w, color: p.lightA)
        glow(&g, x: (0.82 + 0.10 * sin(t * 0.08 + 2.1)) * w, y: (0.66 + 0.08 * cos(t * 0.07 + 1.3)) * h, radius: 0.66 * w, color: p.lightB)

        glow(&g, x: (0.70 + 0.14 * sin(t * 0.06 + 4.0)) * w, y: (0.16 + 0.06 * cos(t * 0.10 + 0.7)) * h, radius: 0.58 * w, color: p.lightC)

        // Candle light from below. It flickers a little.
        let flicker = 0.27 + 0.03 * sin(t * 1.7) + 0.015 * sin(t * 4.3 + 1.0)
        glow(&g, x: 0.5 * w, y: 1.04 * h, radius: 0.85 * w, color: p.candle.opacity(p.isNight ? flicker : flicker * 0.7))

        // Sparks that rise slowly, sway and twinkle, like dust in candle light.
        let strength = p.isNight ? 1.0 : 0.70
        for i in 0..<56 {
            let speed = 0.010 + 0.018 * unit(i, 1)
            let life = (t * speed + unit(i, 2)).truncatingRemainder(dividingBy: 1)
            let sway = 0.035 * sin(t * (0.20 + 0.30 * unit(i, 4)) + Double(i))
            let x = (unit(i, 3) + sway) * w
            let y = (1.05 - life * 1.15) * h
            let twinkle = 0.55 + 0.45 * sin(t * (0.6 + unit(i, 5)) + Double(i) * 1.7)
            let fade = min(1, life * 6) * min(1, (1 - life) * 3)
            let alpha = strength * twinkle * fade
            let radius = 0.8 + 1.7 * unit(i, 6)
            glow(&g, x: x, y: y, radius: radius * 6, color: p.spark.opacity(alpha * 0.55))
            let dot = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
            g.fill(Path(ellipseIn: dot), with: .color(p.spark.opacity(alpha)))
        }
    }

    /// The crown of rays around the halo, and one small light that travels around its ring.
    static func rays(_ g: inout GraphicsContext, size: CGSize, t: Double, p: Palette, margin: Double) {
        let cx = Double(size.width) / 2
        let cy = Double(size.height) / 2
        let ring = min(cx, cy) - margin
        guard ring > 20 else { return }
        let count = 48
        for i in 0..<count {
            let angle = Double(i) / Double(count) * 2 * Double.pi + t * 0.025
            let breath = 0.5 + 0.5 * sin(t * 0.45 + Double(i) * 1.9)
            let reach = (i % 2 == 0 ? 0.55 : 0.30) + 0.45 * breath
            let from = ring + 5
            let to = ring + 5 + (margin - 8) * reach
            let a = CGPoint(x: cx + cos(angle) * from, y: cy + sin(angle) * from)
            let b = CGPoint(x: cx + cos(angle) * to, y: cy + sin(angle) * to)
            var line = Path()
            line.move(to: a)
            line.addLine(to: b)
            g.stroke(line,
                     with: .linearGradient(Gradient(colors: [p.goldLight.opacity(0.22 + 0.55 * breath), p.gold.opacity(0)]),
                                           startPoint: a, endPoint: b),
                     lineWidth: 1.1)
        }
        let turn = t * 0.22
        let lx = cx + cos(turn) * ring
        let ly = cy + sin(turn) * ring
        glow(&g, x: lx, y: ly, radius: 20, color: p.spark.opacity(0.9))
        g.fill(Path(ellipseIn: CGRect(x: lx - 1.6, y: ly - 1.6, width: 3.2, height: 3.2)), with: .color(p.spark))
    }

    /// Rings of light that open slowly from the Play button.
    static func ripples(_ g: inout GraphicsContext, size: CGSize, t: Double, p: Palette, inner: Double) {
        let cx = Double(size.width) / 2
        let cy = Double(size.height) / 2
        let outer = min(cx, cy)
        for k in 0..<3 {
            let phase = (t / 5.0 + Double(k) / 3.0).truncatingRemainder(dividingBy: 1)
            let radius = inner + (outer - inner) * phase
            let circle = Path(ellipseIn: CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2))
            g.stroke(circle, with: .color(p.goldLight.opacity(0.65 * (1 - phase) * min(1, phase * 5))), lineWidth: 1.4)
        }
    }
}

/// The background of every screen: the gradient of the theme with slow light and rising sparks over it.
struct Backdrop: View {
    @Environment(\.palette) private var p
    var body: some View {
        ZStack {
            p.background
            SlowClock { t in
                Canvas { context, size in
                    Sky.draw(&context, size: size, t: t, p: p)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .ignoresSafeArea()
    }
}

/// The halo of light behind a name. It breathes once in each repeat slot (section 7), and between
/// breaths its crown of rays turns slowly.
struct Halo: View {
    let pulse: Int
    let slot: Double
    @Environment(\.palette) private var p
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown = false

    private static let margin: Double = 40

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [p.halo.opacity(grown ? 1 : 0.85), p.halo.opacity(0.35), .clear],
                                     center: .center, startRadius: 4, endRadius: 170))
            SlowClock { t in
                Circle()
                    .strokeBorder(AngularGradient(colors: p.aura, center: .center), lineWidth: 12)
                    .rotationEffect(.degrees(t * 7))
                    .blur(radius: 13)
                    .opacity(p.isNight ? 0.75 : 0.55)
                    .padding(18)
            }
            Circle().stroke(p.goldLight.opacity(0.65), lineWidth: 1).padding(26)
            Circle().stroke(p.gold.opacity(0.25), lineWidth: 0.6).padding(34)
            SlowClock { t in
                Canvas { context, size in
                    Sky.rays(&context, size: size, t: t, p: p, margin: Halo.margin + 26)
                }
            }
            .padding(-Halo.margin)
        }
        .scaleEffect(reduceMotion ? 1 : (grown ? 1.09 : 1))
        .opacity(reduceMotion ? (grown ? 1 : 0.75) : 1)
        .onChange(of: pulse) {
            let half = max(0.6, slot / 2)
            withAnimation(.easeInOut(duration: half)) { grown = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + half) {
                withAnimation(.easeInOut(duration: half)) { grown = false }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The rings that open from the Play button.
struct Ripples: View {
    let inner: Double
    @Environment(\.palette) private var p
    var body: some View {
        SlowClock { t in
            Canvas { context, size in
                Sky.ripples(&context, size: size, t: t, p: p, inner: inner)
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
        SlowClock { t in
            let x = (t / 8.0).truncatingRemainder(dividingBy: 1) * 2.6 - 0.8
            let light = p.isNight ? p.goldLight : p.gold
            content.foregroundStyle(LinearGradient(colors: [p.text, light, p.text],
                                                   startPoint: UnitPoint(x: x - 0.3, y: 0.5),
                                                   endPoint: UnitPoint(x: x + 0.3, y: 0.5)))
        }
    }
}

/// How a name leaves and the next one arrives: a cross-fade through a soft blur.
private struct SoftChange: ViewModifier {
    let away: Bool
    func body(content: Content) -> some View {
        content.opacity(away ? 0 : 1).blur(radius: away ? 10 : 0).scaleEffect(away ? 0.95 : 1)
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
