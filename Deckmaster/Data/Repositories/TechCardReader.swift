import Foundation
import SwiftData

/// Resolves only the short list requested by Get advice. A name alone can
/// refer to Pokémon with entirely different attacks.
struct TechCardReader: TechCardReading {
    private static let maximumTextLength = 800

    let modelContainer: ModelContainer
    let resolver: any CardResolving
    let cardDetails: any CardDetailsLoading

    func withCardText(_ candidates: [MatchupAdviceFacts.TechCandidate], format: GameFormat) async throws -> [MatchupAdviceFacts.TechCandidate] {
        let lines = candidates.compactMap(\.lookupLine)
        guard !lines.isEmpty else { return [] }
        let resolved = try await resolver.resolve(lines, format: format)
        var idsByLine: [DeckListEntry: String] = [:]
        for result in resolved where result.match == .exact {
            guard let entry = result.entry, NameNormalizer.normalize(entry.name) == NameNormalizer.normalize(result.line.name) else { continue }
            idsByLine[result.line] = entry.cardID
        }
        let ids = Array(idsByLine.values)
        guard !ids.isEmpty else { return [] }
        // A failed download can still leave cached or partially loaded cards.
        do {
            try await cardDetails.loadDetails(for: ids)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            // Continue with the local catalog.
        }
        try Task.checkCancellation()
        let cards = try ModelContext(modelContainer).fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { ids.contains($0.cardID) }))
        return candidates.compactMap { candidate in
            guard let line = candidate.lookupLine, let id = idsByLine[line],
                  let card = cards.first(where: { $0.cardID == id && $0.normalizedName == candidate.id }),
                  let text = Self.text(for: card) else { return nil }
            var verified = candidate
            verified.evidence = .init(cardID: id, text: text)
            return verified
        }
    }

    /// Keep complete effects, including their costs and restrictions. Skip
    /// unusually long entries instead of truncating a condition mid-sentence.
    private static func text(for card: CatalogCard) -> String? {
        var lines: [String] = []
        if let effect = card.effect { lines.append(effect) }
        for ability in card.abilities where !ability.effect.isEmpty {
            lines.append("\(ability.kind) \(ability.name): \(ability.effect)")
        }
        for attack in card.attacks {
            let details = [attack.damage, attack.effect].compactMap { $0 }.joined(separator: " ")
            guard !details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { continue }
            let cost = attack.cost.joined(separator: ", ")
            lines.append("Attack \(attack.name) (\(cost)): \(details)")
        }
        let text = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, text.count <= maximumTextLength else { return nil }
        return text
    }
}

private extension MatchupAdviceFacts.TechCandidate {
    var lookupLine: DeckListEntry? {
        guard let reference else { return nil }
        return DeckListEntry(count: 1, name: name, reference: reference, section: nil)
    }
}
