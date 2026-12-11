import SwiftUI

struct PrayView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var player: PrayerPlayer
    @EnvironmentObject private var store: PurchaseStore
    @Environment(\.palette) private var p

    private var continues: Bool { player.isActive || settings.savedPlace != nil }

    var body: some View {
        ScrollView {
            VStack(spacing: 26) {
                VStack(spacing: 8) {
                    Text(settings.t("greeting")).font(NameFont.heading(settings.language, .title)).foregroundStyle(p.text)
                    Text(settings.t("tagline")).font(.system(.body, design: .serif)).foregroundStyle(p.second)
                }
                .multilineTextAlignment(.center)
                // The greeting stops growing here, so the Play button stays on the first screen at the largest text sizes.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.top, 28)

                playButton

                if let name = model.nameOfDay { nameOfDay(name) }

                VStack(alignment: .leading, spacing: 12) {
                    SmallCaps(text: settings.t("categories"))
                    ForEach(model.catalog.categories) { category in categoryCard(category) }
                }

                Text(settings.t("days_of_prayer", ["days": String(settings.prayerDays.count)]))
                    .font(.footnote).foregroundStyle(p.second)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, Layout.margin)
        }
    }

    private var playButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            model.continueOrPlayAll()
        } label: {
            ZStack {
                Halo(pulse: 0, slot: 2).frame(width: 230, height: 230)
                Circle().fill(p.gold).frame(width: 124, height: 124)
                    .shadow(color: p.gold.opacity(0.35), radius: 22)
                Image(systemName: "play.fill").font(.system(size: 42)).foregroundStyle(p.isNight ? p.top : .white)
                    .offset(x: 4)
            }
            .overlay(alignment: .bottom) {
                Text(settings.t(continues ? "continue" : "play_all")).font(.subheadline.weight(.medium)).foregroundStyle(p.second)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(settings.t(continues ? "continue" : "play_all"))
        .accessibilityIdentifier("playButton")
    }

    private func nameOfDay(_ e: NameEntry) -> some View {
        Card {
            HStack(spacing: 14) {
                Button {
                    model.openName = e
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        SmallCaps(text: settings.t("name_of_day"))
                        NameText(e, size: 30, lines: 1).frame(maxWidth: .infinity, alignment: .leading)
                        Text(e.latinLetters).font(.subheadline).foregroundStyle(p.second)
                        Text(e.short(settings.language)).font(.system(.subheadline, design: .serif)).foregroundStyle(p.text)
                            .multilineTextAlignment(.leading)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(settings.t("name_of_day")). \(e.latinLetters). \(e.short(settings.language))")
                if player.hasSound(e) {
                    Button {
                        model.play(.single(e.id))
                    } label: {
                        Image(systemName: "play.circle").font(.system(size: 34, weight: .light)).foregroundStyle(p.gold)
                            .frame(width: 48, height: 48)
                    }
                    .accessibilityLabel(settings.t("play"))
                    .accessibilityIdentifier("playNameOfDay")
                }
            }
        }
    }

    private func categoryCard(_ c: NameCategory) -> some View {
        let open = model.access.categoryOpen(c.order)
        let count = settings.verifiedOnly ? c.verifiedCount : c.count
        return Button {
            if c.isSilent {
                // Signs have no sound: the card opens their list.
                model.namesCategory = c.order
                model.tab = .names
            } else {
                model.play(.category(c.order))
            }
        } label: {
            Card(padding: 16) {
                HStack {
                    Text(c.name(settings.language)).font(NameFont.heading(settings.language, .headline)).foregroundStyle(p.text)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    Text(String(count)).font(.subheadline.monospacedDigit()).foregroundStyle(p.second)
                    Image(systemName: c.isSilent ? "eye" : (open ? "play.fill" : "lock"))
                        .font(.footnote).foregroundStyle(open ? p.gold : p.second).frame(width: 22)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(count == 0)
        .opacity(count == 0 ? 0.5 : 1)
        .accessibilityIdentifier("category_\(c.order)")
        .accessibilityLabel("\(c.name(settings.language)), \(count)")
    }
}
