import SwiftUI

/// A set, or "Pokémon · 20", over its cards at the chosen zoom.
struct AllCardsSectionView: View {
    private enum Constants {
        static let headerSpacing: CGFloat = 8
        static let symbolSpacing: CGFloat = 6
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
    }

    let section: AllCardsViewData.Section

    @AppStorage(CardGridZoom.storageKey) private var zoom = CardGridZoom.medium
    @ScaledMetric(relativeTo: .body) private var textScale = 1.0

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.headerSpacing) {
            header
                .font(.headline)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: zoom.minimumWidth(scaledBy: textScale)), spacing: Constants.columnSpacing)], spacing: Constants.rowSpacing) {
                ForEach(section.items) { item in
                    NavigationLink(value: Route.card(id: item.id)) {
                        AllCardsCardCell(item: item)
                    }
                    .buttonStyle(.plain)
                    .routeZoomTarget(.card(id: item.id))
                }
            }
        }
    }

    @ViewBuilder
    private var header: some View {
        let count = section.items.count
        switch section.heading {
        case .set(_, let name, let symbolURL):
            HStack(spacing: Constants.symbolSpacing) {
                // The symbol keeps its space while empty; a heading without one starts flush.
                if symbolURL != nil {
                    SetSymbolView(symbolURL: symbolURL)
                }
                Text(.allCardsSetHeader(name, count))
            }
        case .category(let category):
            Text(title(for: category, count: count))
        }
    }

    private func title(for category: CardCategory?, count: Int) -> LocalizedStringResource {
        switch category {
        case .pokemon: .allCardsPokemonHeader(count)
        case .trainer: .allCardsTrainerHeader(count)
        case .energy: .allCardsEnergyHeader(count)
        case nil: .allCardsOtherHeader(count)
        }
    }
}
