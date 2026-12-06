import SwiftUI

/// The deck as an image: its hero card and name, then every card by section
/// with its count, all in colour (the list is shared, not the collection),
/// signed with the app's name and icon. A tournament's or testing session's
/// image leads with its result instead, and can leave the list out. Drawn in the environment's theme.
/// Laid out without lazy stacks, which leave off-screen rows out of a render.
struct DeckImageCanvas: View {
    private enum Constants {
        static let padding: CGFloat = 20
        static let spacing: CGFloat = 18
        static let sectionSpacing: CGFloat = 8
        static let columns = 6
        static let gridSpacing: CGFloat = 6
        static let brand = "Prize Card"
        static let brandSpacing: CGFloat = 6
        static let logoSide: CGFloat = 24
        /// Close to the home screen's icon corners at this size.
        static let logoCornerRadius: CGFloat = 5.5
    }

    let content: DeckImageContent
    let images: [URL: PlatformImage]
    let includesRecord: Bool
    let includesList: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            let heroImage = image(for: content.heroImageBaseURL)
            if let event = content.event {
                DeckImageEventHeader(content: content, event: event, heroImage: heroImage)
            } else {
                DeckImageHeader(content: content, heroImage: heroImage, includesRecord: includesRecord)
            }
            ForEach(includesList ? content.sections : []) { section in
                VStack(alignment: .leading, spacing: Constants.sectionSpacing) {
                    Text(title(of: section))
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    // Fixed tile widths: a grid would hand a short last row's spare width around.
                    VStack(alignment: .leading, spacing: Constants.gridSpacing) {
                        ForEach(rows(of: section.cards), id: \.first?.id) { row in
                            HStack(alignment: .top, spacing: Constants.gridSpacing) {
                                ForEach(row) { card in
                                    DeckImageCardTile(card: card, image: image(for: card.imageBaseURL))
                                        .frame(width: tileWidth)
                                }
                            }
                        }
                    }
                }
            }
            HStack(spacing: Constants.brandSpacing) {
                Text(verbatim: Constants.brand)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Image(.appIconPreviewClassic)
                    .resizable()
                    .frame(width: Constants.logoSide, height: Constants.logoSide)
                    .clipShape(.rect(cornerRadius: Constants.logoCornerRadius, style: .continuous))
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(Constants.padding)
        .background(.themeBackground)
    }

    private var tileWidth: CGFloat {
        let columns = CGFloat(Constants.columns)
        return (DeckImageRenderer.Constants.width - Constants.padding * 2 - Constants.gridSpacing * (columns - 1)) / columns
    }

    private func image(for url: URL?) -> PlatformImage? {
        url.flatMap { images[$0] }
    }

    private func rows(of cards: [DeckImageContent.Card]) -> [[DeckImageContent.Card]] {
        stride(from: 0, to: cards.count, by: Constants.columns).map {
            Array(cards[$0..<min($0 + Constants.columns, cards.count)])
        }
    }

    private func title(of section: DeckImageContent.Section) -> LocalizedStringResource {
        switch section.category {
        case .pokemon: .deckDetailPokemonHeader(section.cardCount)
        case .trainer: .deckDetailTrainerHeader(section.cardCount)
        case .energy: .deckDetailEnergyHeader(section.cardCount)
        case nil: .deckDetailOtherHeader(section.cardCount)
        }
    }
}
