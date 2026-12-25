import SwiftUI

/// A testing session as a row: its name, a detail line and the record so far.
struct TestingSessionRow: View {
    private enum Constants {
        static let iconSide: CGFloat = 32
        static let symbol = "testtube.2"
    }

    let session: TestingSession
    /// Play shows the date and deck; the deck's stats, the record by version.
    var detail: String?

    var body: some View {
        HStack {
            SymbolTileView(symbol: Constants.symbol, tone: .testing, side: Constants.iconSide)
            VStack(alignment: .leading) {
                Text(session.name)
                Text(detail ?? session.dateAndDeckText)
                    .font(.subheadline)
                    .foregroundStyle(.themeSecondaryText)
                    .monospacedDigit()
            }
            Spacer()
            Text(session.record.recordText)
                .monospaced()
                .foregroundStyle(.themeSecondaryText)
        }
        .accessibilityElement(children: .combine)
    }
}
