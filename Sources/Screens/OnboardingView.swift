import SwiftUI

/// First launch: the language, then one calm screen. Nothing else is asked.
struct OnboardingView: View {
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.palette) private var p
    @State private var languageChosen = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            Halo(pulse: 0, slot: 2).frame(width: 200, height: 200)
                .overlay(ThinCross().stroke(p.gold, lineWidth: 1.2).frame(width: 26, height: 38))
            if !languageChosen {
                VStack(spacing: 6) {
                    Text(Words.text("choose_language", .en)).font(.system(.title3, design: .serif))
                    Text(Words.text("choose_language", .am)).font(NameFont.heading(.am, .title3))
                }
                .foregroundStyle(p.text)
                Spacer()
                VStack(spacing: 14) {
                    languageButton(.en, "lang_english")
                    languageButton(.am, "lang_amharic")
                }
            } else {
                Text(settings.t("tagline")).font(NameFont.heading(settings.language, .title2)).foregroundStyle(p.text)
                    .multilineTextAlignment(.center)
                Text(settings.t("intro_line")).font(.system(.title3, design: .serif)).foregroundStyle(p.second)
                    .multilineTextAlignment(.center).lineSpacing(6)
                Spacer()
                Button {
                    settings.onboarded = true
                } label: {
                    Text(settings.t("begin")).font(.headline).foregroundStyle(p.isNight ? p.top : .white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(p.gold, in: RoundedRectangle(cornerRadius: 28))
                }
                .accessibilityIdentifier("beginButton")
            }
        }
        .padding(Layout.margin)
        .animation(.easeInOut(duration: 0.6), value: languageChosen)
    }

    private func languageButton(_ lang: AppLanguage, _ key: String) -> some View {
        Button {
            settings.language = lang
            languageChosen = true
        } label: {
            Text(Words.text(key, lang)).font(.title3.weight(.medium)).foregroundStyle(p.text)
                .frame(maxWidth: .infinity, minHeight: 64)
                .background(p.card, in: RoundedRectangle(cornerRadius: Layout.corner))
                .overlay(RoundedRectangle(cornerRadius: Layout.corner).stroke(p.gold.opacity(0.5), lineWidth: 0.8))
        }
        .accessibilityIdentifier(key)
    }
}

/// A thin line cross.
struct ThinCross: Shape {
    func path(in r: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: r.midX, y: r.minY)); path.addLine(to: CGPoint(x: r.midX, y: r.maxY))
        path.move(to: CGPoint(x: r.minX, y: r.minY + r.height * 0.32)); path.addLine(to: CGPoint(x: r.maxX, y: r.minY + r.height * 0.32))
        return path
    }
}
