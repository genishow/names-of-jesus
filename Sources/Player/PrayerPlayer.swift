import AVFoundation
import MediaPlayer
import UIKit

/// The sound engine and the queue. It needs no screen: tests drive it directly.
///
/// Each name is scheduled on the audio clock as one unbroken run of buffers: the name, a bell and a
/// silence for each repeat, the meaning, the pause. The voice layer and the bell layer get buffers of
/// the same length side by side, so they stay in step and keep time with the screen locked.
@MainActor
final class PrayerPlayer: ObservableObject {
    // What the screens read
    @Published private(set) var queue: [QueueItem] = []
    @Published private(set) var index = 0
    @Published private(set) var scope: QueueScope = .all
    /// True from Play until the end card or Stop.
    @Published private(set) var isActive = false
    @Published private(set) var isPlaying = false
    @Published private(set) var phase: Phase = .listen
    @Published private(set) var repeatTotal = 0
    @Published private(set) var waitingForTap = false
    /// The category whose title card is showing.
    @Published private(set) var titleCard: NameCategory?
    /// Goes up by one at the start of each repeat, so the halo can breathe once in each.
    @Published private(set) var pulse = 0
    @Published private(set) var slotLength = AppConfig.shortestSlot
    /// Set when a prayer ends; the end card shows it.
    @Published var ended: SessionSummary?
    @Published var timer: PrayerTimer = .off { didSet { timerChanged() } }

    var current: QueueItem? { queue.indices.contains(index) ? queue[index] : nil }

    private let catalog: NameCatalog
    private let audio: AudioFolder
    private let settings: AppSettings
    /// Asked each time a queue is built, so a purchase takes effect at once.
    var isFull: () -> Bool = { false }

    private let engine = AVAudioEngine()
    private let voice = AVAudioPlayerNode()
    private let bellNode = AVAudioPlayerNode()
    private let music = MusicLayer()
    private let bellSound = Sound.bell()
    /// For the light on the screen: when each part began, and how loud the voice is.
    let aura = Aura()
    private var silences: [AVAudioFrameCount: AVAudioPCMBuffer] = [:]
    private var wired = false

    /// One scheduled stretch of sound.
    private struct Part: Sendable {
        enum Kind: Sendable, Equatable { case title, listen, repeating(Int), meaning, pause, tapBell, closingBell, amen }
        let kind: Kind
        let item: Int
        let duration: Double
        let speaks: Bool
        var isLastOfName = false
        var isLastOfPrayer = false
    }
    private var timeline: [Part] = []
    private var sounding: Part?
    /// Goes up whenever the scheduled sound is thrown away, so late callbacks are ignored.
    private var generation = 0

    private struct TapState { let item: Int; let repeats: Int; var done = 0; let slot: Double; let meaning: (String, AVAudioPCMBuffer)? }
    private var tap: TapState?

    private var summary = SessionSummary()
    private var timerLeft: Double?
    private var appActive = true
    private var interrupted = false
    private var observers: [NSObjectProtocol] = []
    private var closing = false
    private var sessionEndWork: DispatchWorkItem?

    init(catalog: NameCatalog, audio: AudioFolder, settings: AppSettings) {
        self.catalog = catalog
        self.audio = audio
        self.settings = settings
        timer = settings.timer
        observe()
        remoteCommands()
    }

    // MARK: Queues

    /// A single name played from its page or the Name of the day does not move the saved place.
    private var keepsPlace: Bool { if case .single = scope { return false } else { return true } }

    private var options: QueueOptions {
        QueueOptions(verifiedOnly: settings.verifiedOnly, hear: settings.hear, language: settings.language, isFull: isFull())
    }

    func makeQueue(_ scope: QueueScope) -> [QueueItem] {
        QueueBuilder.build(catalog, scope: scope, options: options, library: audio.library, favorites: settings.favorites)
    }

    /// True when the name can be heard with the settings in use.
    func hasSound(_ e: NameEntry) -> Bool { QueueBuilder.hasSound(e, options, audio.library) }

