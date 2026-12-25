import SwiftData
import SwiftUI

/// The deck's cards as a grid, to pick one as hero or background.
struct DeckCardChoiceView: View {
    private enum Constants {
        static let cellWidth: CGFloat = 100
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
        static let selectedSymbol = "checkmark.circle.fill"
        static let selectedPadding: CGFloat = 4
        static let noneSymbol = "rectangle.on.rectangle"
    }

    let title: LocalizedStringResource
    let cardIDs: [String]
    @Binding var selection: String?
    /// Offered first when the choice may be left empty.
    var noneTitle: LocalizedStringResource?

    @Query private var cards: [CatalogCard]
    @Environment(\.dismiss) private var dismiss
    @ScaledMetric(relativeTo: .body) private var cellWidth = Constants.cellWidth

    init(title: LocalizedStringResource, cardIDs: [String], selection: Binding<String?>, noneTitle: LocalizedStringResource? = nil) {
        self.title = title
        self.cardIDs = cardIDs
        _selection = selection
        self.noneTitle = noneTitle
        _cards = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        let byID = Dictionary(cards.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        ScrollView {
            VStack(alignment: .leading) {
                if let noneTitle {
                    Button {
                        choose(nil)
                    } label: {
                        Label(noneTitle, systemImage: selection == nil ? Constants.selectedSymbol : Constants.noneSymbol)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityAddTraits(selection == nil ? .isSelected : [])
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: cellWidth), spacing: Constants.columnSpacing)], spacing: Constants.rowSpacing) {
                    ForEach(cardIDs, id: \.self) { cardID in
                        let isSelected = cardID == selection
                        Button {
                            choose(cardID)
                        } label: {
                            CardImageView(imageBaseURL: byID[cardID]?.imageBaseURL, cardName: byID[cardID]?.name)
                                .overlay(alignment: .topLeading) {
                                    if isSelected {
                                        Image(systemName: Constants.selectedSymbol)
                                            .symbolRenderingMode(.multicolor)
                                            .font(.title3)
                                            .padding(Constants.selectedPadding)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text(byID[cardID]?.name ?? cardID))
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }
                }
            }
            .padding()
        }
        .themeBackdrop(.quiet)
        .navigationTitle(title)
        .inlineNavigationTitle()
    }

    private func choose(_ cardID: String?) {
        selection = cardID
        dismiss()
    }
}
