import SwiftUI

/// A card's art blurred into a wash behind a deck's name, under a scrim that
/// keeps the text readable. Plain surface colour until the art loads.
struct DeckBackdropView: View {
    private enum Constants {
        static let appearDuration = 0.3
    }

    let imageBaseURL: URL?

    @Environment(\.artwork) private var artwork
    @Environment(\.self) private var environment
    @State private var backdrop: PlatformImage?

    var body: some View {
        let surface = ThemeColor.themeSurface.resolve(in: environment)
        ZStack {
            Rectangle().fill(.themeSurface)
            if let backdrop {
                Image(platformImage: backdrop)
                    .resizable()
                    .scaledToFill()
                    .overlay {
                        LinearGradient(
                            stops: [
                                .init(color: surface.opacity(0.28), location: 0),
                                .init(color: surface.opacity(0.76), location: 0.24),
                                .init(color: surface.opacity(0.9), location: 1)
                            ],
                            startPoint: .leading, endPoint: .trailing
                        )
                    }
                    .backdropGrain()
                    .transition(.opacity)
            }
        }
        .clipped()
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(.white.opacity(0.09))
                .frame(width: 8)
                .overlay(alignment: .trailing) {
                    Rectangle().fill(.black.opacity(0.16)).frame(width: 1)
                }
        }
        .accessibilityHidden(true)
        .task(id: imageBaseURL) {
            backdrop = nil
            guard let imageBaseURL else { return }
            guard let blurred = await artwork.backdrop(of: imageBaseURL), !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: Constants.appearDuration)) {
                backdrop = blurred
            }
        }
    }
}