    /// Starts a prayer. Returns false, quietly, when there is nothing to play.
    @discardableResult
    func play(_ scope: QueueScope, startAt id: Int? = nil) -> Bool {
        let q = makeQueue(scope)
        guard !q.isEmpty else { return false }
        flush()
        sessionEndWork?.cancel()
        closing = false
        ended = nil
        queue = q
        self.scope = scope
        index = id.flatMap { want in q.firstIndex { $0.id == want } } ?? 0
        summary = SessionSummary()
        timer = settings.timer
        timerChanged()
        guard startEngine() else { return false }
        isActive = true
        isPlaying = true
        startMusic()
        scheduleName(index)
        voice.play(); bellNode.play()
        updateNowPlaying()
        return true
    }

    /// Continues where the person stopped: that name again from its beginning.
    @discardableResult
    func continuePrayer() -> Bool {
        guard let place = settings.savedPlace else { return play(.all) }
        return play(place.scope, startAt: place.currentID)
    }

    /// Called when a setting that changes the queue was changed during a prayer.
    func settingsChanged() {
        music.volume = settings.musicVolume
        guard isActive, !closing else { return }
        let id = current?.id
        let q = makeQueue(scope)
        guard !q.isEmpty else { return }
        queue = q
        if let id, let i = q.firstIndex(where: { $0.id == id }) { index = i } else { index = min(index, q.count - 1) }
    }

    func musicChanged() {
        music.volume = settings.musicVolume
        guard isActive, !closing else { return }
        startMusic()
        if !isPlaying { music.pause() }
    }

    // MARK: Controls

    func toggle() { isPlaying ? pause() : resume() }

    func pause() {
        guard isActive, isPlaying else { return }
        voice.pause(); bellNode.pause(); music.pause()
        isPlaying = false
        updateNowPlaying()
    }

    func resume() {
        guard isActive, !isPlaying else { return }
        guard startEngine() else { return }
        voice.play(); bellNode.play(); music.resume()
        isPlaying = true
        interrupted = false
        updateNowPlaying()
    }

    func next() {
        guard isActive, !closing else { return }
        if index + 1 < queue.count { jump(index + 1) } else { flush(); scheduleClosing(); restartNodes() }
    }

    func previous() {
        guard isActive, !closing else { return }
        jump(max(0, index - 1))
    }

    private func jump(_ i: Int) {
        flush()
        scheduleName(i)
        restartNodes()
    }

    private func restartNodes() { if isPlaying { voice.play(); bellNode.play() } }

    /// Ends the prayer at once, with no end card.
    func stop() {
        flush()
        aura.clear()
        music.stopNow()
        isActive = false
        isPlaying = false
        closing = false
        titleCard = nil
        endSession()
        updateNowPlaying()
    }

    /// One tap on the screen counts one repeat ("I tap for each repeat").
    func tapRepeat() {
        guard waitingForTap, var t = tap else { return }
        t.done += 1
        tap = t
        flush(keepTap: true)
        if t.done >= t.repeats {
            finishTapName(t)
        } else {
            beginTapRepeat(t)
        }
        restartNodes()
    }

    // MARK: Scheduling

    private func silence(_ frames: AVAudioFrameCount) -> AVAudioPCMBuffer {
        if let b = silences[frames] { return b }
        let b = AVAudioPCMBuffer(pcmFormat: Sound.format, frameCapacity: frames)!
        b.frameLength = frames
        if silences.count > 64 { silences.removeAll() }
        silences[frames] = b
        return b
    }

    private func schedule(_ part: Part, voiceBuffer: AVAudioPCMBuffer? = nil, bell: Bool = false) {
        let frames = voiceBuffer?.frameLength ?? Sound.frames(part.duration)
        let v = voiceBuffer ?? silence(frames)
        let b = bell ? Sound.placed(bellSound, total: Double(frames) / Sound.format.sampleRate) : silence(frames)
        let token = generation
        voice.scheduleBuffer(v, completionCallbackType: .dataPlayedBack) { [weak self] _ in
            Task { @MainActor [weak self] in self?.partEnded(part, token) }
        }
        bellNode.scheduleBuffer(b)
        timeline.append(part)
        if sounding == nil { advance() }
    }

    private func advance() {
        guard !timeline.isEmpty else { sounding = nil; return }
        let part = timeline.removeFirst()
        sounding = part
        partBegan(part)
    }

    private func partEnded(_ part: Part, _ token: Int) {
        guard token == generation else { return }
        summary.seconds += part.duration
        if let left = timerLeft { timerLeft = left - part.duration }
        if part.speaks { music.duck(false) }
        if part.kind == .listen, let t = tap, t.item == part.item, t.done == 0, !waitingForTap {
            if appActive { beginTapRepeat(t) } else { finishTapName(t, timedRepeatsFrom: 1) }
        }
        if part.isLastOfName { nameFinished(part.item) }
        if part.isLastOfPrayer { finishPrayer(); return }
        advance()
    }

