import SwiftUI

/// A card's art blurred into a wash behind a deck's name, under a scrim that
/// keeps the text readable. Plain surface colour until the art loads.
struct DeckBackdropView: View {
    private enum Constants {
        static let scrimOpacity = 0.55
        static let appearDuration = 0.3
    }

    let imageBaseURL: URL?

    @Environment(\.artwork) private var artwork
    @State private var backdrop: PlatformImage?

    var body: some View {
        ZStack {
            Rectangle().fill(.themeSurface)
            if let backdrop {
                Image(platformImage: backdrop)
                    .resizable()
                    .scaledToFill()
                    .overlay(ThemeColor.themeSurface.opacity(Constants.scrimOpacity))
                    .backdropGrain()
                    .transition(.opacity)
            }
        }
        .accessibilityHidden(true)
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
