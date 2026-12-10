import SwiftUI

/// The card's art, opening the full-screen viewer when tapped.
struct CardDetailArtView: View {
    private enum Constants {
        static let shadowOpacity = 0.25
        static let shadowRadius: CGFloat = 16
        static let shadowOffset: CGFloat = 8
    }

    let card: CatalogCard

    @State private var isShowingImage = false
    @Namespace private var imageTransition

    var body: some View {
        Group {
            if card.imageBaseURL != nil {
                Button {
                    isShowingImage = true
                } label: {
                    image
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(.cardDetailEnlargeImageButton))
            } else {
                // Not a disabled button: that would dim a basic Energy's token.
                image
                    .accessibilityHidden(true)
            }
        }
        .matchedTransitionSource(id: card.cardID, in: imageTransition)
        .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowOffset)
        .fullScreenCoverOrSheet(isPresented: $isShowingImage) {
            CardImageViewer(cardName: card.name, imageBaseURL: card.imageBaseURL)
                .zoomTransition(sourceID: card.cardID, in: imageTransition)
        }
    }

    private var image: some View {
        CardImageView(imageBaseURL: card.imageBaseURL, quality: .high, cardName: card.name)
    }
}
