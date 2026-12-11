import SwiftUI
import StoreKit

struct MoreView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: PurchaseStore
    @Environment(\.palette) private var p
    @Environment(\.requestReview) private var requestReview
    @Environment(\.openURL) private var openURL
    @State private var page: Page?

    enum Page: String, Identifiable { case about, privacy; var id: String { rawValue } }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Text(settings.t("settings")).font(NameFont.heading(settings.language, .title)).foregroundStyle(p.text)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.top, 18)

                group("tab_pray") {
                    SettingLabel(text: settings.t("hear"))
                    ForEach(HearMode.allCases, id: \.self) { mode in
                        ChoiceRow(title: settings.t(mode.key), chosen: settings.hear == mode) { settings.hear = mode }
                            .accessibilityIdentifier(mode.key)
                    }
                    GoldLine()
                    RepeatSettings()
                }
                group("music") {
                    MusicSettings()
                    GoldLine()
                    SettingLabel(text: settings.t("timer"))
                    TimerSettings()
                }
                group("tab_names") {
                    Toggle(settings.t("verified_only"), isOn: $settings.verifiedOnly).foregroundStyle(p.text).tint(p.gold)
                        .frame(minHeight: 44).accessibilityIdentifier("verifiedOnly")
                }
                group("daily_reminder") { reminder }
                group("appearance") {
                    SettingLabel(text: settings.t("label_language"))
                    Picker(settings.t("label_language"), selection: $settings.language) {
                        Text(Words.text("lang_english", .en)).tag(AppLanguage.en)
                        Text(Words.text("lang_amharic", .am)).tag(AppLanguage.am)
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("languagePicker")
                    SettingLabel(text: settings.t("appearance"))
                    Picker(settings.t("appearance"), selection: $settings.appearance) {
                        ForEach([Appearance.night, .dawn, .auto], id: \.self) { Text(settings.t($0.key)).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
                group("unlock_title") {
                    if store.isFull {
                        Text(settings.t("unlock_thanks")).font(.system(.body, design: .serif)).foregroundStyle(p.text)
                    } else {
                        link("unlock_title") { model.unlockOpen = true }.accessibilityIdentifier("openUnlock")
                    }
                    link("restore") { Task { await store.restore() } }
                }
                group("about_app") {
                    link("about_app") { page = .about }.accessibilityIdentifier("openAbout")
                    link("privacy") { page = .privacy }.accessibilityIdentifier("openPrivacy")
                    link("rate") { requestReview() }
                    link("feedback") {
                        if AppConfig.supportEmail.contains("@"), let url = URL(string: "mailto:\(AppConfig.supportEmail)") { openURL(url) }
                    }
                    HStack {
                        Text(settings.t("version")).foregroundStyle(p.second)
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "").foregroundStyle(p.second)
                    }
                    .font(.footnote).frame(minHeight: 36)
                }
            }
            .padding(.horizontal, Layout.margin)
            .padding(.bottom, 28)
        }
        .sheet(item: $page) { page in
            Themed {
                switch page {
                case .about: AboutView()
                case .privacy: PrivacyView()
                }
            }
            .preferredColorScheme(settings.colorScheme)
        }
    }

    private var reminder: some View {
        VStack(spacing: 8) {
            Toggle(settings.t("daily_reminder"), isOn: Binding(
                get: { settings.reminderOn },
                set: { on in
                    if on {
                        // Permission is asked here, and only here.
                        Task { settings.reminderOn = await DailyReminder.askPermission() }
                    } else {
                        settings.reminderOn = false
                    }
                }))
                .foregroundStyle(p.text).tint(p.gold).frame(minHeight: 44).accessibilityIdentifier("reminderToggle")
            if settings.reminderOn {
                DatePicker(settings.t("reminder_time"), selection: Binding(
                    get: {
                        Calendar.current.date(bySettingHour: settings.reminderHour, minute: settings.reminderMinute, second: 0, of: Date()) ?? Date()
                    },
                    set: { date in
                        let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                        settings.reminderHour = c.hour ?? AppConfig.reminderHour
                        settings.reminderMinute = c.minute ?? AppConfig.reminderMinute
                    }), displayedComponents: .hourAndMinute)
                    .foregroundStyle(p.text).frame(minHeight: 44)
            }
        }
    }

    private func group<Content: View>(_ key: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SmallCaps(text: settings.t(key))
            Card { VStack(alignment: .leading, spacing: 10) { content() } }
        }
    }

    private func link(_ key: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(settings.t(key)).foregroundStyle(p.text)
                Spacer()
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(p.second)
            }
            .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// A calm scrolling page with a title and a Close button.
