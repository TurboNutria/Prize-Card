import SwiftUI

/// "Sets" as tiles side by side, for a wide page.
struct SearchSetTilesSection: View {
    private enum Constants {
        static let headerSpacing: CGFloat = 8
        static let spacing: CGFloat = 12
        static let tileMinWidth: CGFloat = 260
        static let tilePadding: CGFloat = 16
        static let tileMinHeight: CGFloat = 52
    }

    let sets: [CatalogSet]

    @ScaledMetric(relativeTo: .body) private var tileMinWidth = Constants.tileMinWidth

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.headerSpacing) {
            Text(.searchSetsHeader)
                .font(.headline)
                .foregroundStyle(.secondary)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: tileMinWidth), spacing: Constants.spacing)], spacing: Constants.spacing) {
                ForEach(sets) { set in
                    NavigationLink(value: Route.set(id: set.setID)) {
                        SearchSetRow(set: set)
                            .padding(.horizontal, Constants.tilePadding)
                            .frame(maxWidth: .infinity, minHeight: Constants.tileMinHeight, alignment: .leading)
                            .background(.themeSurface, in: .tileRect)
                            .contentShape(.tileRect)
                            .routeZoomAnchor(in: .tileRect)
                    }
                    .buttonStyle(.plain)
                    .routeZoomTarget(.set(id: set.setID))
                }
            }
        }
    }
}