    private func partBegan(_ part: Part) {
        if part.speaks { music.duck(true) }
        switch part.kind {
        case .title:
            phase = .title
            if queue.indices.contains(part.item) { titleCard = catalog.category(queue[part.item].entry.themeOrder) }
            setIndex(part.item)
        case .listen:
            titleCard = nil
            phase = .listen
            setIndex(part.item)
            aura.mark(.name, length: part.duration)
        case .repeating(let n):
            phase = .repeating(n)
            pulse += 1
            aura.mark(.repeatSlot, length: part.duration)
        case .meaning:
            phase = .meaning
            aura.mark(.meaning, length: part.duration)
        case .pause:
            phase = .pause
            scheduleWhatFollows(part.item)
        case .tapBell:
            break
        case .closingBell, .amen:
            titleCard = nil
        }
    }

    private func setIndex(_ i: Int) {
        guard queue.indices.contains(i) else { return }
        if index != i { index = i }
        if keepsPlace { settings.savedPlace = SavedPlace(scope: scope, currentID: queue[i].id) }
        updateNowPlaying()
    }

    /// Loads and schedules one name. A name whose clip cannot be read is passed over quietly.
    private func scheduleName(_ start: Int) {
        var i = start
        while i < queue.count {
            let item = queue[i]
            guard let lead = Sound.load(audio.url(item.leadClip)) else { i += 1; continue }
            let meaning: (String, AVAudioPCMBuffer)? = item.meaningClip.flatMap { path in
                Sound.load(audio.url(path)).map { (path, $0) }
            }
            // The title comes before the first name of each category.
            let wantsTitle = item.startsCategory
            var titleBuffer: AVAudioPCMBuffer?
            let titlePath = Clip.category(item.entry.themeOrder, settings.language)
            if wantsTitle, audio.library.has(titlePath) { titleBuffer = Sound.load(audio.url(titlePath)) }

            let repeats = settings.repeatCount
            let plan = Timing.plan(item: item, leadDuration: Sound.seconds(lead), meaningDuration: meaning.map { Sound.seconds($0.1) },
                                   titleClip: titleBuffer == nil ? nil : titlePath,
                                   titleDuration: titleBuffer.map(Sound.seconds) ?? 0,
                                   repeats: repeats, pace: settings.pace, bell: settings.bell)
            let slot = Timing.slot(clip: Sound.seconds(lead), pace: settings.pace)
            repeatTotal = repeats
            slotLength = slot
            let byTap = settings.countMode == .tap && repeats > 0 && appActive
            tap = byTap ? TapState(item: i, repeats: repeats, slot: slot, meaning: meaning) : nil

            for (n, s) in plan.segments.enumerated() {
                let last = n == plan.segments.count - 1
                switch s.phase {
                case .title:
                    let buffer = titleBuffer.map { Sound.placed($0, after: Timing.titleLead, total: s.duration) }
                    schedule(Part(kind: .title, item: i, duration: s.duration, speaks: titleBuffer != nil), voiceBuffer: buffer, bell: s.bell)
                case .listen:
                    schedule(Part(kind: .listen, item: i, duration: s.duration, speaks: true), voiceBuffer: lead)
                case .repeating(let k):
                    if byTap { continue }
                    schedule(Part(kind: .repeating(k), item: i, duration: s.duration, speaks: false), bell: s.bell)
                case .meaning:
                    if byTap { continue }
                    schedule(Part(kind: .meaning, item: i, duration: s.duration, speaks: true), voiceBuffer: meaning?.1)
                case .pause:
                    if byTap { continue }
                    schedule(Part(kind: .pause, item: i, duration: s.duration, speaks: false, isLastOfName: last))
                }
            }
            return
        }
        // Nothing left that can be played.
        scheduleClosing()
    }

    private func beginTapRepeat(_ t: TapState) {
        waitingForTap = true
        phase = .repeating(t.done + 1)
        pulse += 1
        if settings.bell {
            schedule(Part(kind: .tapBell, item: t.item, duration: Sound.seconds(bellSound), speaks: false), bell: true)
        }
    }

