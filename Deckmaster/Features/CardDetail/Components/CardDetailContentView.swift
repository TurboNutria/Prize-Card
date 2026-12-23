import SwiftData
import SwiftUI

struct CardDetailContentView: View {
    private enum Constants {
        static let sectionSpacing: CGFloat = 32
        static let horizontalPadding: CGFloat = 16
        static let topPadding: CGFloat = 32
        static let bottomPadding: CGFloat = 24
        static let scrolledThreshold: CGFloat = 1
        /// Keeps rows readable on an iPad or Mac too narrow for the wide layout.
        static let maxContentWidth: CGFloat = 700
    }

    let card: CatalogCard
    let sets: [CatalogSet]
    /// Other printings are only downloaded for the card swiping stops on.
    let isSettled: Bool
    let viewModel: CardDetailViewModel

    @Query private var owned: [OwnedCard]
    @Query private var sameName: [CatalogCard]
    @State private var headerGeometry = HeaderGeometry()
    @State private var selectedVariant: CardVariant?

    init(card: CatalogCard, sets: [CatalogSet], isSettled: Bool, viewModel: CardDetailViewModel) {
        self.card = card
        self.sets = sets
        self.isSettled = isSettled
        self.viewModel = viewModel
        let cardID = card.cardID
        let name = card.normalizedName
        _owned = Query(filter: #Predicate<OwnedCard> { $0.cardID == cardID })
        _sameName = Query(filter: #Predicate<CatalogCard> { $0.normalizedName == name && $0.cardID != cardID })
    }

    var body: some View {
        // Built once per update: hundreds of sets and, for basic Energy, dozens
        // of printings make rebuilding these per lookup hang the page.
        let setsByID = Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
        let set = setsByID[card.setID]
        let reprints = LegalReprints(catalog: sameName, sets: sets)
        let printings = sortedPrintings(setsByID: setsByID)
        let printingCandidateIDs = candidatesNeedingDetails(setReleaseDate: set?.releaseDate, reprints: reprints)
        let quantities = owned.reduce(into: [CardVariant: Int]()) { $0[$1.variant, default: 0] += $1.quantity }
        let total = quantities.values.reduce(0, +)
        let theme = CardTheme(hue: card.hue)
        let variants = CardVariant.displayed(available: card.variants, owned: Array(quantities.keys))
        WideLayoutReader { isWide in
            if isWide {
                CardDetailWideLayout {
                    CardDetailArtView(card: card, variants: variants, selectedVariant: $selectedVariant)
                        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { [headerGeometry] in
                            headerGeometry.bottom = $0
                        }
                } details: {
                    GlassEffectContainer {
                        VStack(spacing: Constants.sectionSpacing) {
                            CardDetailTitleView(card: card, set: set, theme: theme, alignment: .leading, font: .largeTitle.bold())
                            ownedSection(quantities: quantities, total: total, theme: theme)
                            playabilitySection(set: set, reprints: reprints, theme: theme)
                            SideBySideSections {
                                CardDecksSection(card: card, theme: theme)
                            } second: {
                                CardBindersSection(card: card, theme: theme, viewModel: viewModel)
                            }
                            printingsSection(printings, setsByID: setsByID, theme: theme, wraps: true)
                        }
                        .labeledContentStyle(RowLabeledContentStyle(valueStyle: theme.secondaryText))
                    }
                }
                // This layout fades its details out below the title bar instead.
                .onAppear { viewModel.isScrolled = false }
            } else {
                ScrollView {
                    GlassEffectContainer {
                        VStack(spacing: Constants.sectionSpacing) {
                            CardDetailHeaderView(card: card, set: set, theme: theme, variants: variants, selectedVariant: $selectedVariant)
                                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { [headerGeometry] in
                                    headerGeometry.bottom = $0
                                }
                            ownedSection(quantities: quantities, total: total, theme: theme)
                            playabilitySection(set: set, reprints: reprints, theme: theme)
                            CardDecksSection(card: card, theme: theme)
                            CardBindersSection(card: card, theme: theme, viewModel: viewModel)
                            printingsSection(printings, setsByID: setsByID, theme: theme, wraps: false)
                        }
                        .labeledContentStyle(RowLabeledContentStyle(valueStyle: theme.secondaryText))
                        .padding(.horizontal, Constants.horizontalPadding)
                        .padding(.top, Constants.topPadding)
                        .padding(.bottom, Constants.bottomPadding)
                        .frame(maxWidth: Constants.maxContentWidth)
                        .frame(maxWidth: .infinity)
                    }
                }
                .keepsScrollPositionInBackground()
                .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y + $0.contentInsets.top > Constants.scrolledThreshold } action: {
                    viewModel.isScrolled = $1
                }
            }
        }
        .borderTint(theme.accent)
        .background {
            CardArtBackdropView(imageBaseURL: card.imageBaseURL, theme: theme, headerGeometry: headerGeometry)
        }
        .task(id: isSettled ? printingCandidateIDs : []) {
            guard isSettled, !printingCandidateIDs.isEmpty else { return }
            await viewModel.loadPrintings(printingCandidateIDs)
        }
    }

    private func ownedSection(quantities: [CardVariant: Int], total: Int, theme: CardTheme) -> some View {
        GlassSection(title: Text(.cardDetailOwnedCopiesHeader(total)), titleStyle: theme.secondaryText) {
            ForEach(CardVariant.displayed(available: card.variants, owned: Array(quantities.keys)), id: \.self) { variant in
                VariantStepperRow(variant: variant, quantity: quantities[variant, default: 0]) { quantity in
                    viewModel.setQuantity(quantity, variant: variant, of: card.collectible)
                }
            }
        } footer: {
            if let error = viewModel.actionError {
                Text(error).foregroundStyle(.red)
            }
        }
    }

    private func playabilitySection(set: CatalogSet?, reprints: LegalReprints, theme: CardTheme) -> some View {
        GlassSection(title: Text(.cardDetailPlayabilityHeader), titleStyle: theme.secondaryText) {
            CardPlayabilityRows(card: card, set: set, reprints: reprints, state: viewModel.detailsState, theme: theme) {
                Task { await viewModel.loadDetails() }
            }
        }
    }

    @ViewBuilder
    private func printingsSection(_ printings: [CatalogCard], setsByID: [String: CatalogSet], theme: CardTheme, wraps: Bool) -> some View {
        if !printings.isEmpty {
            GlassSection(title: Text(.cardDetailOtherPrintingsHeader), titleStyle: theme.secondaryText) {
                OtherPrintingsRow(cards: printings, setsByID: setsByID, labelStyle: theme.secondaryText, wraps: wraps)
            }
        }
    }

    /// Pokémon need the candidates' details to compare attacks. Trainers and
    /// Energy only need a legal reprint's, to compare its text when this
    /// printing rotated out.
    private func candidatesNeedingDetails(setReleaseDate: Date?, reprints: LegalReprints) -> [String] {
        guard card.category == .pokemon else {
            let ids = GameFormat.allCases.flatMap {
                card.reprintsNeedingDetails(in: $0, setReleaseDate: setReleaseDate, now: .now, reprints: reprints)
            }
            return Array(Set(ids)).sorted()
        }
        return sameName.filter { $0.detailsFetchedAt == nil }.map(\.cardID).sorted()
    }

    /// Newest first, reading each printing's release date once rather than per comparison.
    private func sortedPrintings(setsByID: [String: CatalogSet]) -> [CatalogCard] {
        sameName.filter(card.isPrinting(of:))
            .map { (card: $0, releaseDate: setsByID[$0.setID]?.releaseDate ?? .distantPast, cardID: $0.cardID) }
            .sorted { ($0.releaseDate, $1.cardID) > ($1.releaseDate, $0.cardID) }
            .map(\.card)
    }
}
