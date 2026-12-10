import SwiftUI

/// Generic types cannot hold static stored properties.
private enum SideBySideSectionsConstants {
    static let columnSpacing: CGFloat = 16
    static let rowSpacing: CGFloat = 32
    static let minimumColumnWidth: CGFloat = 280
}

/// Two sections next to each other when both get a readable width, one
/// above the other otherwise.
struct SideBySideSections<First: View, Second: View>: View {
    @ViewBuilder let first: First
    @ViewBuilder let second: Second

    @ScaledMetric(relativeTo: .body) private var minimumColumnWidth = SideBySideSectionsConstants.minimumColumnWidth
    @State private var isSideBySide = false

    var body: some View {
        let layout = isSideBySide
            ? AnyLayout(HStackLayout(alignment: .top, spacing: SideBySideSectionsConstants.columnSpacing))
            : AnyLayout(VStackLayout(spacing: SideBySideSectionsConstants.rowSpacing))
        layout {
            first.frame(maxWidth: .infinity)
            second.frame(maxWidth: .infinity)
        }
        .onGeometryChange(for: Bool.self) {
            $0.size.width >= minimumColumnWidth * 2 + SideBySideSectionsConstants.columnSpacing
        } action: {
            isSideBySide = $0
        }
    }
}