    /// The rest of a name counted by taps: any repeats the app must time itself, the meaning and the pause.
    private func finishTapName(_ t: TapState, timedRepeatsFrom first: Int? = nil) {
        waitingForTap = false
        tap = nil
        if let first, first <= t.repeats {
            for k in first...t.repeats {
                schedule(Part(kind: .repeating(k), item: t.item, duration: t.slot, speaks: false), bell: settings.bell)
            }
        }
        if let m = t.meaning {
            schedule(Part(kind: .meaning, item: t.item, duration: Sound.seconds(m.1), speaks: true), voiceBuffer: m.1)
        }
        schedule(Part(kind: .pause, item: t.item, duration: AppConfig.pauseAfterName, speaks: false, isLastOfName: true))
    }

    /// Called as the pause after a name begins: the next name is loaded and queued behind it, so there is no gap.
    private func scheduleWhatFollows(_ i: Int) {
        let nextIndex = i + 1
        var timeUp = false
        switch timer {
        case .off: break
        case .minutes: timeUp = (timerLeft ?? 1) <= AppConfig.pauseAfterName
        case .endOfCategory:
            if queue.indices.contains(nextIndex), queue.indices.contains(i) {
                timeUp = queue[nextIndex].entry.themeOrder != queue[i].entry.themeOrder
            }
        }
        if nextIndex >= queue.count || timeUp {
            scheduleClosing()
        } else {
            scheduleName(nextIndex)
        }
    }

    /// A closing bell and the spoken word "Amen" when its clip exists.
    private func scheduleClosing() {
        closing = true
        let amenPath = Clip.amen(settings.language)
        let amen = audio.library.has(amenPath) ? Sound.load(audio.url(amenPath)) : nil
        schedule(Part(kind: .closingBell, item: index, duration: 2.2, speaks: false, isLastOfPrayer: amen == nil), bell: settings.bell)
        if let amen {
            schedule(Part(kind: .amen, item: index, duration: Sound.seconds(amen) + 0.4, speaks: true, isLastOfPrayer: true),
                     voiceBuffer: Sound.placed(amen, total: Sound.seconds(amen) + 0.4))
        }
    }

    private func nameFinished(_ i: Int) {
        summary.names += 1
        settings.prayerDays.record(Date())
        // Continue will start with the name that follows.
        if !keepsPlace {
            // One name played from its page leaves the place in the prayer alone.
        } else if queue.indices.contains(i + 1) {
            settings.savedPlace = SavedPlace(scope: scope, currentID: queue[i + 1].id)
        } else {
            settings.savedPlace = nil
        }
    }

