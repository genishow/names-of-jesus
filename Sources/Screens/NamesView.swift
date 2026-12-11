import SwiftUI

/// All names grouped by category, with search, filters and favorites.
struct NamesView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.palette) private var p
    @State private var filter = NameFilter()
    @State private var favoritesOnly = false

    private var rows: [NameEntry] {
        var list = model.visibleNames
        if favoritesOnly { list = list.filter { settings.favorites.contains($0.id) } }
        return NameSearch.filter(list, filter)
    }

    var body: some View {
        let rows = self.rows
        VStack(spacing: 12) {
            Picker("", selection: $favoritesOnly) {
                Text(settings.t("all")).tag(false)
                Text(settings.t("favorites")).tag(true)
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("namesSegment")

            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundStyle(p.second)
                    TextField(settings.t("search"), text: $filter.text)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .foregroundStyle(p.text)
                        .accessibilityIdentifier("searchField")
                    if !filter.text.isEmpty {
                        Button { filter.text = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(p.second) }
                            .accessibilityLabel(settings.t("close"))
                    }
                }
                .padding(.horizontal, 12).frame(minHeight: 44)
                .background(p.card, in: RoundedRectangle(cornerRadius: 14))
                filterMenu
            }

            if favoritesOnly && settings.favorites.isEmpty {
                Spacer()
                Text(settings.t("favorites_empty")).font(.system(.body, design: .serif)).foregroundStyle(p.second)
                    .multilineTextAlignment(.center).padding(Layout.margin)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0, pinnedViews: []) {
                        if favoritesOnly {
                            Button { model.play(.favorites) } label: {
                                Label(settings.t("play"), systemImage: "play.fill").font(.subheadline.weight(.medium))
                                    .foregroundStyle(p.gold).frame(minHeight: 44)
                            }
                            .accessibilityIdentifier("playFavorites")
                        }
                        ForEach(model.catalog.categories) { category in
                            let inCategory = rows.filter { $0.themeOrder == category.order }
                            if !inCategory.isEmpty {
                                HStack {
                                    SmallCaps(text: category.name(settings.language))
                                    Spacer()
                                    Text(String(inCategory.count)).font(.caption.monospacedDigit()).foregroundStyle(p.second)
                                }
                                .padding(.top, 22).padding(.bottom, 8)
                                GoldLine()
                                ForEach(inCategory) { e in
                                    NameRow(entry: e)
                                    Rectangle().fill(p.line).frame(height: 0.5)
                                }
                            }
                        }
                    }
                    .padding(.bottom, 24)
                }
            }
        }
        .padding(.horizontal, Layout.margin)
        .padding(.top, 12)
        .onAppear(perform: takeCategory)
        .onChange(of: model.namesCategory) { takeCategory() }
    }

    private func takeCategory() {
        if let c = model.namesCategory {
            filter = NameFilter(category: c)
            favoritesOnly = false
            model.namesCategory = nil
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker(settings.t("label_source"), selection: $filter.verified) {
                Text(settings.t("all")).tag(Bool?.none)
                Text(settings.t("filter_verified")).tag(Bool?.some(true))
                if !settings.verifiedOnly { Text(settings.t("badge_old_book")).tag(Bool?.some(false)) }
            }
            Menu(settings.t("label_category")) {
                Picker(settings.t("label_category"), selection: $filter.category) {
                    Text(settings.t("all")).tag(Int?.none)
                    ForEach(model.catalog.categories) { c in Text(c.name(settings.language)).tag(Int?.some(c.order)) }
                }
            }
            Menu(settings.t("label_language")) {
                Picker(settings.t("label_language"), selection: $filter.language) {
                    Text(settings.t("all")).tag(String?.none)
                    ForEach(model.catalog.languages, id: \.self) { l in Text(l).tag(String?.some(l)) }
                }
            }
        } label: {
            let active = filter.verified != nil || filter.category != nil || filter.language != nil
            Image(systemName: active ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                .font(.title3).foregroundStyle(active ? p.gold : p.second).frame(width: 44, height: 44)
        }
        .accessibilityLabel(settings.t("categories"))
        .accessibilityIdentifier("filterMenu")
    }
}

/// One name in the list: the original word, the Latin letters and the short line. No badge here.
struct NameRow: View {
    let entry: NameEntry
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.palette) private var p

    var body: some View {
        Button {
            model.openName = entry
        } label: {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.original).font(NameFont.font(script: entry.script, size: 22)).foregroundStyle(p.text)
                        .lineLimit(2).minimumScaleFactor(0.5)
                        .environment(\.layoutDirection, entry.isRTL ? .rightToLeft : .leftToRight)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(entry.latinLetters).font(.subheadline).foregroundStyle(p.second)
                    Text(entry.isSign ? settings.t("sign_note") : entry.short(settings.language))
                        .font(.system(.subheadline, design: .serif)).foregroundStyle(p.second).lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                if settings.favorites.contains(entry.id) {
                    Image(systemName: "heart.fill").font(.caption).foregroundStyle(p.gold)
                }
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(entry.latinLetters). \(entry.short(settings.language))")
        .accessibilityIdentifier("name_\(entry.id)")
    }
}

