import SwiftUI

/// The result, who went first, how it ended, the turns and the mulligans.
struct GameLogSummarySection: View {
    private enum Constants {
        static let badgeSide: CGFloat = 44
    }

    let log: LiveGameLog

    @ScaledMetric(relativeTo: .title) private var badgeSide = Constants.badgeSide

    var body: some View {
        GlassSection {
            if let result = log.result {
                HStack {
                    MatchResultBadge(result: result)
                        .frame(width: badgeSide, height: badgeSide)
                    Text(result.title)
                        .font(.title2.weight(.semibold))
                }
                .accessibilityElement(children: .combine)
            }
            if let wentFirst = log.wentFirst {
                Text(wentFirst ? .matchDetailWentFirstLabel : .matchDetailWentSecondLabel)
            }
            LabeledContent(.gameLogEndingLabel) { Text(log.ending.title) }
            LabeledContent(.gameLogTurnsLabel) { Text(log.turns.count, format: .number) }
            if !log.mulligans.isEmpty {
                LabeledContent(.gameLogMulligansLabel) {
                    Text(.gameLogMulligansValue(log.mulligans[.you] ?? 0, log.mulligans[.opponent] ?? 0))
                }
            }
        }
        .labeledContentStyle(RowLabeledContentStyle())
    }
}
