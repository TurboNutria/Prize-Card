import SwiftUI

/// The card's art, blurred, behind a card page's header.
struct CardArtBackdropView: View {
    private enum Constants {
        static let appearDuration = 0.3
    }

    let imageBaseURL: URL?
    let theme: CardTheme
    let headerGeometry: HeaderGeometry

    @Environment(\.artwork) private var artwork
    @State private var backdrop: PlatformImage?

    var body: some View {
        HeaderBackdropView(backdrop: backdrop, theme: theme, headerGeometry: headerGeometry)
            .task(id: imageBaseURL) {
                guard let imageBaseURL else {
                    backdrop = nil
                    return
                }
                guard let blurred = await artwork.backdrop(of: imageBaseURL) else { return }
                withAnimation(.easeOut(duration: Constants.appearDuration)) {
                    backdrop = blurred
                }
            }
    }
}
