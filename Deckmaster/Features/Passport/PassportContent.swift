import Foundation

/// What the passport shows, taken from the trainer page so both agree.
struct PassportContent: Equatable {
    enum Constants {
        /// Two rows of four: more would crowd a phone-sized image.
        static let maximumStamps = 8
    }

    enum Photo: Equatable {
        case none
        case photo(Data)
        /// A card's art; nil while the card isn't in the catalog.
        case card(imageBaseURL: URL?)
    }

    let name: String
    let playerID: String?
    let since: Date?
    let photo: Photo
    let signatureDeckName: String?
    let signatureHeroImageBaseURL: URL?
    let record: WinLossRecord
    let tournamentCount: Int
    /// The latest few, newest first.
    let stamps: [TournamentStamp]
    let collection: TrainerStats.Collection
    let deckCount: Int

    init(
        name: String,
        playerID: String?,
        since: Date?,
        photo: Photo,
        signatureDeckName: String?,
        signatureHeroImageBaseURL: URL?,
        stats: TrainerStats
    ) {
        self.name = name
        self.playerID = playerID
        self.since = since
        self.photo = photo
        self.signatureDeckName = signatureDeckName
        self.signatureHeroImageBaseURL = signatureHeroImageBaseURL
        record = stats.record
        tournamentCount = stats.stamps.count
        stamps = Array(stats.stamps.prefix(Constants.maximumStamps))
        collection = stats.collection
        deckCount = stats.decks.active
    }

    /// Stamps that didn't fit.
    var moreStampCount: Int {
        tournamentCount - stamps.count
    }

    /// The card art to load before rendering, the avatar's first.
    var imageBaseURLs: [URL] {
        var urls: [URL] = []
        if case .card(let url?) = photo { urls.append(url) }
        if let signatureHeroImageBaseURL, !urls.contains(signatureHeroImageBaseURL) { urls.append(signatureHeroImageBaseURL) }
        return urls
    }

    /// What the shared file is called.
    var title: String {
        String(localized: .passportFileName(name))
    }
}
