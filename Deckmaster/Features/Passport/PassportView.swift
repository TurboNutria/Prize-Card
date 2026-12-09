import SwiftData
import SwiftUI

/// The passport sheet for the trainer page. Looks up the avatar's and the
/// signature deck's cards in the catalog, as `PlayShareView` does for a deck.
struct PassportView: View {
    let profile: TrainerProfile?
    let stats: TrainerStats
    let signatureDeck: Deck?

    @Query private var catalog: [CatalogCard]
    @Environment(\.dependencies) private var dependencies

    init(profile: TrainerProfile?, stats: TrainerStats, signatureDeck: Deck?) {
        self.profile = profile
        self.stats = stats
        self.signatureDeck = signatureDeck
        let cardIDs = [profile?.avatar.cardID, signatureDeck?.heroCardID].compactMap(\.self)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        PassportImageView(viewModel: PassportViewModel(content: content, dependencies: dependencies))
    }

    private var content: PassportContent {
        let name = profile?.name ?? ""
        return PassportContent(
            name: name.isEmpty ? String(localized: .commonDefaultTrainerNameLabel) : name,
            playerID: profile?.playerID,
            since: profile?.createdAt,
            photo: photo,
            signatureDeckName: signatureDeck?.name,
            signatureHeroImageBaseURL: imageBaseURL(of: signatureDeck?.heroCardID),
            stats: stats
        )
    }

    private var photo: PassportContent.Photo {
        switch profile?.avatar ?? .none {
        case .none: .none
        case .photo(let data): .photo(data)
        case .card(let id): .card(imageBaseURL: imageBaseURL(of: id))
        }
    }

    private func imageBaseURL(of cardID: String?) -> URL? {
        guard let cardID else { return nil }
        return catalog.first { $0.cardID == cardID }?.imageBaseURL
    }
}
