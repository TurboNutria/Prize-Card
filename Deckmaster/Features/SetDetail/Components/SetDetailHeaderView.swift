import SwiftUI

struct SetDetailHeaderView: View {
    private enum Constants {
        static let spacing: CGFloat = 8
    }

    let set: CatalogSet
    let progress: SetProgress?
    let secretRareCount: Int

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let owned = progress?.ownedCards ?? .zero
        let fraction = progress?.fraction ?? .zero
        VStack(alignment: .leading, spacing: Constants.spacing) {
            HStack(alignment: .firstTextBaseline) {
                Text(.setDetailProgressLabel(owned, set.officialCardCount))
                    .font(.title3.bold())
                    .monospacedDigit()
                    .rollingNumber(owned)
                if isComplete, !dynamicTypeSize.isAccessibilitySize {
                    ribbon
                }
                Spacer()
                Text(summary(fraction: fraction))
                    .font(.subheadline)
                    .foregroundStyle(.themeSecondaryText)
            }
            if isComplete, dynamicTypeSize.isAccessibilitySize {
                ribbon
            }
            ProgressBarView(fraction: fraction, fillsOnAppear: true)
            if secretRareCount > 0 {
                Text(.setDetailSecretRaresLabel(secretRareCount))
                    .font(.footnote)
                    .foregroundStyle(.themeSecondaryText)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var isComplete: Bool {
        progress?.isComplete == true
    }

    /// Beside the count; on its own line at accessibility sizes, where it won't fit.
    private var ribbon: some View {
        SetCompleteRibbon()
            .font(.subheadline)
    }

    private func summary(fraction: Double) -> String {
        var parts = [fraction.formatted(.wholePercent)]
        if let code = set.ptcglCode { parts.append(code) }
        if let date = set.releaseDate { parts.append(date.formatted(.releaseMonth)) }
        return parts.joined(separator: TextSeparator.middleDot)
    }
}
