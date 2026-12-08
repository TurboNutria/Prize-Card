import Foundation
import Observation

/// Every import passes here: what matched, what needs a look, and the deck
/// rules on what would be created.
@Observable
final class ImportReviewViewModel {
    let format: GameFormat
    let unreadableLines: [DecodedDeckList.UnreadableLine]
    private(set) var state: LoadState = .idle
    private(set) var lines: [ImportReviewLine] = []
    private(set) var createError: LocalizedStringResource?

    private let decoded: DecodedDeckList
    private let name: String?
    private let archetypeID: String?
    private let createDeck: CreateDeckUseCase
    private let resolveDeckList: ResolveDeckListUseCase

    /// `name` nil names the deck after its hero card. `archetypeID` is the one
    /// picked in New deck, or a community list's own.
    init(
        decoded: DecodedDeckList,
        name: String?,
        format: GameFormat,
        archetypeID: String? = nil,
        createDeck: CreateDeckUseCase,
        resolveDeckList: ResolveDeckListUseCase
    ) {
        self.decoded = decoded
        self.unreadableLines = decoded.unreadableLines
        self.name = name
        self.format = format
        self.archetypeID = archetypeID
        self.createDeck = createDeck
        self.resolveDeckList = resolveDeckList
    }

    func load() async {
        guard state != .loading, state != .loaded else { return }
        state = .loading
        do {
            let resolved = try await resolveDeckList.execute(decoded.list, format: format)
            lines = resolved.enumerated().map { ImportReviewLine(id: $0.offset, resolved: $0.element) }
            state = .loaded
        } catch is CancellationError {
            state = .idle
        } catch {
            state = .failed(userMessage(for: error))
        }
    }

    var linesNeedingALook: [ImportReviewLine] {
        lines.filter(\.needsALook)
    }

    var matchedLines: [ImportReviewLine] {
        lines.filter { !$0.needsALook }
    }

    var cardCount: Int {
        entries.reduce(0) { $0 + $1.count }
    }

    var validation: DeckValidation {
        DeckValidator.validate(entries, format: format)
    }

    var canCreate: Bool {
        state == .loaded && !entries.isEmpty
    }

    /// A card picked by hand for a line that needed a look; it counts as matched.
    func choose(_ picked: PickedCard, for line: ImportReviewLine) {
        guard let index = lines.firstIndex(where: { $0.id == line.id }) else { return }
        let original = line.resolved.line
        let resolved = ResolvedDeckLine(
            line: original,
            match: .exact,
            entry: picked.entry.with(count: original.count),
            printing: picked.printing,
            imageBaseURL: picked.imageBaseURL
        )
        lines[index] = ImportReviewLine(id: line.id, resolved: resolved)
    }

    func remove(_ line: ImportReviewLine) {
        lines.removeAll { $0.id == line.id }
    }

    func create() -> UUID? {
        do {
            createError = nil
            return try createDeck.execute(
                name: name,
                fallbackName: String(localized: .newDeckDefaultNameLabel),
                format: format,
                archetypeID: archetypeID,
                lines: lines.map(\.resolved)
            )
        } catch {
            createError = userMessage(for: error)
            return nil
        }
    }

    private var entries: [DeckEntry] {
        lines.compactMap(\.resolved.entry)
    }
}
