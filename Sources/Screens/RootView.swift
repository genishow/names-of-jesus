import SwiftUI
import StoreKit

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        Themed {
            ZStack {
                Backdrop()
                if settings.onboarded { MainView() } else { OnboardingView() }
            }
            .animation(.easeInOut(duration: 0.6), value: settings.onboarded)
        }
        .preferredColorScheme(settings.colorScheme)
    }
}

/// The three tabs, the small player bar above them, and the full screen player over them.
struct MainView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var player: PrayerPlayer
    @EnvironmentObject private var store: PurchaseStore
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.requestReview) private var requestReview
    @Environment(\.palette) private var p

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                switch model.tab {
                case .pray: PrayView()
                case .names: NamesView()
                case .more: MoreView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // A strip of the background behind the clock, so a scrolled list does not show through it.
            .overlay(alignment: .top) { Color.clear.frame(height: 0).background(p.top, ignoresSafeAreaEdges: .top) }
            if player.isActive { MiniPlayerBar() }
            TabBar()
        }
        .overlay {
            if let summary = player.ended, !model.playerOpen { EndCard(summary: summary, close: closeEndCard) }
        }
        .fullScreenCover(isPresented: $model.playerOpen) {
            Themed { PlayerView(closeEndCard: closeEndCard) }.preferredColorScheme(settings.colorScheme)
        }
        .sheet(isPresented: $model.unlockOpen) {
            Themed { UnlockView() }.preferredColorScheme(settings.colorScheme)
        }
        .sheet(item: $model.openName) { entry in
            Themed { NameDetailView(entry: entry) }.preferredColorScheme(settings.colorScheme)
        }
        .onChange(of: settings.hear) { player.settingsChanged() }
        .onChange(of: settings.language) { player.settingsChanged(); model.rescheduleReminder() }
        .onChange(of: settings.verifiedOnly) { player.settingsChanged() }
        .onChange(of: store.state) { player.settingsChanged() }
        .onChange(of: settings.musicChoice) { player.musicChanged() }
        .onChange(of: settings.musicTrackID) { player.musicChanged() }
        .onChange(of: settings.ownMusicFile) { player.musicChanged() }
        .onChange(of: settings.musicVolume) { player.settingsChanged() }
        .onChange(of: settings.reminderOn) { model.rescheduleReminder() }
        .onChange(of: settings.reminderHour) { model.rescheduleReminder() }
        .onChange(of: settings.reminderMinute) { model.rescheduleReminder() }
        .onChange(of: scenePhase) { if scenePhase == .active { model.rescheduleReminder() } }
        .onAppear { model.rescheduleReminder() }
    }

    /// Closes the end card. On the third day of prayer the system is asked once for a rating.
    private func closeEndCard() {
        player.ended = nil
        model.playerOpen = false
        if settings.prayerDays.count >= AppConfig.ratingDay, !settings.ratingAsked, !Launch.isUITest {
            settings.ratingAsked = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { requestReview() }
        }
    }
}

struct TabBar: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.palette) private var p

    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(p.line).frame(height: 0.5)
            HStack {
                item(.pray, "tab_pray", "sun.max")
                item(.names, "tab_names", "text.book.closed")
                item(.more, "tab_more", "ellipsis")
            }
            .padding(.top, 6)
        }
        .background(p.bottom.opacity(0.92).ignoresSafeArea(edges: .bottom))
    }

    private func item(_ tab: AppModel.Tab, _ key: String, _ icon: String) -> some View {
        let on = model.tab == tab
        return Button {
            model.tab = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon).font(.system(size: 20, weight: on ? .semibold : .regular)).frame(height: 24)
                Text(settings.t(key)).font(.caption2).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            .foregroundStyle(on ? p.gold : p.second)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(settings.t(key))
        .accessibilityIdentifier(key)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// The player shrunk to a small bar above the tabs.
struct MiniPlayerBar: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var player: PrayerPlayer
    @Environment(\.palette) private var p

    var body: some View {
        HStack(spacing: 12) {
            Button {
                model.playerOpen = true
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    if let item = player.current {
                        Text(item.entry.latinLetters).font(.subheadline.weight(.semibold)).foregroundStyle(p.text).lineLimit(1)
                        Text(item.entry.short(settings.language)).font(.caption).foregroundStyle(p.second).lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("miniPlayer")
            Button {
                player.toggle()
            } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill").font(.title3).foregroundStyle(p.gold)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(settings.t(player.isPlaying ? "pause" : "play"))
            Button {
                player.stop()
            } label: {
                Image(systemName: "xmark").font(.subheadline).foregroundStyle(p.second).frame(width: 44, height: 44)
            }
            .accessibilityLabel(settings.t("close"))
        }
        .padding(.leading, Layout.margin).padding(.trailing, 10).padding(.vertical, 4)
        .background(p.card)
    }
}

/// The quiet card at the end of a prayer.
struct EndCard: View {
    let summary: SessionSummary
    let close: () -> Void
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: PurchaseStore
    @Environment(\.palette) private var p

    var body: some View {
        ZStack {
            Backdrop()
            VStack(spacing: 22) {
                Spacer()
                Halo(pulse: 0, slot: 2).frame(width: 220, height: 220)
                    .overlay(Text(settings.t("amen")).font(NameFont.heading(settings.language, .largeTitle)).foregroundStyle(p.text))
                Text(settings.t("session_summary", ["names": String(summary.names), "minutes": String(summary.minutes)]))
                    .font(.system(.title3, design: .serif)).foregroundStyle(p.second).multilineTextAlignment(.center)
                Spacer()
                if !store.isFull {
                    Button(settings.t("unlock_title")) {
                        close()
                        // Wait for the player to close before the full version page opens over the tabs.
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { model.unlockOpen = true }
                    }
                        .font(.subheadline).foregroundStyle(p.gold).frame(minHeight: 44)
                }
                Button(action: close) {
                    Text(settings.t("close")).font(.headline).foregroundStyle(p.text)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .overlay(RoundedRectangle(cornerRadius: 26).stroke(p.gold.opacity(0.6), lineWidth: 1))
                }
                .accessibilityIdentifier("endClose")
            }
            .padding(Layout.margin)
        }
        .transition(.opacity)
    }
}

/// The soft halo of light behind a name. It breathes once in each repeat.
struct Halo: View {
    let pulse: Int
    let slot: Double
    @Environment(\.palette) private var p
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown = false

    var body: some View {
        Circle()
            .fill(RadialGradient(colors: [p.halo, p.halo.opacity(0.35), .clear], center: .center, startRadius: 4, endRadius: 170))
            .overlay(Circle().stroke(p.gold.opacity(0.18), lineWidth: 0.5).padding(26))
            .scaleEffect(reduceMotion ? 1 : (grown ? 1.09 : 1))
            .opacity(reduceMotion ? (grown ? 1 : 0.75) : 1)
            .onChange(of: pulse) {
                let half = max(0.6, slot / 2)
                withAnimation(.easeInOut(duration: half)) { grown = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + half) {
                    withAnimation(.easeInOut(duration: half)) { grown = false }
                }
            }
            .accessibilityHidden(true)
    }
}
