import Foundation
import Observation

/// The New deck sheet: a name, format and archetype, then an empty deck, a
/// pasted list or a community one.
@Observable
final class NewDeckViewModel {
    var name = ""
    var format: GameFormat = .standard
    /// Picked or created in the sheet; a community list's own one stands in when nil.
    var archetypeID: String?
    var pastedText = ""
    private(set) var createError: LocalizedStringResource?

    private let createDeck: CreateDeckUseCase
    private let resolveDeckList: ResolveDeckListUseCase
    private let refreshArchetypes: RefreshArchetypesUseCase

    init(createDeck: CreateDeckUseCase, resolveDeckList: ResolveDeckListUseCase, refreshArchetypes: RefreshArchetypesUseCase) {
        self.createDeck = createDeck
        self.resolveDeckList = resolveDeckList
        self.refreshArchetypes = refreshArchetypes
    }

    convenience init(dependencies: AppDependencies) {
        self.init(
            createDeck: CreateDeckUseCase(decks: dependencies.decks),
            resolveDeckList: ResolveDeckListUseCase(resolver: dependencies.resolver, cardDetails: dependencies.cardDetails),
            refreshArchetypes: RefreshArchetypesUseCase(updater: dependencies.archetypeUpdater)
        )
    }

    var decodedList: DecodedDeckList {
        PTCGLCodec.decode(pastedText)
    }

    var canReview: Bool {
        !decodedList.list.entries.isEmpty
    }

    func createEmptyDeck() -> UUID? {
        do {
            let name = trimmedName ?? String(localized: .newDeckDefaultNameLabel)
            createError = nil
            return try createDeck.execute(name: name, format: format, archetypeID: archetypeID)
        } catch {
            createError = userMessage(for: error)
            return nil
        }
    }

    func makeReview() -> ImportReviewViewModel {
        ImportReviewViewModel(
            decoded: decodedList,
            name: trimmedName,
            format: format,
            archetypeID: archetypeID,
            createDeck: createDeck,
            resolveDeckList: resolveDeckList
        )
    }

    func makeCommunityLists() -> CommunityListsViewModel {
        CommunityListsViewModel(
            format: format,
            deckName: trimmedName,
            archetypeID: archetypeID,
            refreshArchetypes: refreshArchetypes,
            createDeck: createDeck,
            resolveDeckList: resolveDeckList
        )
    }

    private var trimmedName: String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
