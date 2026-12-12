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
                    Text(item.logDetail).font(.subheadline).foregroundStyle(.secondary)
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
            let category = tournament.category
            let outline = RoundedRectangle(cornerRadius: side * (category.hasSquareStamp ? 0.18 : 0.5))
            ViewThatFits(in: .horizontal) {
                Text(category.stampTitle)
                    .font(.system(size: side * 0.30, weight: .heavy, design: .rounded))
                    .fixedSize()
                Image(systemName: category == .online ? "globe" : "trophy")
                    .font(.system(size: side * 0.44, weight: .semibold))
            }
            .padding(4)
            .frame(width: side, height: side)
            .overlay(outline.strokeBorder(lineWidth: 1.5))
            .overlay(outline.strokeBorder(style: StrokeStyle(lineWidth: 0.75, dash: [2, 2])).padding(3))
            .foregroundStyle(category.stampColor.mix(with: .primary, by: 0.25))
            .rotationEffect(.degrees(-7))
            .accessibilityLabel(Text(category.title))
        }
    }
}
