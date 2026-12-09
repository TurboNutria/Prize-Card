import SwiftUI

/// The photo beside the trainer's name, Player ID, start date and signature deck.
struct PassportIdentityView: View {
    private enum Constants {
        static let photoWidth: CGFloat = 104
        static let photoHeight: CGFloat = 132
        static let spacing: CGFloat = 16
        static let fieldSpacing: CGFloat = 8
        static let deckArtWidth: CGFloat = 18
        static let deckArtCornerRadius: CGFloat = 2
        static let deckSpacing: CGFloat = 6
    }

    let content: PassportContent
    let images: [URL: PlatformImage]
    let showsPlayerID: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Constants.spacing) {
            PassportPhotoView(photo: content.photo, images: images)
                .frame(width: Constants.photoWidth, height: Constants.photoHeight)
            VStack(alignment: .leading, spacing: Constants.fieldSpacing) {
                PassportFieldView(label: .passportNameField) {
                    Text(content.name)
                }
                if showsPlayerID, let playerID = content.playerID {
                    PassportFieldView(label: .passportPlayerIdField) {
                        Text(verbatim: playerID).monospaced()
                    }
                }
                if let since = content.since {
                    PassportFieldView(label: .passportSinceField) {
                        Text(since, format: .dateTime.day().month(.abbreviated).year())
                            .textCase(.uppercase)
                    }
                }
                if let deckName = content.signatureDeckName {
                    PassportFieldView(label: .passportSignatureDeckField) {
                        HStack(spacing: Constants.deckSpacing) {
                            if let image = content.signatureHeroImageBaseURL.flatMap({ images[$0] }) {
                                Image(platformImage: image)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: Constants.deckArtWidth)
                                    .clipShape(.rect(cornerRadius: Constants.deckArtCornerRadius))
                            }
                            Text(deckName)
                        }
                    }
                }
            }
        }
    }
}
