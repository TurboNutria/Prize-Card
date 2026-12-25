import SwiftUI

/// A blurred image from behind the navigation bar down to the end of the
/// header, fading into the themed page. It follows the header as the page
/// scrolls and stretches when pulled down. Plain themed background until the
/// image is ready.
struct HeaderBackdropView: View {
    private enum Constants {
        /// Keeps the title and subtitle readable on bright art.
        static let scrimOpacity = 0.2
    }

    let backdrop: PlatformImage?
    let theme: CardTheme
    let headerGeometry: HeaderGeometry

    @State private var top: CGFloat = .zero

    var body: some View {
        // An overlay, so an image taller than the page can't stretch it: in a
        // card pager that left the bottom safe area without a background.
        theme.background.overlay(alignment: .top) {
            if let backdrop, let bottom = headerGeometry.bottom {
                let height = max(bottom - top + HeaderFadeMask.fadeLength, .zero)
                Color.clear
                    .frame(height: height)
                    .overlay {
                        Image(platformImage: backdrop)
                            .resizable()
                            .scaledToFill()
                    }
                    .overlay(theme.background.opacity(Constants.scrimOpacity))
                    .backdropGrain()
                    .clipped()
                    .mask { HeaderFadeMask(height: height) }
                    .transition(.opacity)
            }
        }
        .ignoresSafeArea()
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { top = $0 }
        .accessibilityHidden(true)
    }
}
