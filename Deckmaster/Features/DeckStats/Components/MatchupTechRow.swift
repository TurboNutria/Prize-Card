import SwiftUI

/// "Iron Hands ex" over "4 of 10 lists", and the model's reason when it picked it.
struct MatchupTechRow: View {
    let candidate: MatchupAdviceFacts.TechCandidate
    let reason: String?

    var body: some View {
        VStack(alignment: .leading) {
            if reason != nil, let reference = candidate.reference {
                Text(verbatim: "\(candidate.name) · \(reference.setCode) \(reference.number)")
            } else {
                Text(candidate.name)
            }
            if let reason {
                Text(reason)
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(.deckStatsTechListsLabel(candidate.listsPlaying, candidate.listCount))
                .font(reason == nil ? .subheadline : .footnote)
                .foregroundStyle(.themeSecondaryText)
        }
        .accessibilityElement(children: .combine)
    }
}
