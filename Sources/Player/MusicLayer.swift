import AVFoundation

/// The music under the prayer: one file, looped without a break by cross-fading two players.
@MainActor
final class MusicLayer {
    private var players: [AVAudioPlayer] = []
    private var active = 0
    private var watcher: Timer?
    private var url: URL?
    private var ducked = false
    private var stopWork: DispatchWorkItem?
    private(set) var isRunning = false
    var volume: Double = AppConfig.musicStartVolume { didSet { applyVolume(fade: 0.2) } }

    private var level: Float { Float(volume * (ducked ? AppConfig.musicDuckFactor : 1)) }

    /// Starts the file from its beginning with a fade in. `nil` is silence.
    func start(_ url: URL?) {
        stopNow()
        guard let url, let a = try? AVAudioPlayer(contentsOf: url), let b = try? AVAudioPlayer(contentsOf: url) else { return }
        self.url = url
        players = [a, b]
        active = 0
        for p in players { p.prepareToPlay(); p.volume = 0 }
        a.play()
        a.setVolume(level, fadeDuration: AppConfig.musicFadeIn)
        isRunning = true
        watch()
    }

    private func watch() {
        watcher?.invalidate()
        let t = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        watcher = t
    }

    private func tick() {
        guard isRunning, players.count == 2 else { return }
        let current = players[active]
        guard current.isPlaying else { return }
        let fade = min(AppConfig.musicLoopCrossfade, current.duration / 4)
        if current.duration - current.currentTime <= fade + 0.2 {
            let next = players[1 - active]
            next.currentTime = 0
            next.volume = 0
            next.play()
            next.setVolume(level, fadeDuration: fade)
            current.setVolume(0, fadeDuration: fade)
            active = 1 - active
        }
    }

    private func applyVolume(fade: TimeInterval) {
        guard isRunning, players.count == 2 else { return }
        players[active].setVolume(level, fadeDuration: fade)
    }

    /// Lowers the music to half while a voice speaks, and brings it back gently.
    func duck(_ on: Bool) {
        guard ducked != on else { return }
        ducked = on
        applyVolume(fade: on ? 0.35 : 0.9)
    }

    func pause() { for p in players { p.pause() } }
    func resume() {
        guard isRunning, players.count == 2 else { return }
        players[active].play()
    }

    /// Fades out and stops.
    func fadeOut(_ seconds: Double) {
        guard isRunning else { return }
        for p in players { p.setVolume(0, fadeDuration: seconds) }
        stopWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.stopNow() }
        stopWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds + 0.1, execute: work)
    }

    func stopNow() {
        stopWork?.cancel(); stopWork = nil
        watcher?.invalidate(); watcher = nil
        for p in players { p.stop() }
        players = []
        isRunning = false
        ducked = false
    }
}
