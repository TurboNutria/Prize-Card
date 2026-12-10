import SwiftUI

/// The latest stamps, four to a row, and how many more there are.
struct PassportStampsView: View {
    private enum Constants {
        static let columns = 4
        static let spacing: CGFloat = 8
        static let headerSpacing: CGFloat = 10
        static let tracking: CGFloat = 1.2
        static let shimmerPeriod: TimeInterval = 5
        static let shimmerInterval: TimeInterval = 1.0 / 24
    }

    let stamps: [TournamentStamp]
    let moreCount: Int
    let animatesFoil: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.headerSpacing) {
            Text(.passportStampsHeader)
                .font(.caption2.weight(.semibold))
                .tracking(Constants.tracking)
                .textCase(.uppercase)
                .foregroundStyle(.secondary)
            if animatesFoil && !reduceMotion && scenePhase == .active {
                TimelineView(.animation(minimumInterval: Constants.shimmerInterval)) { context in
                    let elapsed = context.date.timeIntervalSinceReferenceDate
                    let cycle = elapsed.truncatingRemainder(dividingBy: Constants.shimmerPeriod) / Constants.shimmerPeriod
                    stampRows(phase: Float(cycle * 2 * .pi))
                }
            } else {
                stampRows(phase: 0)
            }
            if moreCount > .zero {
                Text(.passportMoreStampsLabel(moreCount))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    private func stampRows(phase: Float) -> some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            ForEach(rows, id: \.first?.id) { row in
                HStack(spacing: Constants.spacing) {
                    ForEach(row) { stamp in
                        TournamentStampView(stamp: stamp, side: side, passportFoilPhase: phase)
                    }
                }
            }
        }
    }

    /// Fixed sides: the canvas is always the same width.
    private var side: CGFloat {
        let columns = CGFloat(Constants.columns)
        return (DeckImageRenderer.Constants.width - PassportCanvas.Constants.padding * 2 - Constants.spacing * (columns - 1)) / columns
    }

    private var rows: [[TournamentStamp]] {
        stride(from: 0, to: stamps.count, by: Constants.columns).map {
            Array(stamps[$0..<min($0 + Constants.columns, stamps.count)])
        }
    }
}
