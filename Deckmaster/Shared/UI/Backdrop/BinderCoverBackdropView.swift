import SwiftUI

/// A binder's cover cards, laid out as on the cover and blurred, behind a
/// binder page's header.
struct BinderCoverBackdropView: View {
    private enum Constants {
        static let appearDuration = 0.3
    }

    /// In cover order.
    let imageBaseURLs: [URL]
    let theme: CardTheme
    let headerGeometry: HeaderGeometry

    @Environment(\.artwork) private var artwork
    @State private var backdrop: PlatformImage?

    var body: some View {
        HeaderBackdropView(backdrop: backdrop, theme: theme, headerGeometry: headerGeometry)
            .task(id: imageBaseURLs) {
                let blurred = await artwork.cover(of: imageBaseURLs)
                guard !Task.isCancelled else { return }
                withAnimation(.easeOut(duration: Constants.appearDuration)) {
                    backdrop = blurred
                }
            }
    }
}
