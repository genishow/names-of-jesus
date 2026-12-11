import SwiftUI
import UIKit

/// The colours of section 7: Night and Dawn.
struct Palette {
    let top: Color, bottom: Color
    let card: Color
    let text: Color
    let second: Color
    let gold: Color
    let halo: Color
    let line: Color
    let isNight: Bool

    // The gold of Dawn is a shade deeper than the document's #A9772B, which reaches only 3.2 to 1
    // as text on the Dawn background. #8A5F1E keeps at least 4.5 to 1 on the gradient and on cards.
    // Night is a deeper blue than the document's #0E1424 to #1A2238, and its gold a little brighter than
    // #E2B866: the look the owner chose from the previews.
    static let night = Palette(top: Color(hex: 0x060D2A), bottom: Color(hex: 0x12235C), card: Color(hex: 0x283E8C).opacity(0.40),
                               text: Color(hex: 0xF7F1E2), second: Color(hex: 0xB9C4E4), gold: Color(hex: 0xEBC267),
                               halo: Color(hex: 0xF3D9A0).opacity(0.38), line: Color.white.opacity(0.10), isNight: true)
    static let dawn = Palette(top: Color(hex: 0xFBF6EC), bottom: Color(hex: 0xF3E7D6), card: Color.white.opacity(0.75),
                              text: Color(hex: 0x2B2118), second: Color(hex: 0x6E6152), gold: Color(hex: 0x8A5F1E),
                              halo: Color(hex: 0xF1D49A).opacity(0.45), line: Color(hex: 0x2B2118).opacity(0.10), isNight: false)

    var background: LinearGradient { LinearGradient(colors: [top, bottom], startPoint: .top, endPoint: .bottom) }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255, opacity: 1)
    }
}

private struct PaletteKey: EnvironmentKey { static let defaultValue = Palette.night }
extension EnvironmentValues {
    var palette: Palette {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}

/// Puts the right palette in the environment for the colour scheme in use.
struct Themed<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    @ViewBuilder var content: Content
    var body: some View {
        let p = scheme == .dark ? Palette.night : Palette.dawn
        content.environment(\.palette, p).tint(p.gold)
    }
}

enum Layout {
    static let margin: CGFloat = 24
    static let corner: CGFloat = 20
}

/// A soft card.
struct Card<Content: View>: View {
    @Environment(\.palette) private var p
    var padding: CGFloat = 18
    @ViewBuilder var content: Content

    private var glass: LinearGradient {
        p.isNight
            ? LinearGradient(colors: [Color(hex: 0x7896EB).opacity(0.30), Color(hex: 0x283E8C).opacity(0.34), Color(hex: 0x101C50).opacity(0.50)],
                             startPoint: .topLeading, endPoint: .bottomTrailing)
            : LinearGradient(colors: [Color.white.opacity(0.85), Color.white.opacity(0.70)], startPoint: .top, endPoint: .bottom)
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(glass, in: RoundedRectangle(cornerRadius: Layout.corner, style: .continuous))
            // The light top edge and the dark lower edge make the card look like thick glass.
            .overlay(RoundedRectangle(cornerRadius: Layout.corner, style: .continuous)
                .strokeBorder(LinearGradient(colors: [Color.white.opacity(p.isNight ? 0.38 : 0.9), Color.white.opacity(0),
                                                      Color.black.opacity(p.isNight ? 0.30 : 0.05)],
                                             startPoint: .top, endPoint: .bottom), lineWidth: 1.5))
            .overlay(CardEdge())
            .shadow(color: Color(hex: 0x02061E).opacity(p.isNight ? 0.55 : 0.10), radius: 16, y: 12)
    }
}

/// A thin gold line, used in place of boxes.
struct GoldLine: View {
    @Environment(\.palette) private var p
    var body: some View { Rectangle().fill(p.gold.opacity(0.45)).frame(height: 0.5) }
}

/// Small capitals with wide spacing, for category labels.
struct SmallCaps: View {
    @Environment(\.palette) private var p
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.caption.weight(.semibold))
            .tracking(2.2)
            .foregroundStyle(p.second)
            .multilineTextAlignment(.center)
    }
}

