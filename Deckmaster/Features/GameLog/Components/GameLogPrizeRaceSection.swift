import Charts
import SwiftUI

/// The Prize cards each side had left after every turn, as two steps down.
/// A count drops across the turn it was taken in.
struct GameLogPrizeRaceSection: View {
    private enum Constants {
        static let height: CGFloat = 140
        static let lineWidth: CGFloat = 2.5
    }

    let race: [LivePrizeCount]

    @ScaledMetric(relativeTo: .body) private var height = Constants.height

    var body: some View {
        GlassSection(title: Text(.gameLogPrizeRaceHeader), titleStyle: .secondary) {
            Chart {
                ForEach(race, id: \.turn) { count in
                    LineMark(
                        x: .value(Text(.gameLogTurnAxisLabel), count.turn),
                        y: .value(Text(.gameLogPrizesAxisLabel), count.you),
                        series: .value(Text(.gameLogYouLabel), String(localized: .gameLogYouLabel))
                    )
                    .foregroundStyle(by: .value(Text(.gameLogYouLabel), String(localized: .gameLogYouLabel)))
                    LineMark(
                        x: .value(Text(.gameLogTurnAxisLabel), count.turn),
                        y: .value(Text(.gameLogPrizesAxisLabel), count.opponent),
                        series: .value(Text(.gameLogOpponentLabel), String(localized: .gameLogOpponentLabel))
                    )
                    .foregroundStyle(by: .value(Text(.gameLogOpponentLabel), String(localized: .gameLogOpponentLabel)))
                }
                .interpolationMethod(.stepStart)
                .lineStyle(StrokeStyle(lineWidth: Constants.lineWidth))
            }
            .chartForegroundStyleScale([
                String(localized: .gameLogYouLabel): Color.accentColor,
                String(localized: .gameLogOpponentLabel): Color.gray,
            ])
            .chartYScale(domain: 0...LivePrizeCount.Constants.startingPrizes)
            .chartXScale(domain: 0...max(race.last?.turn ?? 0, 1))
            .chartYAxis {
                AxisMarks(values: Array(0...LivePrizeCount.Constants.startingPrizes))
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: 1))
            }
            .frame(height: height)
        } footer: {
            Text(.gameLogPrizeRaceFooter)
        }
    }
}
