import Charts
import SwiftUI

/// The win rate after each match, with 50% marked and a line where each
/// version starts. Guides are plain grey: in a chart, `.secondary` would be a
/// shade of the line's colour.
struct WinRateChart: View {
    private enum Constants {
        static let height: CGFloat = 160
        static let half = 0.5
        static let dash: [CGFloat] = [3, 4]
        static let pointSize: CGFloat = 40
        static let versionLineOpacity = 0.5
        static let versionLabelInset: CGFloat = 4
    }

    let trend: [DeckStats.TrendPoint]

    @ScaledMetric(relativeTo: .body) private var height = Constants.height

    /// `height` is at the default text size, and scales with it.
    init(trend: [DeckStats.TrendPoint], height: CGFloat? = nil) {
        self.trend = trend
        _height = ScaledMetric(wrappedValue: height ?? Constants.height, relativeTo: .body)
    }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// False until the chart is first on screen: the line starts flat on the
    /// 50% guide and rises to the real win rates.
    @State private var isRevealed = false

    var body: some View {
        Chart {
            RuleMark(y: .value(Text(.deckStatsWinRateLabel), Constants.half))
                .lineStyle(StrokeStyle(dash: Constants.dash))
                .foregroundStyle(.themeSecondaryText)
            ForEach(versionStarts, id: \.index) { start in
                RuleMark(x: .value(Text(.deckStatsMatchAxisLabel), start.index))
                    .foregroundStyle(.themeSecondaryText.opacity(Constants.versionLineOpacity))
            }
            ForEach(Array(trend.enumerated()), id: \.offset) { index, point in
                LineMark(
                    x: .value(Text(.deckStatsMatchAxisLabel), index + 1),
                    y: .value(Text(.deckStatsWinRateLabel), shownRate(point.winRate))
                )
                .interpolationMethod(.monotone)
            }
            if let last = trend.last {
                PointMark(
                    x: .value(Text(.deckStatsMatchAxisLabel), trend.count),
                    y: .value(Text(.deckStatsWinRateLabel), shownRate(last.winRate))
                )
                .symbolSize(Constants.pointSize)
            }
        }
        .chartYScale(domain: 0...1)
        .chartXScale(domain: 1...max(trend.count, 2))
        .chartYAxis {
            AxisMarks(values: [0, Constants.half, 1]) { value in
                AxisGridLine()
                AxisValueLabel {
                    if let rate = value.as(Double.self) { Text(rate, format: .wholePercent) }
                }
            }
        }
        .chartXAxis(.hidden)
        .chartOverlay { proxy in
            // Charts left annotations on these rules undrawn, so the labels are
            // placed by hand: beside each line's foot, where a win rate rarely sits.
            GeometryReader { geometry in
                if let plotFrame = proxy.plotFrame {
                    let plot = geometry[plotFrame]
                    ForEach(versionStarts, id: \.index) { start in
                        if let x = proxy.position(forX: start.index) {
                            Text(.deckDetailVersionLabel(start.number))
                                .font(.caption2.monospaced())
                                .foregroundStyle(.themeSecondaryText)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                                .offset(
                                    x: plot.minX + x + Constants.versionLabelInset,
                                    y: plot.maxY - geometry.size.height - Constants.versionLabelInset
                                )
                        }
                    }
                }
            }
            .accessibilityHidden(true)
        }
        .frame(height: height)
        .animation(reduceMotion ? nil : Motion.reveal, value: trend)
        .accessibilityLabel(Text(.deckStatsTrendLabel))
        .onAppear {
            guard !isRevealed else { return }
            withAnimation(reduceMotion ? nil : Motion.reveal) { isRevealed = true }
        }
    }

    private func shownRate(_ winRate: Double) -> Double {
        isRevealed ? winRate : Constants.half
    }

    /// Where the version changes from the match before, as 1-based match numbers.
    private var versionStarts: [(index: Int, number: Int)] {
        trend.enumerated().compactMap { index, point in
            guard index > 0, let number = point.versionNumber, number != trend[index - 1].versionNumber else { return nil }
            return (index + 1, number)
        }
    }
}
