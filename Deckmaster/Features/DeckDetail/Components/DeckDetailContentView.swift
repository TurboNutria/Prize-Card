import SwiftData
import SwiftUI

/// The hero header, the deck rules, how much of it the collection covers, and
/// the cards by section, over a backdrop in the colours of the deck's art. With
/// room for two columns the summary moves to a rail beside the cards.
struct DeckDetailContentView: View {
    private enum Constants {
        static let sectionSpacing: CGFloat = 32
        static let horizontalPadding: CGFloat = 16
        static let compactSpacing: CGFloat = 20
        static let topPadding: CGFloat = 16
        static let bottomPadding: CGFloat = 24
        static let maxContentWidth: CGFloat = 900
        static let missingSymbol = "rectangle.stack.badge.minus"
        static let emptySymbol = "rectangle.stack"
        static let editSymbol = "pencil"
        static let settingsSymbol = "gearshape"
        static let moreSymbol = "ellipsis"
        static let versionsSymbol = "clock.arrow.circlepath"
        static let statsSymbol = "chart.xyaxis.line"
        static let logMatchSymbol = "plus.circle"
        static let archiveSymbol = "archivebox"
        static let unarchiveSymbol = "tray.and.arrow.up"
        static let deleteSymbol = "trash"
        static let sortStorageKey = "deckDetail.sortOrder"
    }

    let deck: Deck
    let cards: [DeckCard]
    let viewModel: DeckDetailViewModel

    @Query private var catalog: [CatalogCard]
    /// Other printings of the deck's Trainers and Energy, for reprints that keep them legal.
    @Query private var sameName: [CatalogCard]
    @Query private var sets: [CatalogSet]
    /// The collection's copies of these cards and their reprints, not the
    /// whole collection: the page is rebuilt from it on every change.
    @Query private var owned: [OwnedCard]
    /// The archetype's community lists in the deck's format, for staples.
    @Query private var communityLists: [CachedDeckList]
    @State private var isRecordScrolledPast = false
    @State private var sheet: DeckDetailSheet?
    @State private var isConfirmingDelete = false
    @AppStorage(Constants.sortStorageKey) private var sort = CardSortOrder.custom
    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @Environment(\.dependencies) private var dependencies

