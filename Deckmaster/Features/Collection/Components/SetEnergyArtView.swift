import SwiftData
import SwiftUI

/// Stands in for the logo of a set TCGdex has none for. A set of basic Energy
/// shows its types as a row of overlapping tokens; any other set shows its name.
struct SetEnergyArtView: View {
    private enum Constants {
        static let tokenSize: CGFloat = 32
        static let overlap: CGFloat = 6
    }

    let name: String

    @Query private var cards: [CatalogCard]
    @ScaledMetric(relativeTo: .headline) private var tokenSize = Constants.tokenSize

    init(setID: String, name: String) {
        self.name = name
        _cards = Query(filter: #Predicate<CatalogCard> { $0.setID == setID }, sort: \.sortIndex)
    }

    var body: some View {
        if let types = CardHue.basicEnergyTypes(inCardsNamed: cards.map(\.name)) {
            HStack(spacing: -Constants.overlap) {
                ForEach(types, id: \.self) { type in
                    EnergyTokenView(type: type)
                        .frame(maxWidth: tokenSize)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            SetNameFallback(name: name)
        }
    }
}
