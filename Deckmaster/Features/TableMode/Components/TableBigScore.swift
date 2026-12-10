import SwiftUI

/// The number read from across the table: a round's games or a record.
struct TableBigScore: View {
    private enum Constants {
        static let size: CGFloat = 76
        static let minimumScale: CGFloat = 0.5
    }

    let text: String

    var body: some View {
        Text(verbatim: text)
            .font(.system(size: Constants.size, weight: .bold).width(.expanded))
            .monospacedDigit()
            .contentTransition(.numericText())
            .lineLimit(1)
            .minimumScaleFactor(Constants.minimumScale)
    }
}
