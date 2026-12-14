import Foundation

/// The art for each card a Live log names: the deck's own printing when the
/// trainer's deck has the card, otherwise the newest one legal in the format.
struct ResolveLiveLogArtUseCase {
    private let reader: any LiveLogCardReading
    private let resolver: any CardResolving

    init(reader: any LiveLogCardReading, resolver: any CardResolving) {
        self.reader = reader
        self.resolver = resolver
    }

    /// Keyed by the names as the log writes them. A name that can't be
    /// matched is left out, and the screen shows it without art.
    func execute(names: [String], language: LiveLogLanguage, deckCardIDs: [String], format: GameFormat) async throws -> [String: LiveCardArt] {
        let unique = Array(Set(names))
        let english = try await reader.englishNames(for: unique, language: language)
        let deckArt = try await reader.art(forCardIDs: deckCardIDs)

        var art: [String: LiveCardArt] = [:]
        var logNamesByEnglish: [String: [String]] = [:]
        for name in unique {
            guard let englishName = english[name] else { continue }
            if let url = deckArt[NameNormalizer.normalize(englishName)] {
                art[name] = LiveCardArt(englishName: englishName, imageBaseURL: url)
            } else {
                logNamesByEnglish[englishName, default: []].append(name)
            }
        }

        let englishNames = Array(logNamesByEnglish.keys)
        let lines = englishNames.map { DeckListEntry(count: 1, name: $0, reference: nil, section: nil) }
        let resolved = try await resolver.resolve(lines, format: format)
        for (englishName, line) in zip(englishNames, resolved) {
            for name in logNamesByEnglish[englishName] ?? [] {
                art[name] = LiveCardArt(englishName: englishName, imageBaseURL: line.imageBaseURL)
            }
        }
        return art
    }
}
