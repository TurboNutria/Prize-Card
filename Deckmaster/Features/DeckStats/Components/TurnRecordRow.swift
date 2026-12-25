import SwiftUI

/// Games going first or second: "69%" then "9–4" in mono, as matchups read.
struct TurnRecordRow: View {
    let title: LocalizedStringResource
    let record: WinLossRecord

    var body: some View {
        LabeledContent(title) {
            HStack {
                if let winRate = record.winRate {
                    Text(winRate, format: .wholePercent)
                        .monospacedDigit()
                        .foregroundStyle(.themeText)
                }
                Text(record.scoreText)
                    .monospaced()
                    .foregroundStyle(.themeSecondaryText)
            }
        }
    }
}
