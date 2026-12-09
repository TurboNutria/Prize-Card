import SwiftUI

/// The latest stamps, four to a row, and how many more there are.
struct PassportStampsView: View {
    private enum Constants {
        static let columns = 4
        static let spacing: CGFloat = 8
        static let headerSpacing: CGFloat = 10
        static let tracking: CGFloat = 1.2
    }

    let stamps: [TournamentStamp]
    let moreCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.headerSpacing) {
            Text(.passportStampsHeader)
                .font(.caption2.weight(.semibold))
                .tracking(Constants.tracking)
                .textCase(.uppercase)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: Constants.spacing) {
                ForEach(rows, id: \.first?.id) { row in
                    HStack(spacing: Constants.spacing) {
                        ForEach(row) { stamp in
                            TournamentStampView(stamp: stamp, side: side)
                        }
                    }
                }
            }
            if moreCount > .zero {
                Text(.passportMoreStampsLabel(moreCount))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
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
