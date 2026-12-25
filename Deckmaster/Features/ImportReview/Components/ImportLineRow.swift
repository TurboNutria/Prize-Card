import SwiftUI

/// "4 Dreepy · TWM 128", or what went wrong with the line.
struct ImportLineRow: View {
    private enum Constants {
        static let thumbnailWidth: CGFloat = 36
        static let spacing: CGFloat = 12
        static let textSpacing: CGFloat = 2
        static let iconSpacing: CGFloat = 4
        static let byNameSymbol = "questionmark.circle.fill"
        static let notFoundSymbol = "xmark.circle.fill"
    }

    let line: ImportReviewLine

    @ScaledMetric(relativeTo: .body) private var thumbnailWidth = Constants.thumbnailWidth

    var body: some View {
        let resolved = line.resolved
        HStack(spacing: Constants.spacing) {
            CardImageView(imageBaseURL: resolved.imageBaseURL, cardName: resolved.entry?.name ?? resolved.line.name)
                .frame(width: thumbnailWidth)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(verbatim: "\(resolved.line.count) \(resolved.entry?.name ?? resolved.line.name)")
                detail(resolved)
                    .font(.footnote)
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func detail(_ resolved: ResolvedDeckLine) -> some View {
        switch resolved.match {
        case .exact:
            Text(verbatim: resolved.printing?.displayText ?? "")
                .foregroundStyle(.themeSecondaryText)
        case .byName:
            HStack(spacing: Constants.iconSpacing) {
                Image(systemName: Constants.byNameSymbol).symbolTone(.warning)
                Text(.importReviewMatchedByNameLabel(resolved.printing?.displayText ?? ""))
            }
            .foregroundStyle(.orange)
        case .notFound:
            HStack(spacing: Constants.iconSpacing) {
                Image(systemName: Constants.notFoundSymbol).symbolTone(.danger)
                Text(.importReviewNotFoundLabel)
            }
            .foregroundStyle(.red)
        }
    }
}
