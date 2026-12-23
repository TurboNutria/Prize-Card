import Foundation
import Observation

@Observable
final class CardDetailViewModel {
    enum Constants {
        /// Pokémon need details to compare attacks; this caps how many printings are fetched.
        static let maxPrintingsToLoad = 40
    }

    let cardID: String
    /// Whether the page's content has gone under the title bar.
    var isScrolled = false
    private(set) var detailsState: LoadState = .idle
    private(set) var actionError: LocalizedStringResource?

    private let loadCardDetails: LoadCardDetailsUseCase
    private let setCardQuantity: SetCardQuantityUseCase
    private let setCardFeatured: SetCardFeaturedUseCase
    private let createBinder: CreateBinderUseCase
    private let addCardsToBinder: AddCardsToBinderUseCase

    init(
        cardID: String,
        loadCardDetails: LoadCardDetailsUseCase,
        setCardQuantity: SetCardQuantityUseCase,
        setCardFeatured: SetCardFeaturedUseCase,
        createBinder: CreateBinderUseCase,
        addCardsToBinder: AddCardsToBinderUseCase
    ) {
        self.cardID = cardID
        self.loadCardDetails = loadCardDetails
        self.setCardQuantity = setCardQuantity
        self.setCardFeatured = setCardFeatured
        self.createBinder = createBinder
        self.addCardsToBinder = addCardsToBinder
    }

    convenience init(cardID: String, dependencies: AppDependencies) {
        self.init(
            cardID: cardID,
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: dependencies.cardDetails),
            setCardQuantity: SetCardQuantityUseCase(collection: dependencies.collection),
            setCardFeatured: SetCardFeaturedUseCase(collection: dependencies.collection),
            createBinder: CreateBinderUseCase(binders: dependencies.binders),
            addCardsToBinder: AddCardsToBinderUseCase(binders: dependencies.binders)
        )
    }

    func loadDetails() async {
        detailsState = .loading
        do {
            try await loadCardDetails.execute(cardIDs: [cardID])
            detailsState = .loaded
        } catch {
            detailsState = Task.isCancelled ? .idle : .failed(userMessage(for: error))
        }
    }

    /// Best effort: other printings are secondary, so failures are not shown.
    func loadPrintings(_ cardIDs: [String]) async {
        try? await loadCardDetails.execute(cardIDs: Array(cardIDs.prefix(Constants.maxPrintingsToLoad)))
    }

    func setQuantity(_ quantity: Int, variant: CardVariant, of card: CollectibleCard) {
        perform { try setCardQuantity.execute(quantity, of: card, variant: variant) }
    }

    func setFeatured(_ isFeatured: Bool) {
        perform { try setCardFeatured.execute(isFeatured, cardID: cardID) }
    }

    func addToBinder(_ binderID: UUID, card: CollectibleCard) {
        perform { try addCardsToBinder.execute([card], binderID: binderID) }
    }

    func addToNewBinder(named name: String, card: CollectibleCard) {
        perform {
            let binderID = try createBinder.execute(name: name)
            try addCardsToBinder.execute([card], binderID: binderID)
        }
    }

    private func perform(_ write: () throws -> Void) {
        do {
            try write()
            actionError = nil
        } catch {
            actionError = userMessage(for: error)
        }
    }
}
