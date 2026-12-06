import Foundation
import Observation

/// The binder page reads the binder with `@Query`; this saves the changes made from it.
@Observable
final class BinderDetailViewModel {
    private enum Constants {
        static let coverLimit = 4
    }

    let binderID: UUID
    private(set) var actionError: LocalizedStringResource?

    private let renameBinder: RenameBinderUseCase
    private let setBinderCover: SetBinderCoverUseCase
    private let deleteBinder: DeleteBinderUseCase
    private let addCardsToBinder: AddCardsToBinderUseCase
    private let removeCardFromBinder: RemoveCardFromBinderUseCase
    private let reorderBinderCards: ReorderBinderCardsUseCase
    private let loadCardDetails: LoadCardDetailsUseCase

    init(
        binderID: UUID,
        renameBinder: RenameBinderUseCase,
        setBinderCover: SetBinderCoverUseCase,
        deleteBinder: DeleteBinderUseCase,
        addCardsToBinder: AddCardsToBinderUseCase,
        removeCardFromBinder: RemoveCardFromBinderUseCase,
        reorderBinderCards: ReorderBinderCardsUseCase,
        loadCardDetails: LoadCardDetailsUseCase
    ) {
        self.binderID = binderID
        self.renameBinder = renameBinder
        self.setBinderCover = setBinderCover
        self.deleteBinder = deleteBinder
        self.addCardsToBinder = addCardsToBinder
        self.removeCardFromBinder = removeCardFromBinder
        self.reorderBinderCards = reorderBinderCards
        self.loadCardDetails = loadCardDetails
    }

    convenience init(binderID: UUID, dependencies: AppDependencies) {
        let binders = dependencies.binders
        self.init(
            binderID: binderID,
            renameBinder: RenameBinderUseCase(binders: binders),
            setBinderCover: SetBinderCoverUseCase(binders: binders),
            deleteBinder: DeleteBinderUseCase(binders: binders),
            addCardsToBinder: AddCardsToBinderUseCase(binders: binders),
            removeCardFromBinder: RemoveCardFromBinderUseCase(binders: binders),
            reorderBinderCards: ReorderBinderCardsUseCase(binders: binders),
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: dependencies.cardDetails)
        )
    }

    func rename(_ name: String) {
        perform { try renameBinder.execute(name, binderID: binderID) }
    }

    func add(_ cards: [CollectibleCard]) {
        perform { try addCardsToBinder.execute(cards, binderID: binderID) }
    }

    func remove(_ cardID: String) {
        perform { try removeCardFromBinder.execute(cardID: cardID, binderID: binderID) }
    }

    func setCover(_ cardIDs: [String]) {
        perform { try setBinderCover.execute(cardIDs, binderID: binderID) }
    }

    /// Adds the card to the chosen cover, or takes it off. A full cover keeps its four.
    func toggleCover(_ cardID: String, chosen: [String]) {
        if chosen.contains(cardID) {
            setCover(chosen.filter { $0 != cardID })
        } else if chosen.count < Constants.coverLimit {
            setCover(chosen + [cardID])
        }
    }

    /// Moves the dragged cards before `targetID`, or to the end when it's nil.
    func move(_ movedIDs: [String], before targetID: String?, in cardIDs: [String]) {
        let moving = Set(movedIDs)
        var order = cardIDs.filter { !moving.contains($0) }
        let index = targetID.flatMap { order.firstIndex(of: $0) } ?? order.endIndex
        order.insert(contentsOf: cardIDs.filter(moving.contains), at: index)
        perform { try reorderBinderCards.execute(order, binderID: binderID) }
    }

    /// Sorting groups the cards by category, which only their details know.
    /// Best effort: offline, those cards wait at the end.
    func loadDetails(for cardIDs: [String]) async {
        guard !cardIDs.isEmpty else { return }
        try? await loadCardDetails.execute(cardIDs: cardIDs)
    }

    /// False when deleting failed; the error is shown on the page.
    func delete() -> Bool {
        perform { try deleteBinder.execute(binderID: binderID) }
    }

    @discardableResult
    private func perform(_ action: () throws -> Void) -> Bool {
        do {
            try action()
            actionError = nil
            return true
        } catch {
            actionError = userMessage(for: error)
            return false
        }
    }
}
