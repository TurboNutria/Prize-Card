// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import Foundation
import Observation
import OSLog

/// Turns what the camera reads into a recognised card, and keeps track of
/// what was added in this session so it can be reviewed and adjusted.
/// Cards go into the collection, or into a binder, which holds each card once.
@Observable
final class ScannerViewModel {
    enum Destination {
        case collection(AddCardCopiesUseCase)
        /// `containing`: the cards already in it, which can't be added again.
        case binder(UUID, containing: Set<String>, add: AddCardsToBinderUseCase, remove: RemoveCardFromBinderUseCase)
    }

    enum Status: Equatable {
        case lookingForCard
        /// A number was read but no card in the index matches it yet.
        case readingCard
        case matched(ScanMatch)
    }

    struct SessionEntry: Identifiable, Equatable {
        let id = UUID()
        let card: CollectibleCard
        let variant: CardVariant
        var count: Int
    }

    enum Constants {
        /// Readings without a card before it counts as gone, so continuous mode can add it again.
        /// The card stays in the tray until a different one is read.
        static let readingsUntilCardLeft = 3
        /// Copies added per tap, or per card in continuous mode.
        static let copiesPerAdd = 1
        /// Shown in the log for a clue that was not read.
        static let missingClue = "-"
        static let noMatch = "no match"
    }

    var isContinuous = false
    var selectedVariant = CardVariant.normal
    private(set) var status = Status.lookingForCard
    /// The last match remains available for adding even after it leaves the guide.
    private(set) var isCardInView = false
    private(set) var session: [SessionEntry] = []
    private(set) var actionError: LocalizedStringResource?
    /// Nil until the person has answered, or the system has.
    private(set) var isCameraAllowed: Bool?

    private let destination: Destination
    private let matchScannedCard: MatchScannedCardUseCase
    private let loadCardDetails: LoadCardDetailsUseCase
    private let requestCameraAccess: RequestCameraAccessUseCase
    private var pendingLines: [String]?
    private var lastMatch: (lines: [String], match: ScanMatch)?
    private var processing: Task<Void, Never>?
    private var candidate: ScanMatch?
    private var readingsWithoutCard = 0
    private var lastAddedCardID: String?
    private var binderCardIDs: Set<String>

    init(
        destination: Destination,
        matchScannedCard: MatchScannedCardUseCase,
        loadCardDetails: LoadCardDetailsUseCase,
        requestCameraAccess: RequestCameraAccessUseCase
    ) {
        self.destination = destination
        self.matchScannedCard = matchScannedCard
        self.loadCardDetails = loadCardDetails
        self.requestCameraAccess = requestCameraAccess
        if case .binder(_, let cardIDs, _, _) = destination {
            binderCardIDs = cardIDs
        } else {
            binderCardIDs = []
        }
    }

    convenience init(dependencies: AppDependencies) {
        self.init(destination: .collection(AddCardCopiesUseCase(collection: dependencies.collection)), dependencies: dependencies)
    }

    convenience init(binderID: UUID, containing cardIDs: Set<String>, dependencies: AppDependencies) {
        let binders = dependencies.binders
        let destination = Destination.binder(
            binderID,
            containing: cardIDs,
            add: AddCardsToBinderUseCase(binders: binders),
            remove: RemoveCardFromBinderUseCase(binders: binders)
        )
        self.init(destination: destination, dependencies: dependencies)
    }

