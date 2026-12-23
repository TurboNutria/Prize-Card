import SwiftUI

/// The larger collections share one adaptive grid and load rows on demand.
struct LazyCardGrid<Content: View>: View {
    @ViewBuilder let content: Content

    @Environment(\.cardGridZoom) private var zoom
    @ScaledMetric(relativeTo: .body) private var textScale = 1.0

    var body: some View {
        let column = GridItem(.adaptive(minimum: zoom.minimumWidth(scaledBy: textScale)), spacing: 10, alignment: .top)
        LazyVGrid(columns: [column], spacing: 14) {
            content
        }
    }
}