    init(deck: Deck, cards: [DeckCard], viewModel: DeckDetailViewModel) {
        self.deck = deck
        self.cards = cards
        self.viewModel = viewModel
        let cardIDs = cards.map(\.cardID) + [deck.heroCardID, deck.backdropCardID].compactMap(\.self)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
        let names = Array(Set(cards.filter { $0.section != .pokemon }.map { NameNormalizer.normalize($0.name) }))
        _sameName = Query(filter: #Predicate<CatalogCard> { names.contains($0.normalizedName) })
        _owned = Query(filter: OwnedCard.matching(cards))
        let archetypeID = deck.archetypeID ?? ""
        let formatRaw = deck.formatRaw
        _communityLists = Query(filter: #Predicate<CachedDeckList> { $0.archetypeID == archetypeID && $0.formatRaw == formatRaw })
    }

    var body: some View {
        let data = DeckDetailViewData(cards: cards, catalog: catalog, sameName: sameName, sets: sets, owned: owned, format: deck.format, now: .now, sort: sort)
        let hero = card(deck.heroCardID)
        let theme = CardTheme(hue: hero?.hue ?? .colorless)
        WideLayoutReader { isWide in
            if isWide {
                DeckDetailWideLayout {
                    VStack(spacing: Constants.sectionSpacing) {
                        header(hero: hero, data: data, theme: theme)
                        GlassEffectContainer {
                            VStack(spacing: Constants.sectionSpacing) {
                                summary(data: data, theme: theme)
                            }
                        }
                    }
                } cards: {
                    if data.sections.isEmpty {
                        emptyList(data)
                    } else {
                        cardSections(data: data, theme: theme)
                    }
                }
                .transition(.opacity)
            } else {
                CardGridScrollView {
                    VStack(spacing: Constants.compactSpacing) {
                        header(hero: hero, data: data, theme: theme, isCompact: true)
                        GlassEffectContainer {
                            VStack(spacing: Constants.compactSpacing) {
                                actionError
                                recordSection(theme: theme)
                                if data.sections.isEmpty {
                                    emptyList(data)
                                } else {
                                    compactSummary(data: data)
                                    cardSections(data: data, theme: theme)
                                    suggestions(data: data, theme: theme, showsEmptyState: false)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, Constants.horizontalPadding)
                    .padding(.top, Constants.topPadding)
                    .padding(.bottom, Constants.bottomPadding)
                    .frame(maxWidth: Constants.maxContentWidth)
                    .frame(maxWidth: .infinity)
                }
                .transition(.opacity)
            }
        }
        .artBackdrop(card(deck.backdropCardID)?.imageBaseURL.map { .cards([$0]) }, placeholder: hero.map { DominantColors(hue: $0.hue) })
        .recordCapsule(isShown: isRecordScrolledPast) {
            recordCapsule
        }
        .navigationTitle(deck.name)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(.logMatchTitle, systemImage: Constants.logMatchSymbol) { sheet = .logMatch }
            }
            ToolbarItem(placement: .primaryAction) {
                Button(.deckDetailEditButton, systemImage: Constants.editSymbol) { editList(data) }
            }
            ToolbarItem(placement: .primaryAction) {
                CardGridOptionsMenu(sort: $sort, customOrderTitle: .cardGridListOrderOption)
            }
            ToolbarItem(placement: .primaryAction) {
                moreMenu(exportText: PTCGLCodec.encode(data.exportList))
            }
        }
        .focusedSceneValue(\.deckCommands, DeckCommands(deckID: deck.uuid, isFavorite: deck.isFavorite, isArchived: deck.isArchived) { command in
            run(command, data: data, exportText: PTCGLCodec.encode(data.exportList))
        })
        // The hero card's colours theme the page on the classic base;
        // what it presents follows the chosen theme.
        .themePalette(.classic)
        .confirmationDialog(.deckDetailDeleteTitle, isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button(.deckDetailDeleteButton, role: .destructive) {
                if viewModel.delete() { navigation?.show(.section(.decks)) }
            }
        } message: {
            Text(.deckDetailDeleteMessage)
        }
        .cancelPendingReview(when: sheet != nil || isConfirmingDelete)
        .sheet(item: $sheet) { sheet in
            sheetContent(sheet, data: data)
        }
        .task(id: cards.map(\.cardID)) {
            await viewModel.loadDetails(for: cards.map(\.cardID))
        }
        .task(id: data.reprintsNeedingDetails) {
            await viewModel.loadDetails(for: data.reprintsNeedingDetails)
        }
    }

    private func header(hero: CatalogCard?, data: DeckDetailViewData, theme: CardTheme, isCompact: Bool = false) -> some View {
        DeckDetailHeaderView(deck: deck, hero: hero, cardCount: data.cardCount, theme: theme, isCompact: isCompact)
            .movesBetweenWideLayouts(Piece.header, anchor: .top)
    }

    /// The record floating at the top once its section scrolls away; it opens the stats.
    @ViewBuilder
    private var recordCapsule: some View {
        let stats = DeckStatsCalculator.stats(for: deck.matches.map(\.summary))
        if stats.record.total > .zero {
            NavigationLink(value: Route.deckStats(deckID: deck.uuid)) {
                RecordCapsuleView(recordText: stats.record.recordText, recentResults: stats.recentResults, isInteractive: true)
            }
            .buttonStyle(.plain)
        }
    }

    // Only the header travels between columns. The summary and grid
    // change shape and crossfade in place with their scroll views.
    private enum Piece {
        case header
    }

    @ViewBuilder
    private var actionError: some View {
        if let actionError = viewModel.actionError {
            Text(actionError).foregroundStyle(.red)
        }
    }

    private func recordSection(theme: CardTheme) -> some View {
        DeckRecordSection(deck: deck, titleStyle: theme.secondaryText) { sheet = .logMatch }
            .reportsScrolledPast($isRecordScrolledPast)
    }

    private func compactSummary(data: DeckDetailViewData) -> some View {
        GlassSection {
            if data.validation.issues.isEmpty && !data.validation.hasCardsWithoutDetails {
                DeckValidationRows(validation: data.validation)
            } else {
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 8) {
                        DeckValidationRows(validation: data.validation, showsSuccess: false)
                    }
                    .padding(.top, 8)
                } label: {
                    if data.validation.issues.isEmpty {
                        Label(.deckDetailRulesPendingLabel, systemImage: "icloud.and.arrow.down")
                    } else {
                        Label {
                            Text(.deckDetailReviewRulesLabel)
                        } icon: {
                            Image(systemName: "exclamationmark.triangle.fill").symbolTone(.warning)
                        }
                    }
                }
            }
            if data.missingCount > .zero {
                LabeledContent {
                    Text(data.missingCount, format: .number)
                        .monospacedDigit()
                } label: {
                    Label(.deckDetailMissingCopiesLabel, systemImage: Constants.missingSymbol)
                }
                .accessibilityElement(children: .combine)
            } else {
                DeckCollectionRow(cardCount: data.cardCount, missingCount: data.missingCount)
            }
        }
    }

    /// The wide layout keeps its full summary in the rail beside the cards.
    @ViewBuilder
    private func summary(data: DeckDetailViewData, theme: CardTheme) -> some View {
        actionError
        recordSection(theme: theme)
        if !data.sections.isEmpty {
            GlassSection(title: Text(.deckDetailRulesHeader), titleStyle: theme.secondaryText) {
                DeckValidationRows(validation: data.validation)
            }
            GlassSection(title: Text(.deckDetailCollectionHeader), titleStyle: theme.secondaryText) {
                DeckCollectionRow(cardCount: data.cardCount, missingCount: data.missingCount)
            }
            suggestions(data: data, theme: theme, showsEmptyState: true)
        }
    }

    @ViewBuilder
    private func suggestions(data: DeckDetailViewData, theme: CardTheme, showsEmptyState: Bool) -> some View {
        let suggestions = DeckSuggestionsViewData(
            entries: data.entries,
            catalog: catalog,
            communityLists: communityLists,
            hasLimitlessArchetype: deck.archetypeID.map { !$0.hasPrefix(CustomArchetype.idPrefix) } ?? false
        )
        if showsEmptyState || !suggestions.suggestions.isEmpty {
            let request = ExplainSuggestionsUseCase.Request(suggestions.suggestions, deckName: deck.name)
            DeckSuggestionsSection(
                data: suggestions,
                explanations: viewModel.explanations(for: request),
                titleStyle: theme.secondaryText,
                isApplying: viewModel.isApplyingSuggestion
            ) { suggestion in
                Task { await viewModel.apply(suggestion, to: listEntries, format: deck.format) }
            }
            .task(id: request) {
                await viewModel.explain(request)
            }
        }
    }

    private func emptyList(_ data: DeckDetailViewData) -> some View {
        ContentUnavailableView {
            EmptyStateLabel(.deckDetailEmptyLabel, symbol: Constants.emptySymbol, tone: .decks)
        } actions: {
            Button(.editDeckListAddButton) { editList(data) }
                .themedProminentButtonStyle()
        }
    }

    private func cardSections(data: DeckDetailViewData, theme: CardTheme) -> some View {
        let cardIDs = data.sections.flatMap { $0.cells.map(\.id) }
        return VStack(spacing: Constants.sectionSpacing) {
            ForEach(data.sections) { section in
                DeckCardGridSection(section: section, siblings: cardIDs, titleStyle: theme.secondaryText) { action, cell in
                    perform(action, on: cell)
                }
            }
        }
        .id(deck.currentVersion?.number)
    }

    private func moreMenu(exportText: String) -> some View {
        Menu(.deckDetailMoreButton, systemImage: Constants.moreSymbol) {
            DeckShareMenuSection(deckName: deck.name, exportText: exportText) { sheet = .share($0) }
            Section {
                NavigationLink(value: Route.deckStats(deckID: deck.uuid)) {
                    Label(.deckStatsTitle, systemImage: Constants.statsSymbol)
                }
                NavigationLink(value: Route.deckVersions(deckID: deck.uuid)) {
                    Label(.deckVersionsTitle, systemImage: Constants.versionsSymbol)
                }
                Button(.deckSettingsTitle, systemImage: Constants.settingsSymbol) { sheet = .settings }
            }
            Section {
                DeckFavoriteButton(isFavorite: deck.isFavorite) { viewModel.setFavorite($0) }
                if deck.isArchived {
                    Button(.deckDetailUnarchiveButton, systemImage: Constants.unarchiveSymbol) { viewModel.setArchived(false) }
                } else {
                    Button(.deckDetailArchiveButton, systemImage: Constants.archiveSymbol) { viewModel.setArchived(true) }
                }
                Button(.deckDetailDeleteButton, systemImage: Constants.deleteSymbol, role: .destructive) { isConfirmingDelete = true }
            }
        }
    }

    private func editList(_ data: DeckDetailViewData) {
        guard let navigation, navigation.sheet == nil else {
            sheet = .editList
            return
        }
        navigation.deckEditor = makeEditor(data)
    }

    private func makeEditor(_ data: DeckDetailViewData) -> EditDeckListViewModel {
        viewModel.makeEditList(
            entries: data.entries,
            storedSections: data.storedSections,
            format: deck.format,
            hasMatches: (deck.currentVersion?.matchCount ?? .zero) > .zero
        )
    }

    private func run(_ command: DeckCommand, data: DeckDetailViewData, exportText: String) {
        switch command {
        case .logMatch: sheet = .logMatch
        case .editList: editList(data)
        case .settings: sheet = .settings
        case .copyList: Pasteboard.copy(exportText)
        case .exportPDF: sheet = .share(.pdf)
        case .shareImage: sheet = .share(.image)
        case .printProxies: sheet = .share(.proxies)
        case .stats: navigation?.path.append(.deckStats(deckID: deck.uuid))
        case .versions: navigation?.path.append(.deckVersions(deckID: deck.uuid))
        case .toggleFavorite: viewModel.setFavorite(!deck.isFavorite)
        case .toggleArchived: viewModel.setArchived(!deck.isArchived)
        case .delete: isConfirmingDelete = true
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: DeckDetailSheet, data: DeckDetailViewData) -> some View {
        switch sheet {
        case .changePrinting(let cardID):
            PrintingPickerView(cardID: cardID, viewModel: PrintingPickerViewModel(dependencies: dependencies)) { picked in
                viewModel.replace(cardID, with: picked, in: listEntries)
            }
        case .replace(let cardID, let name):
            CardPickerView(title: .deckDetailReplaceButton, initialQuery: name) { picked in
                viewModel.replace(cardID, with: picked, in: listEntries)
            }
        case .editList:
            EditDeckListView(viewModel: makeEditor(data))
        case .logMatch:
            LogMatchView(viewModel: .new(dependencies: dependencies, deckID: deck.uuid))
        case .share(let kind):
            DeckShareView(deck: deck, kind: kind)
        case .settings:
            DeckSettingsView(viewModel: viewModel.makeSettings(
                DeckSettings(
                    name: deck.name,
                    format: deck.format,
                    archetypeID: deck.archetypeID,
                    heroCardID: deck.heroCardID,
                    backgroundCardID: deck.backgroundCardID
                ),
                cardIDs: cards.map(\.cardID)
            ))
        }
    }

    /// As stored, for changes made straight from the page.
    private var listEntries: [DeckEntry] {
        cards.map(\.listEntry)
    }

    private func perform(_ action: DeckCardAction, on cell: DeckDetailViewData.Cell) {
        switch action {
        case .changePrinting: sheet = .changePrinting(cardID: cell.id)
        case .replace: sheet = .replace(cardID: cell.id, name: cell.name)
        case .remove: viewModel.remove(cell.id, from: listEntries)
        }
    }

    private func card(_ cardID: String?) -> CatalogCard? {
        catalog.first { $0.cardID == cardID }
    }
}
