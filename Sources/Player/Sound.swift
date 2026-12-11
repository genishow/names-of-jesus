import AVFoundation

/// Reading sound files into memory and making the bell.
enum Sound {
    /// Everything the voice and bell layers play is brought to this one format.
    static let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!

    static func frames(_ seconds: Double) -> AVAudioFrameCount {
        AVAudioFrameCount(max(1, (seconds * format.sampleRate).rounded()))
    }
    static func seconds(_ buffer: AVAudioPCMBuffer) -> Double { Double(buffer.frameLength) / format.sampleRate }

    static func silence(_ seconds: Double) -> AVAudioPCMBuffer {
        let n = frames(seconds)
        let b = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: n)!
        b.frameLength = n   // a new buffer is already filled with zeros
        return b
    }

    /// Reads a clip, converts it to the common format and gives it a tiny fade at both ends.
    static func load(_ url: URL) -> AVAudioPCMBuffer? {
        guard let file = try? AVAudioFile(forReading: url), file.length > 0 else { return nil }
        let source = file.processingFormat
        guard let input = AVAudioPCMBuffer(pcmFormat: source, frameCapacity: AVAudioFrameCount(file.length)),
              (try? file.read(into: input)) != nil, input.frameLength > 0 else { return nil }
        let out: AVAudioPCMBuffer
        if source.sampleRate == format.sampleRate && source.channelCount == 1 && source.commonFormat == .pcmFormatFloat32 {
            out = input
        } else {
            guard let converter = AVAudioConverter(from: source, to: format) else { return nil }
            let capacity = AVAudioFrameCount(Double(input.frameLength) * format.sampleRate / source.sampleRate) + 1024
            guard let converted = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: capacity) else { return nil }
            var given = false
            var error: NSError?
            let status = converter.convert(to: converted, error: &error) { _, outStatus in
                if given { outStatus.pointee = .endOfStream; return nil }
                given = true
                outStatus.pointee = .haveData
                return input
            }
            guard status != .error, error == nil, converted.frameLength > 0 else { return nil }
            out = converted
        }
        fade(out, seconds: 0.006)
        return out
    }

    static func fade(_ buffer: AVAudioPCMBuffer, seconds: Double) {
        guard let data = buffer.floatChannelData?[0] else { return }
        let n = Int(buffer.frameLength)
        let ramp = min(n / 2, Int(seconds * format.sampleRate))
        guard ramp > 0 else { return }
        for i in 0..<ramp {
            let g = Float(i) / Float(ramp)
            data[i] *= g
            data[n - 1 - i] *= g
        }
    }

    /// A short, soft, warm bell, like a small hand bell heard from far away. Made in code.
    static func bell(seconds: Double = 2.0, gain: Float = 0.16) -> AVAudioPCMBuffer {
        let n = frames(seconds)
        let b = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: n)!
        b.frameLength = n
        let data = b.floatChannelData![0]
        // The partials of a small bell: (times the base tone, loudness, how fast it dies away).
        let base = 659.25
        let partials: [(Double, Double, Double)] = [(1.0, 1.0, 2.2), (2.0, 0.45, 3.2), (2.76, 0.28, 4.5), (5.4, 0.12, 7.0), (8.9, 0.05, 10.0)]
        let rate = format.sampleRate
        for i in 0..<Int(n) {
            let t = Double(i) / rate
            var v = 0.0
            for (ratio, level, decay) in partials { v += level * exp(-decay * t) * sin(2 * .pi * base * ratio * t) }
            let attack = min(1.0, t / 0.012)
            data[i] = Float(v * attack) * gain
        }
        fade(b, seconds: 0.05)
        return b
    }

    /// A sound placed inside a stretch of silence, so that it fills a whole part of the plan.
    static func placed(_ sound: AVAudioPCMBuffer, after offset: Double = 0, total seconds: Double) -> AVAudioPCMBuffer {
        let n = max(frames(seconds), 1)
        let b = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: n)!
        b.frameLength = n
        let start = min(Int(n), offset <= 0 ? 0 : Int(frames(offset)))
        let count = min(Int(n) - start, Int(sound.frameLength))
        if count > 0, let from = sound.floatChannelData?[0], let to = b.floatChannelData?[0] {
            (to + start).update(from: from, count: count)
            // When the part is shorter than the sound, let it die away quickly at the end.
            if Int(sound.frameLength) > count {
                let ramp = min(count, Int(0.08 * format.sampleRate))
                for i in 0..<ramp { to[start + count - 1 - i] *= Float(i) / Float(ramp) }
            }
        }
        return b
    }
}

/// The folders of sound inside the app.
struct AudioFolder {
    let root: URL
    let library: ClipLibrary

    init(root: URL) {
        self.root = root
        library = ClipLibrary(folder: root)
    }

    /// The `audio` folder bundled with the app.
    static func bundled() -> AudioFolder {
        AudioFolder(root: Bundle.main.resourceURL!.appendingPathComponent("audio", isDirectory: true))
    }

    func url(_ clip: String) -> URL { root.appendingPathComponent(clip) }
}

/// One of the owner's music tracks, listed in `audio/music/music.json`.
struct MusicTrack: Codable, Identifiable, Equatable {
    let id: String
    let title_en: String
    let title_am: String
    let file: String
    func title(_ lang: AppLanguage) -> String { lang == .am ? title_am : title_en }
}

extension AudioFolder {
    /// The tracks whose files are really in the app.
    func musicTracks() -> [MusicTrack] {
        let folder = root.appendingPathComponent("music", isDirectory: true)
        guard let data = try? Data(contentsOf: folder.appendingPathComponent("music.json")),
              let tracks = try? JSONDecoder().decode([MusicTrack].self, from: data) else { return [] }
        return tracks.filter { FileManager.default.fileExists(atPath: folder.appendingPathComponent($0.file).path) }
    }
    func musicURL(_ track: MusicTrack) -> URL { root.appendingPathComponent("music").appendingPathComponent(track.file) }
}

/// The person's own music file, copied into the app's storage.
enum OwnMusic {
    static var folder: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let url = base.appendingPathComponent("music", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
    static func url(_ name: String) -> URL? {
        guard !name.isEmpty else { return nil }
        let u = folder.appendingPathComponent(name)
        return FileManager.default.fileExists(atPath: u.path) ? u : nil
    }
    /// Copies a picked file in and returns its stored name. `nil` when it cannot be read or played.
    static func adopt(_ picked: URL) -> String? {
        let scoped = picked.startAccessingSecurityScopedResource()
        defer { if scoped { picked.stopAccessingSecurityScopedResource() } }
        let ext = picked.pathExtension.isEmpty ? "m4a" : picked.pathExtension
        let name = "own-\(Int(Date().timeIntervalSince1970)).\(ext)"
        let target = folder.appendingPathComponent(name)
        do {
            try FileManager.default.copyItem(at: picked, to: target)
            _ = try AVAudioPlayer(contentsOf: target)   // only keep a file that plays
            removeAll(except: name)
            return name
        } catch {
            try? FileManager.default.removeItem(at: target)
            return nil
        }
    }
    static func removeAll(except keep: String = "") {
        for f in (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [] where f != keep {
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(f))
        }
    }
}
