import SwiftUI

/// The passport photo: the trainer's photo, the art of their avatar card
/// cut as `CardArtworkCrop` says, or the generic symbol.
struct PassportPhotoView: View {
    private enum Constants {
        static let cornerRadius: CGFloat = 10
        static let borderWidth: CGFloat = 1
        static let symbolPadding: CGFloat = 20
    }

    let photo: PassportContent.Photo
    let images: [URL: PlatformImage]

    var body: some View {
        GeometryReader { proxy in
            Group {
                switch photo {
                case .photo(let data):
                    if let image = PlatformImage(data: data) {
                        Image(platformImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        symbol
                    }
                case .card(let url):
                    if let image = url.flatMap({ images[$0] }) {
                        artwork(image, in: proxy.size)
                    } else {
                        symbol
                    }
                case .none:
                    symbol
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .background(.themeSurface)
        .clipShape(.rect(cornerRadius: Constants.cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Constants.cornerRadius, style: .continuous)
                .strokeBorder(.separator, lineWidth: Constants.borderWidth)
        }
    }

    private var symbol: some View {
        TrainerAvatarSymbolView()
            .padding(Constants.symbolPadding)
    }

    /// The card sized so its artwork square covers the frame, then moved up to it.
    private func artwork(_ image: PlatformImage, in size: CGSize) -> some View {
        let side = max(size.width, size.height)
        let cardWidth = side / CardArtworkCrop.sideFraction
        return Image(platformImage: image)
            .resizable()
            .frame(width: cardWidth, height: cardWidth / CardImageView.Constants.aspectRatio)
            .offset(y: cardWidth * CardArtworkCrop.centreOffsetFraction)
    }
}
