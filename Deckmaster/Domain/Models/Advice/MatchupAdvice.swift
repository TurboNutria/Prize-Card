import Foundation

/// The model's reading of `MatchupAdviceFacts`, checked: techs it names are
/// only kept when they were among the candidates.
nonisolated struct MatchupAdvice: Hashable, Sendable {
    nonisolated struct Tech: Hashable, Sendable, Identifiable {
        let candidate: MatchupAdviceFacts.TechCandidate
        let reason: String

        var id: String {
            candidate.id
        }
    }

    let summary: String
    let techs: [Tech]

    /// Drops techs that aren't candidates (the model can invent cards),
    /// repeats, and empty text.
    init(summary: String, techs: [(name: String, reason: String)], candidates: [MatchupAdviceFacts.TechCandidate]) {
        self.summary = summary.trimmingCharacters(in: .whitespacesAndNewlines)
        let byID = Dictionary(candidates.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var seen: Set<String> = []
        self.techs = techs.compactMap { name, reason in
            let reason = reason.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let candidate = byID[NameNormalizer.normalize(name)], candidate.reference != nil,
                  candidate.evidence?.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
                  !reason.isEmpty, seen.insert(candidate.id).inserted else {
                return nil
            }
            return Tech(candidate: candidate, reason: reason)
        }
    }
}
