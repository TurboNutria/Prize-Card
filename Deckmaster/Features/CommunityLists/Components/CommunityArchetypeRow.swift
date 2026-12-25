import SwiftUI

/// "Dragapult" over "6 lists · best 1st".
struct CommunityArchetypeRow: View {
    private enum Constants {
        static let iconSize: CGFloat = 36
    }

    let group: CommunityArchetypeGroup

    @ScaledMetric(relativeTo: .body) private var iconSize = Constants.iconSize

    var body: some View {
        HStack {
            ArchetypeIconView(name: group.name)
                .frame(width: iconSize, height: iconSize)
                .accessibilityHidden(true)
            VStack(alignment: .leading) {
                Text(group.name)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.themeSecondaryText)
            }
        }
    }

    private var detail: String {
        var parts = [String(localized: .communityListsListCountLabel(group.lists.count))]
        if let best = group.bestPlacing {
            let formatter = NumberFormatter()
            formatter.numberStyle = .ordinal
            parts.append(String(localized: .communityListsBestPlacingLabel(formatter.string(from: NSNumber(value: best)) ?? String(best))))
        }
        return parts.joined(separator: TextSeparator.middleDot)
    }
}
