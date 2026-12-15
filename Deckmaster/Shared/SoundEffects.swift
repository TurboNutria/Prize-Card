import AVFoundation

@MainActor
final class SoundEffects {
    enum Cue: String, CaseIterable {
        case stamp = "Passport"
        case deck = "Deck"
        case shuffle = "Shuffle"
        case binder = "Clasp"
        case foil = "Foil"
        case set = "Set"
    }

    static let shared = SoundEffects()
    static let enabledKey = "soundEffects.enabled"

    private var players: [Cue: AVAudioPlayer] = [:]
    private var lastGlint: ContinuousClock.Instant?

    private var isEnabled: Bool {
        UserDefaults.standard.object(forKey: Self.enabledKey) as? Bool ?? true
    }

    func prepareGlint() {
        guard isEnabled, players[.foil]?.isPlaying != true else { return }
        player(for: .foil)?.prepareToPlay()
    }

    func play(_ cue: Cue, once key: String? = nil) {
        let defaults = UserDefaults.standard
        if let key {
            let milestone = "soundEffects.played." + key
            guard !defaults.bool(forKey: milestone) else { return }
            defaults.set(true, forKey: milestone)
        }
        guard isEnabled else { return }
        if cue == .foil {
            if let lastGlint, lastGlint.duration(to: .now) < .seconds(3) { return }
            guard !players.values.contains(where: { $0.isPlaying }) else { return }
        }
        guard let player = player(for: cue) else { return }
        if player.currentTime != 0 { player.currentTime = 0 }
        if player.play(), cue == .foil { lastGlint = .now }
    }

    private func player(for cue: Cue) -> AVAudioPlayer? {
        if let cached = players[cue] { return cached }
        #if os(iOS)
        // Mix with other audio and follow the device's silent switch.
        do { try AVAudioSession.sharedInstance().setCategory(.ambient) }
        catch { return nil }
        #endif
        guard let url = Bundle.main.url(forResource: cue.rawValue, withExtension: "wav"),
              let player = try? AVAudioPlayer(contentsOf: url) else { return nil }
        player.volume = 0.65
        players[cue] = player
        return player
    }
}
