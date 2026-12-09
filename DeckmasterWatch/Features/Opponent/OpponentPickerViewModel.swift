import Foundation
import Observation

/// Recent opponents first, then the trainer's own and the format's most
/// played, narrowed by the search text.
@Observable
final class OpponentPickerViewModel {
    let deck: WatchDeck
    var searchText = ""
    private let recent: [WatchArchetype]
    private let others: [WatchArchetype]

    init(deck: WatchDeck, snapshot: WatchSnapshot?) {
        self.deck = deck
        let choices = snapshot?.opponentChoices(for: deck) ?? (recent: [], others: [])
        recent = choices.recent
        others = choices.others
    }

    var recentShown: [WatchArchetype] {
        filtered(recent)
    }

    var othersShown: [WatchArchetype] {
        filtered(others)
    }

    func matchup(against archetype: WatchArchetype) -> WinLossRecord? {
        deck.matchups[archetype.id]
    }

    private func filtered(_ archetypes: [WatchArchetype]) -> [WatchArchetype] {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return archetypes }
        return archetypes.filter { $0.name.localizedStandardContains(query) }
    }
}