    private convenience init(destination: Destination, dependencies: AppDependencies) {
        self.init(
            destination: destination,
            matchScannedCard: MatchScannedCardUseCase(matcher: dependencies.matcher),
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: dependencies.cardDetails),
            requestCameraAccess: RequestCameraAccessUseCase(camera: dependencies.camera)
        )
    }

    /// A binder holds one of each card, in no particular variant.
    var addsCopies: Bool {
        if case .collection = destination { true } else { false }
    }

    /// Only a binder turns a card away: it's already there.
    func canAdd(_ cardID: String) -> Bool {
        !binderCardIDs.contains(cardID)
    }

    func checkCameraAccess() async {
        isCameraAllowed = await requestCameraAccess.execute()
    }

    var addedCount: Int {
        session.reduce(0) { $0 + $1.count }
    }

    /// Called on every camera update. Bursts are coalesced: only the latest text is matched.
    func recognized(_ lines: [String]) {
        pendingLines = lines
        guard processing == nil else { return }
        processing = Task {
            while !Task.isCancelled, let lines = pendingLines {
                pendingLines = nil
                await process(lines)
            }
            if !Task.isCancelled { processing = nil }
        }
    }

    func stop() {
        processing?.cancel()
        processing = nil
        pendingLines = nil
        lastMatch = nil
        candidate = nil
    }

    func process(_ lines: [String]) async {
        // Tracking updates can move the text without changing it. Each update
        // still counts for confirmation, but needs no parsing or catalog fetch.
        if let lastMatch, lastMatch.lines == lines {
            apply(lastMatch.match, readNumber: true)
            return
        }
        lastMatch = nil
        let reading: MatchScannedCardUseCase.Reading
        do {
            reading = try await matchScannedCard.execute(lines: lines)
        } catch {
            guard !Task.isCancelled else { return }
            Logger.scanner.error("Matching failed: \(String(describing: error), privacy: .public)")
            apply(nil, readNumber: false)
            return
        }
        guard !Task.isCancelled else { return }
        let clues = reading.clues
        let found = reading.match
        if let found { lastMatch = (lines, found) }
        let code = clues.setCode ?? Constants.missingClue
        let number = clues.number?.key ?? Constants.missingClue
        let official = clues.officialCount.map(String.init) ?? Constants.missingClue
        let result = found?.card.cardID ?? Constants.noMatch
        Logger.scanner.debug("Read \(lines, privacy: .public) → \(code, privacy: .public) \(number, privacy: .public)/\(official, privacy: .public) → \(result, privacy: .public)")
        apply(found, readNumber: clues.number != nil)
    }

    func addCurrentCard() {
        guard case .matched(let match) = status, canAdd(match.card.cardID) else { return }
        do {
            switch destination {
            case .collection(let addCardCopies):
                try addCardCopies.execute(Constants.copiesPerAdd, of: match.card, variant: selectedVariant)
                record(match.card, variant: selectedVariant)
            case .binder(let binderID, _, let add, _):
                try add.execute([match.card], binderID: binderID)
                binderCardIDs.insert(match.card.cardID)
                record(match.card, variant: .normal)
            }
            actionError = nil
            // Turning on auto-add while this card is still in view shouldn't
            // duplicate a copy the user just added manually.
            if isCardInView { lastAddedCardID = match.card.cardID }
            completeDetails(of: match.card)
        } catch {
            actionError = userMessage(for: error)
        }
    }

    /// One more copy of a card already added this session.
    func addCopy(of entry: SessionEntry) {
        guard addsCopies else { return }
        change(entry, by: Constants.copiesPerAdd)
    }

    /// One copy fewer; the line goes once none are left.
    func removeCopy(of entry: SessionEntry) {
        change(entry, by: -Constants.copiesPerAdd)
    }

    /// Takes back every copy the line added.
    func undo(_ entry: SessionEntry) {
        guard let current = session.first(where: { $0.id == entry.id }) else { return }
        change(entry, by: -current.count)
    }

    private func change(_ entry: SessionEntry, by delta: Int) {
        guard let index = session.firstIndex(where: { $0.id == entry.id }) else { return }
        do {
            switch destination {
            case .collection(let addCardCopies):
                try addCardCopies.execute(delta, of: entry.card, variant: entry.variant)
                session[index].count += delta
            case .binder(let binderID, _, _, let remove):
                // Only ever one, so any step down takes the card back out.
                guard delta < .zero else { return }
                try remove.execute(cardID: entry.card.cardID, binderID: binderID)
                binderCardIDs.remove(entry.card.cardID)
                session[index].count = .zero
            }
            if session[index].count <= .zero { session.remove(at: index) }
            actionError = nil
        } catch {
            actionError = userMessage(for: error)
        }
    }

    private func apply(_ found: ScanMatch?, readNumber: Bool) {
        guard let found else {
            candidate = nil
            readingsWithoutCard += 1
            if readingsWithoutCard >= Constants.readingsUntilCardLeft {
                isCardInView = false
                lastAddedCardID = nil
                if matchedCardID == nil {
                    status = readNumber ? .readingCard : .lookingForCard
                }
            }
            return
        }
        readingsWithoutCard = 0
        // Exact reads (code and number) count at once; otherwise two readings must agree.
        let isConfirmed = found.isExact || candidate?.card.cardID == found.card.cardID
        candidate = found
        guard isConfirmed else { return }
        isCardInView = true

        if matchedCardID != found.card.cardID {
            lastAddedCardID = nil
            selectedVariant = .normal
            status = .matched(found)
            completeDetails(of: found.card)
        }
        if isContinuous, lastAddedCardID != found.card.cardID {
            lastAddedCardID = found.card.cardID
            addCurrentCard()
        }
    }

    private var matchedCardID: String? {
        if case .matched(let match) = status { match.card.cardID } else { nil }
    }

    private func record(_ card: CollectibleCard, variant: CardVariant) {
        if let index = session.firstIndex(where: { $0.card.cardID == card.cardID && $0.variant == variant }) {
            session[index].count += Constants.copiesPerAdd
        } else {
            session.insert(SessionEntry(card: card, variant: variant, count: Constants.copiesPerAdd), at: session.startIndex)
        }
    }

    /// Details bring the variants for the tray and the functional key for the collection.
    private func completeDetails(of card: CollectibleCard) {
        let loadCardDetails = loadCardDetails
        Task { try? await loadCardDetails.execute(cardIDs: [card.cardID]) }
    }
}
#endif
