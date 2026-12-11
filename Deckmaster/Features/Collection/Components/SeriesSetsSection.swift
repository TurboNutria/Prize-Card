import SwiftUI

/// One era and its sets, newest first.
struct SeriesSetsSection: View {
    private enum Constants {
        static let tileWidth: CGFloat = 160
        static let spacing: CGFloat = 12
        static let gridSpacing: CGFloat = 12
    }

    let name: String
    let sets: [CatalogSet]
    let progress: [String: SetProgress]

    @ScaledMetric(relativeTo: .body) private var tileWidth = Constants.tileWidth

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(name)
                .font(.display(.title3, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            GlassEffectContainer {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: tileWidth), spacing: Constants.gridSpacing)], spacing: Constants.gridSpacing) {
                    ForEach(sortedSets) { set in
                        NavigationLink(value: Route.set(id: set.setID)) {
                            SetTileView(set: set, progress: progress[set.setID])
                        }
                        .buttonStyle(.plain)
                        .routeZoomTarget(.set(id: set.setID))
                    }
                }
            }
        }
    }

    private var sortedSets: [CatalogSet] {
        sets.sorted { ($0.releaseDate ?? .distantPast, $1.setID) > ($1.releaseDate ?? .distantPast, $0.setID) }
    }
}
