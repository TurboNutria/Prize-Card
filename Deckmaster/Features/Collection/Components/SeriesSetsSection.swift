import SwiftUI

/// One era and its sets, newest first. Its title stays under the bar while
/// its sets scroll by.
struct SeriesSetsSection: View {
    private enum Constants {
        static let tileWidth: CGFloat = 160
        static let gridSpacing: CGFloat = 12
        static let titlePadding: CGFloat = 6
    }

    @State private var isPinned = false

    let name: String
    let sets: [CatalogSet]
    let progress: [String: SetProgress]

    @ScaledMetric(relativeTo: .body) private var tileWidth = Constants.tileWidth

    var body: some View {
        Section {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: tileWidth), spacing: Constants.gridSpacing)], spacing: Constants.gridSpacing) {
                ForEach(sortedSets) { set in
                    NavigationLink(value: Route.set(id: set.setID)) {
                        SetTileView(set: set, progress: progress[set.setID])
                    }
                    .buttonStyle(.plain)
                }
            }
        } header: {
            Text(name)
                .font(.sectionTitle)
                .foregroundStyle(.themeInk)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, Constants.titlePadding)
                .background {
                    // Only the pinned title needs to obscure tiles sliding under it.
                    if isPinned { Rectangle().fill(.regularMaterial) }
                }
                .onGeometryChange(for: Bool.self) { proxy in
                    proxy.frame(in: .scrollView).minY <= 0
                } action: { isPinned = $0 }
                .accessibilityAddTraits(.isHeader)
        }
    }

    private var sortedSets: [CatalogSet] {
        sets.sorted { ($0.releaseDate ?? .distantPast, $1.setID) > ($1.releaseDate ?? .distantPast, $0.setID) }
    }
}
