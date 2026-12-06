import Foundation
import Observation

/// The page reads the collection with `@Query`; this downloads what sorting by name needs.
@Observable
final class AllCardsViewModel {
    private let loadCardDetails: LoadCardDetailsUseCase

    init(loadCardDetails: LoadCardDetailsUseCase) {
        self.loadCardDetails = loadCardDetails
    }

    convenience init(dependencies: AppDependencies) {
        self.init(loadCardDetails: LoadCardDetailsUseCase(cardDetails: dependencies.cardDetails))
    }

    /// Sorting by name groups the cards by category, which only their details know.
    /// Best effort: offline, those cards wait in their own section at the end.
    func loadDetails(for cardIDs: [String]) async {
        guard !cardIDs.isEmpty else { return }
        try? await loadCardDetails.execute(cardIDs: cardIDs)
    }
}
