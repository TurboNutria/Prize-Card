import SwiftUI

struct CommunityCreditRow: View {
    let name: Text
    let detail: LocalizedStringResource
    let url: URL

    private enum Constants {
        static let symbol = "arrow.up.right"
        static let spacing: CGFloat = 4
    }

    var body: some View {
        Link(destination: url) {
            LabeledContent {
                Image(systemName: Constants.symbol)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            } label: {
                VStack(alignment: .leading, spacing: Constants.spacing) {
                    name
                    Text(detail)
                        .font(.footnote)
                        .foregroundStyle(.themeSecondaryText)
                }
            }
        }
    }
}
