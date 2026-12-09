import Foundation

nonisolated extension TournamentStamp {
    /// "1st", the record while it's in progress ("3–1–0"), or nil when a
    /// finished event has no placing noted.
    var resultText: String? {
        guard isFinished else { return record.recordText }
        guard let placing else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .ordinal
        return formatter.string(from: NSNumber(value: placing)) ?? String(placing)
    }

    /// "1st of 32", or the record while it's in progress.
    var placingText: String? {
        guard isFinished, let ordinal = resultText else { return resultText }
        guard let playerCount else { return ordinal }
        return String(localized: .tournamentPlacingOfLabel(ordinal, playerCount))
    }

    /// The city; nil online, where the stamp's title already says so.
    var placeText: String? {
        category == .online ? nil : city
    }
}
