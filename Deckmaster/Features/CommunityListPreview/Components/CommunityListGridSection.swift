import SwiftUI

/// "Pokémon · 20" over the list's cards, greyed where the collection falls
/// short. Read-only: nothing here is a deck yet.
struct CommunityListGridSection: View {
    private enum Constants {
        static let cellWidth: CGFloat = 100
        static let headerSpacing: CGFloat = 8
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
    }

    let section: DeckDetailViewData.Section

    @ScaledMetric(relativeTo: .body) private var cellWidth = Constants.cellWidth

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.headerSpacing) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.themeInk)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: cellWidth), spacing: Constants.columnSpacing)], spacing: Constants.rowSpacing) {
                ForEach(section.cells) { cell in
                    DeckCardCell(cell: cell)
                }
            }
        }
    }

    private var title: LocalizedStringResource {
        switch section.category {
        case .pokemon: .deckDetailPokemonHeader(section.cardCount)
        case .trainer: .deckDetailTrainerHeader(section.cardCount)
        case .energy: .deckDetailEnergyHeader(section.cardCount)
        case nil: .deckDetailOtherHeader(section.cardCount)
        }
    }
}
