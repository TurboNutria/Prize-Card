import SwiftUI

/// A set, or "Pokémon · 20", over its cards. Goes in a `LazyCardGrid`.
struct AllCardsSectionView: View {
    private enum Constants {
        /// Between a section's last row and the next header, and between a
        /// header and its cards.
        static let sectionSpacing: CGFloat = 24
        static let headerSpacing: CGFloat = 8
        static let symbolSpacing: CGFloat = 6
    }

    let section: AllCardsViewData.Section
    /// Every section's cards, to swipe through from any of them.
    let siblings: [String]
    let isFirst: Bool

    var body: some View {
        Section {
            ForEach(section.items) { item in
                NavigationLink(value: Route.card(id: item.id, siblings: siblings)) {
                    AllCardsCardCell(item: item)
                }
                .buttonStyle(.plain)
                .routeZoomTarget(.card(id: item.id))
            }
        } header: {
            header
                .font(.headline)
                .foregroundStyle(.themeInk)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
                // The grid already puts its row spacing around the header.
                .padding(.top, isFirst ? 0 : Constants.sectionSpacing - CardGridSpacing.row)
                .padding(.bottom, Constants.headerSpacing - CardGridSpacing.row)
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