/// The fonts of section 10, chosen by the `script` column.
enum NameFont {
    static let files = ["NotoSerif-Regular.ttf", "NotoSerifEthiopic-Regular.ttf", "NotoSerifEthiopic-SemiBold.ttf",
                        "NotoSerifHebrew-Regular.ttf", "NotoSansSyriac-Regular.ttf", "NotoNaskhArabic-Regular.ttf",
                        "NotoSansCoptic-Regular.ttf", "NotoSansGothic-Regular.ttf", "NotoSerifArmenian-Regular.ttf",
                        "NotoSerifGeorgian-Regular.ttf", "NotoSerifSC-Subset.otf"]

    /// The PostScript name of the font for a script. `nil` means the system font.
    static func postScriptName(script: String) -> String? {
        switch script {
        case "Latin", "Greek", "Cyrillic": "NotoSerif-Regular"
        case "Ethiopic": "NotoSerifEthiopic-Regular"
        case "Hebrew": "NotoSerifHebrew-Regular"
        case "Syriac": "NotoSansSyriac-Regular"
        case "Arabic": "NotoNaskhArabic-Regular"
        case "Coptic": "NotoSansCoptic-Regular"
        case "Gothic": "NotoSansGothic-Regular"
        case "Armenian": "NotoSerifArmenian-Regular"
        case "Georgian": "NotoSerifGeorgian-Regular"
        case "Han": "NotoSerifSC-Regular"
        default: nil
        }
    }

    static func font(script: String, size: CGFloat) -> Font {
        if let name = postScriptName(script: script) { return .custom(name, size: size, relativeTo: .largeTitle) }
        return .system(size: size)
    }

    static func uiFont(script: String, size: CGFloat) -> UIFont {
        postScriptName(script: script).flatMap { UIFont(name: $0, size: size) } ?? .systemFont(ofSize: size)
    }

    /// The script of a piece of text in the app's own languages: Amharic headings use Noto Serif Ethiopic.
    static func heading(_ lang: AppLanguage, _ style: Font.TextStyle = .title2) -> Font {
        // The size at the standard text size; `relativeTo` then grows it once with the person's text size.
        let base = UIFont.preferredFont(forTextStyle: style.uiStyle,
                                        compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)).pointSize
        return lang == .am ? .custom("NotoSerifEthiopic-SemiBold", size: base, relativeTo: style)
                    : .system(style, design: .serif).weight(.semibold)
    }
}

private extension Font.TextStyle {
    var uiStyle: UIFont.TextStyle {
        switch self {
        case .largeTitle: .largeTitle
        case .title: .title1
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .subheadline: .subheadline
        case .callout: .callout
        case .footnote: .footnote
        case .caption: .caption1
        case .caption2: .caption2
        default: .body
        }
    }
}

/// A name in its own letters and its own direction. It scales down to fit and is never cut.
struct NameText: View {
    let text: String
    let script: String
    let isRTL: Bool
    var size: CGFloat = 54
    var lines: Int = 2
    /// A soft light around the letters, for the large name in the halo.
    var glow = false
    @Environment(\.palette) private var p

    init(_ e: NameEntry, size: CGFloat = 54, lines: Int = 2, glow: Bool = false) {
        text = e.original; script = e.script; isRTL = e.isRTL; self.size = size; self.lines = lines; self.glow = glow
    }
    init(text: String, script: String, isRTL: Bool = false, size: CGFloat = 54, lines: Int = 2, glow: Bool = false) {
        self.text = text; self.script = script; self.isRTL = isRTL; self.size = size; self.lines = lines; self.glow = glow
    }

    var body: some View {
        Text(text)
            .font(NameFont.font(script: script, size: size))
            .foregroundStyle(p.text)
            .multilineTextAlignment(.center)
            .lineLimit(lines)
            .minimumScaleFactor(0.25)
            .shadow(color: glow ? p.goldLight.opacity(p.isNight ? 0.85 : 0.40) : .clear, radius: 10)
            .shadow(color: glow ? p.gold.opacity(p.isNight ? 0.55 : 0.25) : .clear, radius: 28)
            .environment(\.layoutDirection, isRTL ? .rightToLeft : .leftToRight)
    }
}

/// The script of the short line when it stands in the place of the name.
func scriptOfLanguage(_ lang: AppLanguage) -> String { lang == .am ? "Ethiopic" : "Latin" }
