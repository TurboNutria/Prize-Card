import SwiftUI

/// A pasted line that is neither a card nor a header, shown as written.
struct UnreadableLineRow: View {
    private enum Constants {
        static let symbol = "text.badge.xmark"
        static let textSpacing: CGFloat = 2
    }

    let line: DecodedDeckList.UnreadableLine

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.textSpacing) {
            Label {
                Text(.importReviewUnreadableLabel(line.lineNumber))
                    .foregroundStyle(.red)
            } icon: {
                Image(systemName: Constants.symbol).symbolTone(.danger)
            }
            Text(verbatim: line.text)
                .font(.footnote.monospaced())
                .foregroundStyle(.themeSecondaryText)
        }
        .accessibilityElement(children: .combine)
    }
}
