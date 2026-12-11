import SwiftUI

/// A record and the last results on a Liquid Glass capsule, floating at the
/// top of a page once its record section has scrolled away.
struct RecordCapsuleView: View {
    private enum Constants {
        static let spacing: CGFloat = 10
        static let badgeSide: CGFloat = 18
        static let badgeSpacing: CGFloat = 3
        static let horizontalPadding: CGFloat = 14
        static let verticalPadding: CGFloat = 8
    }

    let recordText: String
    let recentResults: [MatchResult]
    var isInteractive = false

    @ScaledMetric(relativeTo: .subheadline) private var badgeSide = Constants.badgeSide

    var body: some View {
        HStack(spacing: Constants.spacing) {
            Text(recordText)
                .font(.display(.headline, weight: .heavy))
                .monospacedDigit()
                .rollingNumbers(recordText)
            if !recentResults.isEmpty {
                HStack(spacing: Constants.badgeSpacing) {
                    ForEach(Array(recentResults.enumerated()), id: \.offset) { _, result in
                        MatchResultBadge(result: result)
                            .frame(width: badgeSide, height: badgeSide)
                    }
                }
            }
        }
        .padding(.horizontal, Constants.horizontalPadding)
        .padding(.vertical, Constants.verticalPadding)
        .glassEffect(isInteractive ? .regular.interactive() : .regular, in: .capsule)
        .accessibilityElement(children: .combine)
    }
}
