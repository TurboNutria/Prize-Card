import SwiftUI

/// How much the trainer has collected and built: counts only, never values.
struct TrainerCollectionSection: View {
    let collection: TrainerStats.Collection
    let decks: TrainerStats.Decks

    var body: some View {
        GlassSection(title: Text(.trainerCollectionHeader).font(.sectionTitle).foregroundStyle(.themeInk), titleStyle: .primary) {
            row(.trainerUniqueCardsLabel, collection.uniqueCards)
            row(.trainerCopiesLabel, collection.copies)
            row(.trainerCompleteSetsLabel, collection.completeSets)
            row(.trainerBindersLabel, collection.binders)
            row(.trainerDecksLabel, decks.active)
            // With a single format, its row would only repeat the decks above.
            if decks.byFormat.count > 1 {
                ForEach(decks.byFormat, id: \.format) { entry in
                    row(entry.format.title, entry.count)
                }
            }
            if decks.archived > .zero {
                row(.trainerArchivedDecksLabel, decks.archived)
            }
        }
        .labeledContentStyle(RowLabeledContentStyle(valueStyle: .primary.opacity(0.78)))
    }

    private func row(_ title: LocalizedStringResource, _ value: Int) -> some View {
        LabeledContent {
            Text(value, format: .number)
                .monospacedDigit()
        } label: {
            Text(title)
        }
    }
}
