import SwiftData
import SwiftUI

/// Every deck, archived ones last, to pick the one the passport shows.
struct SignatureDeckPickerView: View {
    let selectedDeckID: UUID?
    let onChoose: (UUID?) -> Void

    @Query(sort: [SortDescriptor(\Deck.lastPlayedAt, order: .reverse), SortDescriptor(\Deck.updatedAt, order: .reverse)])
    private var decks: [Deck]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let active = decks.filter { !$0.isArchived }
        let archived = decks.filter(\.isArchived)
        Form {
            Group {
                Section {
                    SignatureDeckRow(deck: nil, isSelected: selectedDeckID == nil) { choose(nil) }
                }
                if !active.isEmpty {
                    Section(.profileSignatureDeckDecksHeader) {
                        ForEach(active) { deck in
                            SignatureDeckRow(deck: deck, isSelected: deck.uuid == selectedDeckID) { choose(deck.uuid) }
                        }
                    }
                }
                if !archived.isEmpty {
                    Section(.profileSignatureDeckArchivedHeader) {
                        ForEach(archived) { deck in
                            SignatureDeckRow(deck: deck, isSelected: deck.uuid == selectedDeckID) { choose(deck.uuid) }
                        }
                    }
                }
            }
            .themedRowBackground()
        }
        .themedGroupedList()
        .navigationTitle(.profileSignatureDeckTitle)
        .inlineNavigationTitle()
    }

    private func choose(_ id: UUID?) {
        onChoose(id)
        #if os(iOS)
        dismiss()
        #endif
    }
}
