import SwiftUI

/// The record over every deck, the signature deck, going first or second,
/// and the archetypes that stand out. Testing matches never count, as in a
/// deck's stats.
struct TrainerPlaySection: View {
    let stats: TrainerStats
    let signatureDeck: Deck?
    /// Set while the record row is scrolled away, for the page to float it.
    @Binding var isRecordScrolledPast: Bool

    var body: some View {
        GlassSection(title: Text(.trainerPlayHeader).font(.sectionTitle).foregroundStyle(.themeInk), titleStyle: .primary) {
            if stats.record.total == .zero {
                Text(.trainerNoMatchesLabel)
                    .foregroundStyle(.primary.opacity(0.78))
            } else {
                TrainerRecordRow(stats: stats)
                    .reportsScrolledPast($isRecordScrolledPast)
            }
            if let signatureDeck {
                GlassNavigationRow(value: .deck(id: signatureDeck.uuid)) {
                    TrainerSignatureDeckRow(deck: signatureDeck)
                }
            }
            if stats.goingFirst.total + stats.goingSecond.total > .zero {
                TurnRecordRow(title: .deckStatsGoingFirstLabel, record: stats.goingFirst)
                TurnRecordRow(title: .deckStatsGoingSecondLabel, record: stats.goingSecond)
            }
            if let mostFaced = stats.mostFaced {
                TrainerMatchupRow(title: .trainerMostFacedLabel, matchup: mostFaced)
            }
            if let best = stats.bestMatchup {
                TrainerMatchupRow(title: .trainerBestMatchupLabel, matchup: best)
            }
            if let worst = stats.worstMatchup {
                TrainerMatchupRow(title: .trainerWorstMatchupLabel, matchup: worst)
            }
        } footer: {
            if stats.record.total > .zero {
                Text(.trainerPlayFooter)
            }
        }
        .labeledContentStyle(RowLabeledContentStyle())
    }
}
