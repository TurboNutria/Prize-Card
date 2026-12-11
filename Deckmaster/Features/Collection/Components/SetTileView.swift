import SwiftUI

/// A set on the collection page. The top line reads like the bottom of a card:
/// the set's symbol and code, then how many of its cards you own, as "1/103".
/// The set's logo fills the field under the bar, with a "Complete" ribbon in
/// its corner once every official card is owned. Place it inside a
/// `GlassEffectContainer` with the other tiles.
struct SetTileView: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let codeSpacing: CGFloat = 4
        static let padding: CGFloat = 12
    }

    let set: CatalogSet
    let progress: SetProgress?

    var body: some View {
        let owned = progress?.ownedCards ?? .zero
        let fraction = progress?.fraction ?? .zero
        VStack(alignment: .leading, spacing: Constants.spacing) {
            HStack(spacing: Constants.codeSpacing) {
                SetSymbolView(symbolURL: set.symbolURL)
                if let code = set.ptcglCode {
                    Text(verbatim: code)
                }
                Spacer(minLength: Constants.spacing)
                Text(.collectionSetProgressNumber(owned, set.officialCardCount))
                    .rollingNumber(owned)
                    .accessibilityLabel(Text(.collectionSetProgressLabel(owned, set.officialCardCount)))
            }
            .font(.caption.monospaced())
            .foregroundStyle(.secondary)
            ProgressBarView(fraction: fraction)
            SetLogoView(setID: set.setID, name: set.name, logoURL: set.logoURL)
                .overlay(alignment: .bottomTrailing) {
                    if progress?.isComplete == true {
                        SetCompleteRibbon()
                            .font(.caption2)
                    }
                }
                .accessibilitySortPriority(1)
        }
        .padding(Constants.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(.regular.interactive(), in: .tileRect)
        .tintedBorder(.tileRect)
        .contentShape(.tileRect)
        .routeZoomAnchor(in: .tileRect)
        .accessibilityElement(children: .combine)
    }
}