/// "About this name".
struct NameDetailView: View {
    let entry: NameEntry
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var player: PrayerPlayer
    @EnvironmentObject private var store: PurchaseStore
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @State private var unlock = false
    @State private var shareImage: ShareImage?

    var body: some View {
        let lang = settings.language
        let short = entry.short(lang)
        let full = entry.full(lang)
        let open = store.access.detailOpen(entry)
        ZStack {
            Backdrop()
            ScrollView {
                VStack(spacing: 20) {
                    HStack {
                        SmallCaps(text: settings.t("about_name"))
                        Spacer()
                        Button(settings.t("close")) { dismiss() }.frame(minHeight: 44).accessibilityIdentifier("detailClose")
                    }
                    // 1. The word and its Latin letters
                    ZStack {
                        Halo(pulse: 0, slot: 2).frame(width: 240, height: 240)
                        NameText(entry, size: 52, lines: 3, glow: true).padding(.horizontal, 8)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(entry.latinLetters). \(short)")
                    Text(entry.latinLetters).font(.system(.title2, design: .serif)).foregroundStyle(p.text).multilineTextAlignment(.center)

                    // 7. The buttons
                    HStack(spacing: 28) {
                        if entry.isSign {
                            Text(settings.t("sign_note")).font(.subheadline).foregroundStyle(p.second)
                        } else if player.hasSound(entry) {
                            round("play.fill", settings.t("play")) {
                                if player.play(.single(entry.id)) {
                                    dismiss()
                                    // Opened from the tabs: let this page close before the player opens.
                                    if !model.playerOpen {
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { model.playerOpen = true }
                                    }
                                }
                            }
                            .accessibilityIdentifier("detailPlay")
                        } else {
                            Text(settings.t("sound_soon")).font(.subheadline).foregroundStyle(p.second).multilineTextAlignment(.center)
                                .accessibilityIdentifier("soundSoon")
                        }
                        let loved = settings.favorites.contains(entry.id)
                        round(loved ? "heart.fill" : "heart", settings.t("favorites")) { settings.toggleFavorite(entry.id) }
                            .accessibilityIdentifier("detailHeart")
                        round("square.and.arrow.up", settings.t("share")) { shareImage = ShareCard.render(entry, settings: settings) }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 16) {
                            // 2. Reading, language, category
                            row("label_say", entry.sayIt)
                            row("label_language", entry.language)
                            row("label_category", entry.themeName(lang))
                            GoldLine()
                            // 3. Meaning
                            row("label_meaning", short, serif: true)
                            // 4. What the book says: only when it differs from the short line
                            if Fold.plain(full) != Fold.plain(short) {
                                if open { row("label_book_says", full, serif: true) }
                            }
                            GoldLine()
                            // 5. The source badge
                            badge
                            // 6. History
                            if open {
                                GoldLine()
                                row("label_history", entry.history(lang), serif: true)
                            }
                        }
                    }
                    if !open {
                        VStack(spacing: 6) {
                            Text(settings.t("history_locked")).font(.system(.subheadline, design: .serif)).foregroundStyle(p.second)
                                .multilineTextAlignment(.center).accessibilityIdentifier("historyLocked")
                            Button(settings.t("unlock_title")) { unlock = true }.frame(minHeight: 44)
                                .accessibilityIdentifier("detailUnlock")
                        }
                    }
                }
                .padding(Layout.margin)
            }
        }
        .sheet(isPresented: $unlock) { Themed { UnlockView() }.preferredColorScheme(settings.colorScheme) }
        .sheet(item: $shareImage) { ShareSheet(image: $0.image) }
    }

    /// A gold check mark for a verified source; a small book outline for an old book source.
    private var badge: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: entry.verified ? "checkmark.seal.fill" : "book.closed")
                .foregroundStyle(entry.verified ? p.gold : p.second)
                .accessibilityHidden(true)
            Text("\(settings.t(entry.verified ? "filter_verified" : "badge_old_book")): \(entry.source)")
                .font(.subheadline).foregroundStyle(p.text)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(entry.verified ? "badgeVerified" : "badgeOldBook")
    }

    private func row(_ key: String, _ value: String, serif: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(settings.t(key).uppercased()).font(.caption2.weight(.semibold)).tracking(1.6).foregroundStyle(p.second)
            Text(value).font(serif ? .system(.body, design: .serif) : .body).foregroundStyle(p.text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func round(_ icon: String, _ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.title3).foregroundStyle(p.gold).frame(width: 52, height: 52)
                .overlay(Circle().stroke(p.gold.opacity(0.5), lineWidth: 0.8))
        }
        .accessibilityLabel(label)
    }
}
