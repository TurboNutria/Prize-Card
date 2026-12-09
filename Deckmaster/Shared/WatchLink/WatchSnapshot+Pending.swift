import Foundation

nonisolated extension WatchSnapshot {
    /// With the watch's own matches the iPhone hasn't counted yet, so records
    /// move as soon as a match is logged. Testing stays out of deck records,
    /// as on the iPhone.
    func counting(_ matches: [WatchLoggedMatch]) -> WatchSnapshot {
        var snapshot = self
        let counted = Set(recentMatchIDs)
        for match in matches.sorted(by: { $0.date < $1.date }) where !counted.contains(match.id) {
            snapshot.count(match)
        }
        return snapshot
    }

    private mutating func count(_ match: WatchLoggedMatch) {
        if let index = decks.firstIndex(where: { $0.id == match.deckID }) {
            if !match.destination.isTesting {
                decks[index].record.add(match.result)
                if let opponent = match.opponent {
                    decks[index].matchups[opponent.id, default: WinLossRecord()].add(match.result)
                }
            }
            decks[index].lastPlayedAt = max(decks[index].lastPlayedAt ?? match.date, match.date)
        }
        if let eventID = match.destination.eventID, let index = events.firstIndex(where: { $0.id == eventID }) {
            events[index].record.add(match.result)
            events[index].nextRound = events[index].nextRound.map { $0 + 1 }
        }
        if let opponent = match.opponent {
            let limit = max(recentOpponents.count, 1)
            recentOpponents.removeAll { $0.id == opponent.id }
            recentOpponents.insert(opponent, at: 0)
            recentOpponents = Array(recentOpponents.prefix(limit))
        }
    }
}
