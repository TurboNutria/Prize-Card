import SwiftUI

extension PlayViewData.Item {
    var route: Route {
        switch self {
        case .match(let match): .match(id: match.uuid)
        case .tournament(let tournament): .tournament(id: tournament.uuid)
        case .testingSession(let session): .testingSession(id: session.uuid)
        }
    }
}

/// The Play log leads with the matchup, keeping the result in the margin.
struct PlayLogRow: View {
    let item: PlayViewData.Item
    @ScaledMetric(relativeTo: .body) private var side: CGFloat = 34
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 12) {
            mark.frame(width: side, height: side)
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                : AnyLayout(HStackLayout(spacing: 8))
            layout {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.logTitle).font(.body.weight(.medium))
                    Text(item.logDetail).font(.subheadline).foregroundStyle(.themeSecondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let score = item.logScore {
                    Text(score)
                        .font(.subheadline.monospaced())
                        .layoutPriority(1)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var mark: some View {
        switch item {
        case .match(let match):
            MatchResultBadge(result: match.result)
        case .testingSession:
            Image(systemName: "testtube.2")
                .font(.title3)
                .foregroundStyle(.themeAccent)
                .accessibilityLabel(Text(.playFilterTestingOption))
        case .tournament(let tournament):
            TournamentCategoryBadge(category: tournament.category, side: side)
        }
    }
}
