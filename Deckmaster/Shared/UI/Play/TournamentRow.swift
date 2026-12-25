import SwiftUI

/// A tournament as a row: its name, date and deck, and the placing or,
/// while it's in progress, the record so far.
struct TournamentRow: View {
    private enum Constants {
        static let iconSide: CGFloat = 32
        static let symbol = "trophy.fill"
    }

    let tournament: Tournament

    var body: some View {
        HStack {
            SymbolTileView(symbol: Constants.symbol, tone: .play, side: Constants.iconSide)
            VStack(alignment: .leading) {
                Text(tournament.name)
                Text(tournament.dateAndDeckText)
                    .font(.subheadline)
                    .foregroundStyle(.themeSecondaryText)
            }
            Spacer()
            Text(trailingText)
                .monospaced(showsRecord)
                .monospacedDigit()
                .foregroundStyle(.themeSecondaryText)
        }
        .accessibilityElement(children: .combine)
    }

    private var trailingText: String {
        showsRecord ? tournament.record.recordText : tournament.placingText ?? ""
    }

    /// Records are set in mono, as everywhere; a placing reads as words.
    private var showsRecord: Bool {
        !tournament.isFinished || tournament.placingText == nil
    }
}
