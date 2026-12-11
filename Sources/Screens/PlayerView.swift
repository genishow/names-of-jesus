import SwiftUI

/// The full screen player: one name fills the screen.
struct PlayerView: View {
    let closeEndCard: () -> Void
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var player: PrayerPlayer
    @Environment(\.palette) private var p
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sheet: PlayerSheet?
    @State private var detail: NameEntry?
    @State private var shareImage: ShareImage?

    var body: some View {
        ZStack {
            Backdrop(aura: player.aura)
            if let item = player.current {
                VStack(spacing: 0) {
                    topBar(item)
                    Spacer(minLength: 8)
                    center(item)
                    Spacer(minLength: 8)
                    controls
                    smallButtons(item)
                }
                .padding(.horizontal, Layout.margin)
                .padding(.bottom, 10)
            }
            if let category = player.titleCard { TitleCard(category: category).transition(.opacity) }
            if let summary = player.ended { EndCard(summary: summary, close: closeEndCard) }
        }
        // The player is one fixed screen. Its text stops growing here so that every control stays on it.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .animation(.easeInOut(duration: 0.6), value: player.index)
        .animation(.easeInOut(duration: 0.6), value: player.titleCard)
        .animation(.easeInOut(duration: 0.6), value: player.ended != nil)
        .gesture(DragGesture(minimumDistance: 30).onEnded { g in
            if g.translation.height > 80, abs(g.translation.width) < 80 { model.playerOpen = false }
        })
        .sheet(item: $sheet) { s in
            Themed { PlayerSheetView(sheet: s) }.preferredColorScheme(settings.colorScheme)
                .presentationDetents([.medium, .large])
        }
        .sheet(item: $detail) { e in
            Themed { NameDetailView(entry: e) }.preferredColorScheme(settings.colorScheme)
        }
        .sheet(item: $shareImage) { ShareSheet(image: $0.image) }
        .onAppear { keepAwake() }
        .onChange(of: player.isPlaying) { keepAwake() }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onChange(of: player.isActive) {
            // Stopped from the lock screen with nothing to show: close.
            if !player.isActive && player.ended == nil { model.playerOpen = false }
        }
    }

    /// The screen stays awake while a prayer plays and the player is open.
    private func keepAwake() { UIApplication.shared.isIdleTimerDisabled = player.isPlaying }

    private func topBar(_ item: QueueItem) -> some View {
        ZStack {
            VStack(spacing: 4) {
                SmallCaps(text: item.entry.themeName(settings.language))
                Text(settings.t("counter", ["n": String(player.index + 1), "total": String(player.queue.count)]))
                    .font(.caption.monospacedDigit()).foregroundStyle(p.second)
                    .accessibilityIdentifier("queuePlace")
            }
            .padding(.horizontal, 48)
            HStack {
                Button {
                    model.playerOpen = false
                } label: {
                    Image(systemName: "chevron.down").font(.body.weight(.medium)).foregroundStyle(p.second).frame(width: 44, height: 44)
                }
                .accessibilityLabel(settings.t("close"))
                .accessibilityIdentifier("playerClose")
                Spacer()
            }
        }
        .padding(.top, 6)
    }

    private func center(_ item: QueueItem) -> some View {
        let e = item.entry
        let short = e.short(settings.language)
        return VStack(spacing: 14) {
            ZStack {
                NameLight(aura: player.aura).frame(width: 320, height: 320)
                // The name swells and glows a little with the voice.
                SlowClock { t in
                    let voice = player.aura.voice(at: t)
                    Group {
                        if item.meaningLeads {
                            // "My language only": the short line is the large word.
                            NameText(text: short, script: scriptOfLanguage(settings.language), size: 44, lines: 3, glow: true)
                        } else {
                            NameText(e, size: 58, lines: 2, glow: true)
                        }
                    }
                    .padding(.horizontal, 6)
                    .frame(maxWidth: 252)
                    .scaleEffect(1 + 0.06 * voice)
                    .shadow(color: p.goldLight.opacity(0.7 * voice), radius: 22)
                }
                .id(e.id)
                .transition(.soft(reduceMotion: reduceMotion))
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                if player.waitingForTap { player.tapRepeat() } else { detail = e }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(e.latinLetters). \(short)")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { if player.waitingForTap { player.tapRepeat() } else { detail = e } }
            .accessibilityIdentifier("playerName")

            VStack(spacing: 6) {
                if item.meaningLeads {
                    NameText(e, size: 22, lines: 1)
                }
                Text(e.latinLetters).font(.system(.title3, design: .serif)).foregroundStyle(p.text)
                Text(e.sayIt).font(.subheadline).foregroundStyle(p.second)
            }
            .multilineTextAlignment(.center)
            .id("under-\(e.id)")
            .transition(.opacity)

            phaseLine
            if !item.meaningLeads {
                SlowClock { t in
                    let swell = player.aura.swell(.meaning, at: t)
                    Text(short).font(.system(.body, design: .serif)).foregroundStyle(p.text).multilineTextAlignment(.center)
                        .minimumScaleFactor(0.7)
                        .scaleEffect(1 + 0.06 * swell)
                        .shadow(color: p.goldLight.opacity(0.9 * swell), radius: 14)
                }
                    .id("short-\(e.id)").transition(.opacity)
            }
            Text(e.source).font(.caption).foregroundStyle(p.second).multilineTextAlignment(.center)
        }
    }

    private var phaseLine: some View {
        let text: String
        switch player.phase {
        case .title: text = " "
        case .listen: text = settings.t("phase_listen")
        case .repeating(let n):
            let counter = settings.t("counter", ["n": String(n), "total": String(player.repeatTotal)])
            text = player.waitingForTap ? "\(settings.t("tap_to_count"))  ·  \(counter)" : "\(settings.t("phase_repeat"))  ·  \(counter)"
        case .meaning: text = settings.t("phase_meaning")
        case .pause: text = " "
        }
        return Text(text).font(.footnote.weight(.semibold)).tracking(1.2).foregroundStyle(p.gold)
            .frame(minHeight: 20)
            .accessibilityIdentifier("phaseLine")
    }

    private var controls: some View {
        HStack(spacing: 44) {
            Button { player.previous() } label: {
                Image(systemName: "backward.end").font(.title2).foregroundStyle(p.text).frame(width: 52, height: 52)
            }
            .accessibilityLabel(settings.t("previous"))
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                player.toggle()
            } label: {
                ZStack {
                    GoldBall(size: 80)
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill").font(.system(size: 30))
                        .foregroundStyle(goldInk).offset(x: player.isPlaying ? 0 : 2)
                }
            }
            .buttonStyle(Pressable())
            .accessibilityLabel(settings.t(player.isPlaying ? "pause" : "play"))
            .accessibilityIdentifier("playPause")
            Button { player.next() } label: {
                Image(systemName: "forward.end").font(.title2).foregroundStyle(p.text).frame(width: 52, height: 52)
            }
            .accessibilityLabel(settings.t("next"))
            .accessibilityIdentifier("nextName")
        }
        .padding(.vertical, 12)
    }

