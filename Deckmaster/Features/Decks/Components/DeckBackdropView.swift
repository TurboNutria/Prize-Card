import SwiftUI

/// A card's art blurred into a wash over a deck's glass: strongest at the
/// leading edge, by the hero card, and faint under the text. Plain glass until
/// the art loads.
struct DeckBackdropView: View {
    private enum Constants {
        static let appearDuration = 0.3
        /// How much of the art shows, across the cell.
        static let wash: [Gradient.Stop] = [
            .init(color: .black.opacity(0.72), location: 0),
            .init(color: .black.opacity(0.3), location: 0.3),
            .init(color: .black.opacity(0.1), location: 1)
        ]
        static let edgeWidth: CGFloat = 8
        static let edgeLight = 0.09
        static let edgeShade = 0.16
    }

    let imageBaseURL: URL?

    @Environment(\.artwork) private var artwork
    @State private var backdrop: PlatformImage?

    var body: some View {
        Color.clear
            .overlay {
                if let backdrop {
                    Image(platformImage: backdrop)
                        .resizable()
                        .scaledToFill()
                        .backdropGrain()
                        .transition(.opacity)
                }
            }
            .clipped()
            .mask(LinearGradient(stops: Constants.wash, startPoint: .leading, endPoint: .trailing))
            .overlay(alignment: .leading) { edge }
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

    /// The fold down a deck box's side.
    private var edge: some View {
        Rectangle()
            .fill(.white.opacity(Constants.edgeLight))
            .frame(width: Constants.edgeWidth)
            .overlay(alignment: .trailing) {
                Rectangle().fill(.black.opacity(Constants.edgeShade)).frame(width: 1)
            }
    }
}
