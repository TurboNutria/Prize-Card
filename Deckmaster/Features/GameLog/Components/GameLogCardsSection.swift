import SwiftUI

/// Every card the opponent revealed, once each, in the order Live showed them.
struct GameLogCardsSection: View {
    private enum Constants {
        static let minimumWidth: CGFloat = 64
        static let spacing: CGFloat = 10
    }

    let names: [String]
    let art: [String: LiveCardArt]

    @ScaledMetric(relativeTo: .body) private var minimumWidth = Constants.minimumWidth

    var body: some View {
        GlassSection(title: Text(.gameLogOpponentCardsHeader), titleStyle: .secondary) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: minimumWidth), spacing: Constants.spacing)], spacing: Constants.spacing) {
                ForEach(names, id: \.self) { name in
                    VStack(spacing: 4) {
                        GameLogCardThumbnail(name: name, art: art[name])
                        Text(name)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(2, reservesSpace: true)
                            .multilineTextAlignment(.center)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(name)
                }
            }
        } footer: {
            Text(.gameLogOpponentCardsFooter)
        }
    }
}
