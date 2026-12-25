import SwiftData
import SwiftUI

struct PrintingPickerContentView: View {
    private enum Constants {
        static let cellWidth: CGFloat = 100
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
        static let labelSpacing: CGFloat = 4
        static let currentSymbol = "checkmark.circle.fill"
        static let currentPadding: CGFloat = 4
        static let labelLineLimit = 1
    }

    let card: CatalogCard
    let viewModel: PrintingPickerViewModel
    let onPick: (PickedCard) -> Void

    @Query private var sameName: [CatalogCard]
    @Query private var sets: [CatalogSet]
    @Query private var owned: [OwnedCard]
    @ScaledMetric(relativeTo: .body) private var cellWidth = Constants.cellWidth

    init(card: CatalogCard, viewModel: PrintingPickerViewModel, onPick: @escaping (PickedCard) -> Void) {
        self.card = card
        self.viewModel = viewModel
        self.onPick = onPick
        let name = card.normalizedName
        _sameName = Query(filter: #Predicate<CatalogCard> { $0.normalizedName == name })
    }

    var body: some View {
        let setsByID = Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
        let quantities = owned.reduce(into: [String: Int]()) { $0[$1.cardID, default: 0] += $1.quantity }
        let printings = ([card] + sameName.filter(card.isPrinting(of:))).sorted {
            (setsByID[$0.setID]?.releaseDate ?? .distantPast, $1.cardID) > (setsByID[$1.setID]?.releaseDate ?? .distantPast, $0.cardID)
        }
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: cellWidth), spacing: Constants.columnSpacing)], spacing: Constants.rowSpacing) {
                ForEach(printings) { printing in
                    let isCurrent = printing.cardID == card.cardID
                    Button {
                        onPick(printing.picked(set: setsByID[printing.setID], reprints: LegalReprints(catalog: sameName, sets: sets)))
                    } label: {
                        VStack(spacing: Constants.labelSpacing) {
                            CardThumbnailView(imageBaseURL: printing.imageBaseURL, quantity: quantities[printing.cardID, default: 0], cardName: printing.name, presentation: .search)
                                .overlay(alignment: .topLeading) {
                                    if isCurrent {
                                        Image(systemName: Constants.currentSymbol)
                                            .symbolRenderingMode(.multicolor)
                                            .font(.title3)
                                            .padding(Constants.currentPadding)
                                    }
                                }
                            Text(verbatim: "\(setsByID[printing.setID]?.ptcglCode ?? printing.setID) \(printing.localID)")
                                .font(.caption2)
                                .foregroundStyle(.themeSecondaryText)
                                .lineLimit(Constants.labelLineLimit)
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(isCurrent)
                    .accessibilityAddTraits(isCurrent ? .isSelected : [])
                }
            }
            .padding()
        }
        .task(id: candidateIDs) {
            await viewModel.loadDetails(for: candidateIDs)
        }
    }

    /// Pokémon need the candidates' details to compare attacks; Trainers and Energy do not.
    private var candidateIDs: [String] {
        guard card.category == .pokemon else { return [] }
        return sameName.filter { $0.detailsFetchedAt == nil }.map(\.cardID).sorted()
    }
}
