import SwiftUI

/// "Pokémon · 20" over the section's cards, at the chosen zoom.
struct DeckCardGridSection: View {
    private enum Constants {
        static let headerSpacing: CGFloat = 8
        static let headerPadding: CGFloat = 16
        static let columnSpacing: CGFloat = 12
        static let rowSpacing: CGFloat = 16
        static let printingSymbol = "square.stack.3d.up"
        static let replaceSymbol = "arrow.left.arrow.right"
        static let removeSymbol = "trash"
    }

    let section: DeckDetailViewData.Section
    /// Every section's cards, to swipe through from any of them.
    let siblings: [String]
    let titleStyle: Color
    let onAction: (DeckCardAction, DeckDetailViewData.Cell) -> Void

    @Environment(\.cardGridZoom) private var zoom
    @ScaledMetric(relativeTo: .body) private var textScale = 1.0

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.headerSpacing) {
            Text(title)
                .font(.headline)
                .foregroundStyle(titleStyle)
                .padding(.horizontal, Constants.headerPadding)
                .accessibilityAddTraits(.isHeader)
            CardRowsLayout(
                minimumWidth: zoom.minimumWidth(scaledBy: textScale),
                columnSpacing: Constants.columnSpacing,
                rowSpacing: Constants.rowSpacing
            ) {
                ForEach(section.cells) { cell in
                    NavigationLink(value: Route.card(id: cell.id, siblings: siblings)) {
                        DeckCardCell(cell: cell)
                    }
                    .id(cell.id)
                    .buttonStyle(.plain)
                    .routeZoomTarget(.card(id: cell.id))
                    .contextMenu {
                        Button(.deckDetailChangePrintingButton, systemImage: Constants.printingSymbol) { onAction(.changePrinting, cell) }
                        Button(.deckDetailReplaceButton, systemImage: Constants.replaceSymbol) { onAction(.replace, cell) }
                        Button(.importReviewRemoveButton, systemImage: Constants.removeSymbol, role: .destructive) { onAction(.remove, cell) }
                    }
                }
            }
            .animation(Motion.layout, value: section.cells.map(\.id))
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