    private func finishPrayer() {
        timeline.removeAll(); sounding = nil
        generation += 1
        voice.stop(); bellNode.stop()
        music.fadeOut(AppConfig.musicFadeOut)
        isPlaying = false
        isActive = false
        closing = false
        waitingForTap = false
        tap = nil
        ended = summary
        updateNowPlaying()
        // Let the music fade out before the audio session is given back.
        let work = DispatchWorkItem { [weak self] in
            guard let self, !self.isActive else { return }
            self.endSession()
        }
        sessionEndWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + AppConfig.musicFadeOut + 0.5, execute: work)
    }

    private func flush(keepTap: Bool = false) {
        generation += 1
        if wired { voice.stop(); bellNode.stop() }
        timeline.removeAll()
        sounding = nil
        music.duck(false)
        if !keepTap { tap = nil; waitingForTap = false }
    }

    private func timerChanged() {
        if case .minutes(let n) = timer { timerLeft = Double(n) * 60 } else { timerLeft = nil }
    }

    // MARK: Engine and session

    /// The block that measures the voice. It runs on the sound thread, so it is made outside the main actor.
    nonisolated private static func meter(_ aura: Aura) -> AVAudioNodeTapBlock {
        return { buffer, _ in
            guard let samples = buffer.floatChannelData?[0] else { return }
            let count = Int(buffer.frameLength)
            guard count > 0 else { return }
            var sum: Float = 0
            var i = 0
            while i < count {
                let v = samples[i]
                sum += v * v
                i += 4
            }
            let rms = (sum / Float((count + 3) / 4)).squareRoot()
            aura.level = min(1, rms * 5)
        }
    }

    private func startEngine() -> Bool {
        if !wired {
            engine.attach(voice); engine.attach(bellNode)
            engine.connect(voice, to: engine.mainMixerNode, format: Sound.format)
            engine.connect(bellNode, to: engine.mainMixerNode, format: Sound.format)
            bellNode.volume = 0.9
            // Measures how loud the voice is, for the light on the screen. It changes nothing in the sound.
            voice.installTap(onBus: 0, bufferSize: 2048, format: Sound.format, block: PrayerPlayer.meter(aura))
            wired = true
        }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            if !engine.isRunning { try engine.start() }
            return true
        } catch {
            return false   // stay quiet: nothing plays and nothing is shown
        }
    }

    private func endSession() {
        engine.stop()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func startMusic() {
        music.volume = settings.musicVolume
        music.start(musicURL())
    }

    private func musicURL() -> URL? {
        switch settings.musicChoice {
        case .none: return nil
        case .mine: return OwnMusic.url(settings.ownMusicFile)
        case .app:
            let tracks = audio.musicTracks()
            guard let track = tracks.first(where: { $0.id == settings.musicTrackID }) ?? tracks.first else { return nil }
            return audio.musicURL(track)
        }
    }

    private func observe() {
        let center = NotificationCenter.default
        func on(_ name: Notification.Name, _ handler: @escaping @MainActor (PrayerPlayer, Notification) -> Void) {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] note in
                let userInfo = note.userInfo
                MainActor.assumeIsolated {
                    guard let self else { return }
                    handler(self, Notification(name: name, object: nil, userInfo: userInfo))
                }
            })
        }
        on(AVAudioSession.interruptionNotification) { me, note in
            guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
            if type == .began {
                if me.isPlaying { me.pause(); me.interrupted = true }
            } else if me.interrupted {
                let raw = note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
                if AVAudioSession.InterruptionOptions(rawValue: raw).contains(.shouldResume) { me.resume() }
                me.interrupted = false
            }
        }
        on(AVAudioSession.routeChangeNotification) { me, note in
            guard let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
                  AVAudioSession.RouteChangeReason(rawValue: raw) == .oldDeviceUnavailable else { return }
            me.pause()   // headphones were pulled out
        }
        on(.AVAudioEngineConfigurationChange) { me, _ in
            guard me.isActive, me.isPlaying else { return }
            if !me.engine.isRunning { try? me.engine.start() }
            me.voice.play(); me.bellNode.play()
        }
        on(UIApplication.didBecomeActiveNotification) { me, _ in me.appActive = true }
        on(UIApplication.willResignActiveNotification) { me, _ in
            me.appActive = false
            // With the screen locked the app keeps time by itself.
            if me.waitingForTap, let t = me.tap {
                me.flush(keepTap: true)
                me.finishTapName(t, timedRepeatsFrom: t.done + 1)
                me.restartNodes()
            }
        }
    }

    // MARK: Lock screen and Control Center

    private func remoteCommands() {
        let c = MPRemoteCommandCenter.shared()
        func add(_ command: MPRemoteCommand, _ action: @escaping @MainActor (PrayerPlayer) -> Void) {
            command.isEnabled = true
            command.addTarget { [weak self] _ in
                guard let self else { return .commandFailed }
                Task { @MainActor in action(self) }
                return .success
            }
        }
        add(c.playCommand) { $0.resume() }
        add(c.pauseCommand) { $0.pause() }
        add(c.togglePlayPauseCommand) { $0.toggle() }
        add(c.nextTrackCommand) { $0.next() }
        add(c.previousTrackCommand) { $0.previous() }
    }

    private func updateNowPlaying() {
        let center = MPNowPlayingInfoCenter.default()
        guard isActive, let item = current else { center.nowPlayingInfo = nil; return }
        let e = item.entry
        let short = e.short(settings.language)
        var info: [String: Any] = [:]
        // In "My language only" the short line takes the place of the name.
        info[MPMediaItemPropertyTitle] = item.meaningLeads ? short : e.original
        info[MPMediaItemPropertyArtist] = item.meaningLeads ? e.original : short
        info[MPMediaItemPropertyAlbumTitle] = e.themeName(settings.language)
        info[MPNowPlayingInfoPropertyPlaybackRate] = isPlaying ? 1.0 : 0.0
        info[MPNowPlayingInfoPropertyPlaybackQueueIndex] = index
        info[MPNowPlayingInfoPropertyPlaybackQueueCount] = queue.count
        center.nowPlayingInfo = info
    }
}
