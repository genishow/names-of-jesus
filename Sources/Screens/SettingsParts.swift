import SwiftUI
import UniformTypeIdentifiers

/// One choice in a list of choices, with a gold check on the chosen one.
struct ChoiceRow: View {
    let title: String
    let chosen: Bool
    let action: () -> Void
    @Environment(\.palette) private var p

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title).font(.body).foregroundStyle(p.text).multilineTextAlignment(.leading)
                Spacer()
                if chosen { Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(p.gold) }
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }
}

struct SettingLabel: View {
    let text: String
    @Environment(\.palette) private var p
    var body: some View {
        Text(text.uppercased()).font(.caption2.weight(.semibold)).tracking(1.6).foregroundStyle(p.second)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Repeat count, counting mode, pace and the bell.
struct RepeatSettings: View {
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.palette) private var p
    @State private var custom = ""
    @FocusState private var typing: Bool

    private let columns = [GridItem(.adaptive(minimum: 92), spacing: 10)]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SettingLabel(text: settings.t("repeat"))
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(AppConfig.repeatChoices, id: \.self) { n in
                    let on = settings.repeatCount == n
                    Button { settings.repeatCount = n } label: {
                        Text(n == 0 ? settings.t("listen_only") : String(n))
                            .font(n == 0 ? .footnote : .body.monospacedDigit()).foregroundStyle(on ? (p.isNight ? p.top : .white) : p.text)
                            .lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity, minHeight: 46).padding(.horizontal, 4)
                            .background(on ? p.gold : p.card, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(n == 0 ? settings.t("listen_only") : settings.t("times", ["n": String(n)]))
                    .accessibilityAddTraits(on ? .isSelected : [])
                    .accessibilityIdentifier("repeat_\(n)")
                }
            }
            HStack {
                Text(settings.t("custom_number")).foregroundStyle(p.text)
                Spacer()
                TextField("1–\(AppConfig.largestRepeatCount)", text: $custom)
                    .keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 90, height: 44)
                    .foregroundStyle(p.text).focused($typing)
                    .onChange(of: custom) {
                        let digits = String(custom.filter(\.isNumber).prefix(3))
                        if digits != custom { custom = digits }
                        if let n = Int(digits), (1...AppConfig.largestRepeatCount).contains(n) { settings.repeatCount = n }
                    }
                if typing { Button(settings.t("done")) { typing = false } }
            }
            .onAppear {
                if !AppConfig.repeatChoices.contains(settings.repeatCount) { custom = String(settings.repeatCount) }
            }
            GoldLine()
            ForEach(CountMode.allCases, id: \.self) { mode in
                ChoiceRow(title: settings.t(mode.key), chosen: settings.countMode == mode) { settings.countMode = mode }
            }
            GoldLine()
            SettingLabel(text: settings.t("pace"))
            Picker(settings.t("pace"), selection: $settings.pace) {
                ForEach(Pace.allCases, id: \.self) { Text(settings.t($0.key)).tag($0) }
            }
            .pickerStyle(.segmented)
            Toggle(settings.t("bell"), isOn: $settings.bell).foregroundStyle(p.text).tint(p.gold).frame(minHeight: 44)
        }
    }
}

/// App music, my own music, or silence; and the music volume.
struct MusicSettings: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.palette) private var p
    @State private var picking = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // "App music" is hidden until the owner's tracks are in the app.
            if !model.musicTracks.isEmpty {
                ChoiceRow(title: settings.t("music_app"), chosen: settings.musicChoice == .app) { settings.musicChoice = .app }
                if settings.musicChoice == .app {
                    ForEach(model.musicTracks) { track in
                        let chosen = settings.musicTrackID == track.id || (settings.musicTrackID.isEmpty && track == model.musicTracks.first)
                        ChoiceRow(title: track.title(settings.language), chosen: chosen) { settings.musicTrackID = track.id }
                            .padding(.leading, 20)
                    }
                }
            }
            ChoiceRow(title: settings.t("music_mine"), chosen: settings.musicChoice == .mine) {
                if OwnMusic.url(settings.ownMusicFile) == nil { picking = true } else { settings.musicChoice = .mine }
            }
            .accessibilityIdentifier("musicMine")
            if settings.musicChoice == .mine || !settings.ownMusicFile.isEmpty {
                HStack {
                    Button(settings.t("music_choose")) { picking = true }.frame(minHeight: 44)
                    Spacer()
                    if !settings.ownMusicFile.isEmpty {
                        Button {
                            OwnMusic.removeAll()
                            settings.ownMusicFile = ""
                            if settings.musicChoice == .mine { settings.musicChoice = .none }
                        } label: { Image(systemName: "trash").frame(width: 44, height: 44) }
                            .accessibilityLabel(settings.t("remove"))
                    }
                }
                .padding(.leading, 20)
            }
            ChoiceRow(title: settings.t("music_none"), chosen: settings.musicChoice == .none) { settings.musicChoice = .none }
                .accessibilityIdentifier("musicNone")
            GoldLine()
            SettingLabel(text: settings.t("music_volume"))
            Slider(value: $settings.musicVolume, in: 0...1).tint(p.gold)
                .accessibilityLabel(settings.t("music_volume"))
        }
        .fileImporter(isPresented: $picking, allowedContentTypes: [.audio]) { result in
            // A file that cannot be read is passed over quietly.
            if case .success(let url) = result, let name = OwnMusic.adopt(url) {
                settings.ownMusicFile = name
                settings.musicChoice = .mine
            }
        }
    }
}

/// The timer: minutes, until the category ends, or keep playing.
struct TimerSettings: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var player: PrayerPlayer

    private var choices: [PrayerTimer] { [.off] + AppConfig.timerChoices.map { .minutes($0) } + [.endOfCategory] }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(choices.enumerated()), id: \.offset) { _, choice in
                ChoiceRow(title: settings.timerLabel(choice), chosen: settings.timer == choice) {
                    settings.timer = choice
                    player.timer = choice
                }
            }
        }
    }
}
