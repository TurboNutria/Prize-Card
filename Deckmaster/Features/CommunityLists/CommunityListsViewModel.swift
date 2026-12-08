import Foundation
import Observation

/// Community lists arrive with the weekly archetype refresh. Opening the
/// screen with none at all (right after updating the app, say) runs it now.
@Observable
final class CommunityListsViewModel {
    let format: GameFormat

    private let deckName: String?
    private let archetypeID: String?
    private let refreshArchetypes: RefreshArchetypesUseCase
    private let createDeck: CreateDeckUseCase
    private let resolveDeckList: ResolveDeckListUseCase

    /// `deckName` and `archetypeID` are the ones set in New deck; without them
    /// the deck takes the list's archetype and its name.
    init(
        format: GameFormat,
        deckName: String?,
        archetypeID: String? = nil,
        refreshArchetypes: RefreshArchetypesUseCase,
        createDeck: CreateDeckUseCase,
        resolveDeckList: ResolveDeckListUseCase
    ) {
        self.format = format
        self.deckName = deckName
        self.archetypeID = archetypeID
        self.refreshArchetypes = refreshArchetypes
        self.createDeck = createDeck
        self.resolveDeckList = resolveDeckList
    }

    var refreshState: ArchetypeCatalogUpdater.State { refreshArchetypes.state }
    var lastUpdated: Date? { refreshArchetypes.lastUpdated }

    func loadIfNeeded(hasAnyLists: Bool) async {
        guard !hasAnyLists else { return }
        await refreshArchetypes.execute()
    }

    func refresh() async {
        await refreshArchetypes.execute()
    }

    func makePreview(of list: CachedDeckList, archetypeName: String) -> CommunityListPreviewViewModel {
        CommunityListPreviewViewModel(
            listText: list.listText,
            summary: CommunityListSummary(list),
            archetypeID: archetypeID ?? list.archetypeID,
            deckName: deckName ?? archetypeName,
            format: format,
            createDeck: createDeck,
            resolveDeckList: resolveDeckList
        )
    }
}