struct PageFrame<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Backdrop()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        SmallCaps(text: title)
                        Spacer()
                        Button(settings.t("close")) { dismiss() }.frame(minHeight: 44).accessibilityIdentifier("pageClose")
                    }
                    content
                }
                .padding(Layout.margin)
            }
        }
    }
}

struct AboutView: View {
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.palette) private var p

    var body: some View {
        PageFrame(title: settings.t("about_app")) {
            ForEach(Array(AboutText.sections(settings.language).enumerated()), id: \.offset) { _, section in
                VStack(alignment: .leading, spacing: 10) {
                    Text(section.heading).font(NameFont.heading(settings.language, .title3)).foregroundStyle(p.text)
                        .padding(.top, 8).accessibilityAddTraits(.isHeader)
                    ForEach(Array(section.blocks.enumerated()), id: \.offset) { n, block in
                        switch block {
                        case .text(let s): line(AboutText.filled(s))
                        case .bullet(let s): marked("•", s)
                        case .step(let s): marked("\(stepNumber(section, n)).", s)
                        }
                    }
                }
            }
            GoldLine().padding(.vertical, 8)
            Text(FontLicense.text).font(.caption2).foregroundStyle(p.second)
        }
    }

    private func stepNumber(_ section: AboutSection, _ index: Int) -> Int {
        section.blocks.prefix(index + 1).filter { if case .step = $0 { return true } else { return false } }.count
    }
    private func line(_ s: String) -> some View {
        Text(s).font(.system(.body, design: .serif)).foregroundStyle(p.text).lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
    }
    private func marked(_ mark: String, _ s: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(mark).font(.system(.body, design: .serif)).foregroundStyle(p.gold).frame(minWidth: 18, alignment: .leading)
            line(s)
        }
    }
}

struct PrivacyView: View {
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.palette) private var p
    @Environment(\.openURL) private var openURL

    var body: some View {
        PageFrame(title: settings.t("privacy")) {
            Text(AboutText.privacy(settings.language)).font(.system(.body, design: .serif)).foregroundStyle(p.text).lineSpacing(5)
            if let url = URL(string: AppConfig.privacyPolicyURL), !AppConfig.privacyPolicyURL.isEmpty {
                Button(AppConfig.privacyPolicyURL) { openURL(url) }.font(.footnote).frame(minHeight: 44)
            }
        }
    }
}

/// The full version page: calm, with one button and Restore.
struct UnlockView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: PurchaseStore
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Backdrop()
            VStack(spacing: 22) {
                HStack {
                    Spacer()
                    Button(settings.t("close")) { dismiss() }.frame(minHeight: 44).accessibilityIdentifier("unlockClose")
                }
                Spacer()
                Halo(pulse: 0, slot: 2).frame(width: 180, height: 180)
                    .overlay(ThinCross().stroke(p.gold, lineWidth: 1.2).frame(width: 24, height: 36))
                Text(settings.t("unlock_title")).font(NameFont.heading(settings.language, .title)).foregroundStyle(p.text)
                    .multilineTextAlignment(.center).accessibilityIdentifier("unlockTitle")
                Text(settings.t(store.isFull ? "unlock_thanks" : "unlock_body")).font(.system(.body, design: .serif))
                    .foregroundStyle(p.second).multilineTextAlignment(.center).lineSpacing(5)
                Spacer()
                if !store.isFull {
                    Button {
                        Task { await store.buy() }
                    } label: {
                        // The price is the one the store returns. Without it the button shows the title alone.
                        Text(store.price.map { settings.t("unlock_button", ["price": $0]) } ?? settings.t("unlock_title"))
                            .font(.headline).foregroundStyle(p.isNight ? p.top : .white)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(p.gold, in: RoundedRectangle(cornerRadius: 28))
                    }
                    .disabled(store.busy)
                    .accessibilityIdentifier("unlockButton")
                    Button(settings.t("restore")) { Task { await store.restore() } }
                        .font(.subheadline).frame(minHeight: 44).disabled(store.busy)
                        .accessibilityIdentifier("restoreButton")
                }
            }
            .padding(Layout.margin)
        }
    }
}

/// The licence of the bundled Noto fonts, shown at the foot of the About page.
enum FontLicense {
    static let text: String = Bundle.main.url(forResource: "OFL", withExtension: "txt")
        .flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? "Noto fonts. SIL Open Font License, Version 1.1."
}
