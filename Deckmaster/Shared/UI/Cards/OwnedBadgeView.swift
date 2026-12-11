import SwiftUI

struct OwnedBadgeView: View {
    private enum Constants {
        static let horizontalPadding: CGFloat = 5
        static let verticalPadding: CGFloat = 2
    }

    let quantity: Int

    var body: some View {
        Text(.commonCopiesBadge(quantity))
            .font(.caption2.bold())
            .monospacedDigit()
            .rollingNumber(quantity)
            .padding(.horizontal, Constants.horizontalPadding)
            .padding(.vertical, Constants.verticalPadding)
            .background(.thinMaterial, in: .capsule)
    }
}
