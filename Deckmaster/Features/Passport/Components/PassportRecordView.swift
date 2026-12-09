import SwiftUI

/// The record over every deck on a card, with matches, tournaments and win rate.
struct PassportRecordView: View {
    private enum Constants {
        static let padding: CGFloat = 14
        static let spacing: CGFloat = 4
        static let borderWidth: CGFloat = 1
    }

    let record: WinLossRecord
    let tournamentCount: Int

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                Text(record.recordText)
                    .font(.display(.title, weight: .heavy))
                    .monospacedDigit()
                Text(detailText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let winRate = record.winRate {
                VStack(alignment: .trailing, spacing: Constants.spacing) {
                    Text(winRate, format: .wholePercent)
                        .font(.display(.title3))
                        .foregroundStyle(.themeAccent)
                    Text(.passportWinRateCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(Constants.padding)
        .background(.themeSurface, in: .rect(cornerRadius: CornerRadius.container, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: CornerRadius.container, style: .continuous)
                .strokeBorder(.separator, lineWidth: Constants.borderWidth)
        }
    }

    /// "239 matches · 22 tournaments".
    private var detailText: String {
        [
            String(localized: .commonMatchCountLabel(record.total)),
            String(localized: .passportTournamentCountLabel(tournamentCount)),
        ]
        .joined(separator: TextSeparator.middleDot)
    }
}
