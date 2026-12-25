import SwiftData
import SwiftUI

/// Every list the deck has had, newest first. A played list is never
/// rewritten, so each version keeps the cards its matches were played with.
struct DeckVersionsView: View {
    private enum Constants {
        static let notFoundSymbol = "rectangle.stack.badge.minus"
    }

    @Query private var decks: [Deck]

    init(deckID: UUID) {
        var descriptor = FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == deckID })
        descriptor.fetchLimit = 1
        _decks = Query(descriptor)
    }

    var body: some View {
        if let deck = decks.first {
            let versions = (deck.versions ?? []).sorted { $0.number > $1.number }
            List {
                Section {
                    ForEach(versions) { version in
                        NavigationLink(value: Route.deckVersionChanges(deckID: deck.uuid, number: version.number)) {
                            DeckVersionRow(
                                version: version,
                                isCurrent: version.number == versions.first?.number,
                                changeCount: changes(in: version, among: versions).count
                            )
                        }
                    }
                } footer: {
                    Text(.deckVersionsFooter)
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .navigationTitle(.deckVersionsTitle)
        } else {
            ContentUnavailableView { EmptyStateLabel(.deckDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                .themeBackdrop(.quiet)
        }
    }

    private func changes(in version: DeckVersion, among versions: [DeckVersion]) -> [DeckChange] {
        let previous = versions.first { $0.number == version.number - 1 }
        return DeckDiff.changes(from: previous?.sortedCards.map(\.listEntry) ?? [], to: version.sortedCards.map(\.listEntry))
    }
}
