import SwiftUI

/// The card's art, opening the full-screen viewer when tapped.
struct CardDetailArtView: View {
    private enum Constants {
        static let shadowOpacity = 0.25
        static let shadowRadius: CGFloat = 16
        static let shadowOffset: CGFloat = 8
        static let spacing: CGFloat = 8
    }

    let card: CatalogCard
    let variants: [CardVariant]
    @Binding var selectedVariant: CardVariant?

    @State private var isShowingImage = false
    @Namespace private var imageTransition

    var body: some View {
        VStack(spacing: Constants.spacing) {
            art
                .matchedTransitionSource(id: card.cardID, in: imageTransition)
                .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowOffset)
            if card.imageBaseURL != nil, variants.count > 1, variants.contains(where: \.hasFoilEffect) {
                Picker(.cardDetailArtFinishPicker, selection: finishSelection) {
                    ForEach(variants, id: \.self) { variant in
                        Text(variant.displayName).tag(variant)
                    }
                }
                .pickerStyle(.menu)
            }
        }
        .fullScreenCoverOrSheet(isPresented: $isShowingImage) {
            CardImageViewer(cardName: card.name, imageBaseURL: card.imageBaseURL, variant: displayedVariant)
                .zoomTransition(sourceID: card.cardID, in: imageTransition)
        }
    }

    private var art: some View {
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
    }

    private var displayedVariant: CardVariant {
        if let selectedVariant, variants.contains(selectedVariant) {
            return selectedVariant
        }
        return variants.first ?? .normal
    }

    private var finishSelection: Binding<CardVariant> {
        Binding(get: { displayedVariant }, set: { selectedVariant = $0 })
    }

    private var image: some View {
        CardImageView(
            imageBaseURL: card.imageBaseURL,
            quality: .high,
            cardName: card.name,
            detailVariant: displayedVariant,
            allowsDetailTilt: !isShowingImage
        )
    }
}
