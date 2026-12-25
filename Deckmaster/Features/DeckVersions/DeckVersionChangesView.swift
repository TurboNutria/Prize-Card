import SwiftData
import SwiftUI

/// What changed from the previous version: cards added, removed, and
/// counts that went up or down. Swapping a printing for a reprint isn't a change.
struct DeckVersionChangesView: View {
    private enum Constants {
        static let notFoundSymbol = "rectangle.stack.badge.minus"
        static let noChangesSymbol = "equal.circle"
    }

    let number: Int

    @Query private var decks: [Deck]

    init(deckID: UUID, number: Int) {
        self.number = number
        var descriptor = FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == deckID })
        descriptor.fetchLimit = 1
        _decks = Query(descriptor)
    }

    var body: some View {
        let versions = decks.first?.versions ?? []
        if let version = versions.first(where: { $0.number == number }) {
            let previous = versions.first { $0.number == number - 1 }
            let changes = DeckDiff.changes(from: previous?.sortedCards.map(\.listEntry) ?? [], to: version.sortedCards.map(\.listEntry))
            List {
                Group {
                    section(.deckVersionsAddedHeader, changes.filter { $0.kind == .added })
                    section(.deckVersionsChangedHeader, changes.filter { $0.kind == .changed })
                    section(.deckVersionsRemovedHeader, changes.filter { $0.kind == .removed })
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .overlay {
                if changes.isEmpty {
                    ContentUnavailableView { EmptyStateLabel(.deckVersionsNoChangesLabel, symbol: Constants.noChangesSymbol, tone: .decks) }
                }
            }
            .navigationTitle(title(hasPrevious: previous != nil))
            .inlineNavigationTitle()
        } else {
            ContentUnavailableView { EmptyStateLabel(.deckDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                .themeBackdrop(.quiet)
        }
    }

    @ViewBuilder
    private func section(_ title: LocalizedStringResource, _ changes: [DeckChange]) -> some View {
        if !changes.isEmpty {
            Section(title) {
                ForEach(changes, id: \.self) { change in
                    DeckChangeRow(change: change)
                }
            }
        }
    }

    /// "v2 → v3", or "v1" for the first list.
    private func title(hasPrevious: Bool) -> String {
        let current = String(localized: .deckDetailVersionLabel(number))
        guard hasPrevious else { return current }
        return "\(String(localized: .deckDetailVersionLabel(number - 1))) → \(current)"
    }
}
