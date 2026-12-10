import SwiftData
import SwiftUI

struct CardDetailContentView: View {
    private enum Constants {
        static let sectionSpacing: CGFloat = 32
        static let horizontalPadding: CGFloat = 16
        static let topPadding: CGFloat = 32
        static let bottomPadding: CGFloat = 24
        /// Keeps rows readable on an iPad or Mac too narrow for the wide layout.
        static let maxContentWidth: CGFloat = 700
    }

    let card: CatalogCard
    let viewModel: CardDetailViewModel

    @Query private var owned: [OwnedCard]
    @Query private var sets: [CatalogSet]
    @Query private var sameName: [CatalogCard]
    @State private var headerGeometry = HeaderGeometry()
    @State private var selectedVariant: CardVariant?

    init(card: CatalogCard, viewModel: CardDetailViewModel) {
        self.card = card
        self.viewModel = viewModel
        let cardID = card.cardID
        let name = card.normalizedName
        _owned = Query(filter: #Predicate<OwnedCard> { $0.cardID == cardID })
        _sameName = Query(filter: #Predicate<CatalogCard> { $0.normalizedName == name && $0.cardID != cardID })
    }

    var body: some View {
        let set = setsByID[card.setID]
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
                            playabilitySection(set: set, theme: theme)
                            SideBySideSections {
                                CardDecksSection(card: card, theme: theme)
                            } second: {
                                CardBindersSection(card: card, theme: theme, viewModel: viewModel)
                            }
                            printingsSection(theme: theme, wraps: true)
                        }
                        .labeledContentStyle(RowLabeledContentStyle(valueStyle: theme.secondaryText))
                    }
                }
            } else {
                ScrollView {
                    GlassEffectContainer {
                        VStack(spacing: Constants.sectionSpacing) {
                            CardDetailHeaderView(card: card, set: set, theme: theme, variants: variants, selectedVariant: $selectedVariant)
                                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { [headerGeometry] in
                                    headerGeometry.bottom = $0
                                }
                            ownedSection(quantities: quantities, total: total, theme: theme)
                            playabilitySection(set: set, theme: theme)
                            CardDecksSection(card: card, theme: theme)
                            CardBindersSection(card: card, theme: theme, viewModel: viewModel)
                            printingsSection(theme: theme, wraps: false)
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
            }
        }
        .borderTint(theme.accent)
        .background {
            CardArtBackdropView(imageBaseURL: card.imageBaseURL, theme: theme, headerGeometry: headerGeometry)
        }
        .navigationTitle(card.name)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                FeatureButton(isFeatured: owned.contains { $0.isFeatured }, isEnabled: total > 0) {
                    viewModel.setFeatured($0)
                }
            }
        }
        .task(id: printingCandidateIDs) {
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

    private func playabilitySection(set: CatalogSet?, theme: CardTheme) -> some View {
        GlassSection(title: Text(.cardDetailPlayabilityHeader), titleStyle: theme.secondaryText) {
            CardPlayabilityRows(card: card, set: set, reprints: reprints, state: viewModel.detailsState, theme: theme) {
                Task { await viewModel.loadDetails() }
            }
        }
    }

    @ViewBuilder
    private func printingsSection(theme: CardTheme, wraps: Bool) -> some View {
        if !printings.isEmpty {
            GlassSection(title: Text(.cardDetailOtherPrintingsHeader), titleStyle: theme.secondaryText) {
                OtherPrintingsRow(cards: printings, setsByID: setsByID, labelStyle: theme.secondaryText, wraps: wraps)
            }
        }
    }

    private var setsByID: [String: CatalogSet] {
        Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
    }

    /// Pokémon need the candidates' details to compare attacks. Trainers and
    /// Energy only need a legal reprint's, to compare its text when this
    /// printing rotated out.
    private var printingCandidateIDs: [String] {
        guard card.category == .pokemon else {
            let releaseDate = setsByID[card.setID]?.releaseDate
            let ids = GameFormat.allCases.flatMap {
                card.reprintsNeedingDetails(in: $0, setReleaseDate: releaseDate, now: .now, reprints: reprints)
            }
            return Array(Set(ids)).sorted()
        }
        return sameName.filter { $0.detailsFetchedAt == nil }.map(\.cardID).sorted()
    }

    private var reprints: LegalReprints {
        LegalReprints(catalog: sameName, sets: sets)
    }

    private var printings: [CatalogCard] {
        sameName.filter(card.isPrinting(of:)).sorted {
            (setsByID[$0.setID]?.releaseDate ?? .distantPast, $1.cardID) > (setsByID[$1.setID]?.releaseDate ?? .distantPast, $0.cardID)
        }
    }
}