    private func smallButtons(_ item: QueueItem) -> some View {
        let e = item.entry
        let loved = settings.favorites.contains(e.id)
        return HStack {
            small(loved ? "heart.fill" : "heart", settings.t("favorites"), on: loved) { settings.toggleFavorite(e.id) }
            small("repeat", settings.t("repeat")) { sheet = .repeats }
            small("music.note", settings.t("music"), on: settings.musicChoice != .none) { sheet = .music }
            small("timer", settings.t("timer"), on: player.timer != .off) { sheet = .timer }
            small("square.and.arrow.up", settings.t("share")) { shareImage = ShareCard.render(e, settings: settings) }
        }
    }

    private func small(_ icon: String, _ label: String, on: Bool = false, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.body).foregroundStyle(on ? p.gold : p.second)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .accessibilityLabel(label)
    }
}

/// The card shown when a queue moves into a new category.
struct TitleCard: View {
    let category: NameCategory
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.palette) private var p

    var body: some View {
        ZStack {
            Backdrop()
            VStack(spacing: 18) {
                GoldLine().frame(width: 60)
                Text(category.name(settings.language)).font(NameFont.heading(settings.language, .largeTitle))
                    .foregroundStyle(p.text).multilineTextAlignment(.center)
                GoldLine().frame(width: 60)
            }
            .padding(Layout.margin)
        }
        .accessibilityIdentifier("titleCard")
    }
}

enum PlayerSheet: String, Identifiable {
    case repeats, music, timer
    var id: String { rawValue }
}

struct PlayerSheetView: View {
    let sheet: PlayerSheet
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.palette) private var p

    var body: some View {
        ZStack {
            Backdrop()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Text(settings.t(title)).font(NameFont.heading(settings.language, .title3)).foregroundStyle(p.text)
                        Spacer()
                        Button(settings.t("done")) { dismiss() }.frame(minHeight: 44)
                    }
                    switch sheet {
                    case .repeats: RepeatSettings()
                    case .music: MusicSettings()
                    case .timer: TimerSettings()
                    }
                }
                .padding(Layout.margin)
            }
        }
    }

    private var title: String {
        switch sheet {
        case .repeats: "repeat"
        case .music: "music"
        case .timer: "timer"
        }
    }
}

struct ShareImage: Identifiable {
    let id = UUID()
    let image: UIImage
}

/// The system share sheet.
struct ShareSheet: UIViewControllerRepresentable {
    let image: UIImage
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [image], applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// The one image made when a name is shared.
struct ShareCard: View {
    let entry: NameEntry
    let language: AppLanguage
    private let p = Palette.night

    var body: some View {
        ZStack {
            p.background
            Circle().fill(RadialGradient(colors: [p.halo, p.halo.opacity(0.3), .clear], center: .center, startRadius: 4, endRadius: 330))
                .frame(width: 660, height: 660).offset(y: -90)
            VStack(spacing: 26) {
                Spacer()
                Text(entry.original).font(NameFont.font(script: entry.script, size: 120)).foregroundStyle(p.text)
                    .multilineTextAlignment(.center).minimumScaleFactor(0.2).lineLimit(2)
                    .environment(\.layoutDirection, entry.isRTL ? .rightToLeft : .leftToRight)
                Text(entry.latinLetters).font(.system(size: 44, design: .serif)).foregroundStyle(p.text)
                Text(entry.short(language)).font(language == .am ? .custom("NotoSerifEthiopic-Regular", size: 40) : .system(size: 40, design: .serif))
                    .foregroundStyle(p.second).multilineTextAlignment(.center)
                Spacer()
                Rectangle().fill(p.gold.opacity(0.5)).frame(width: 120, height: 1)
                Text(entry.source).font(.system(size: 28)).foregroundStyle(p.second).multilineTextAlignment(.center)
                Text(AppConfig.appName.uppercased()).font(.system(size: 24, weight: .semibold)).tracking(6).foregroundStyle(p.gold)
            }
            .padding(80)
        }
        .frame(width: 1080, height: 1350)
        .environment(\.colorScheme, .dark)
    }

    @MainActor
    static func render(_ e: NameEntry, settings: AppSettings) -> ShareImage? {
        let renderer = ImageRenderer(content: ShareCard(entry: e, language: settings.language))
        renderer.scale = 1
        return renderer.uiImage.map { ShareImage(image: $0) }
    }
}
