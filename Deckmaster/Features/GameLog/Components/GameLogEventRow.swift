import SwiftUI

/// One line of the log, with its card beside it, the lines it caused below,
/// and any cards it revealed.
struct GameLogEventRow: View {
    private enum Constants {
        static let thumbnailWidth: CGFloat = 36
        static let spacing: CGFloat = 12
        static let detailSpacing: CGFloat = 4
        static let decisiveSymbol = "flag.checkered"
    }

    let event: LiveLogEvent
    let language: LiveLogLanguage
    let art: [String: LiveCardArt]

    @ScaledMetric(relativeTo: .body) private var thumbnailWidth = Constants.thumbnailWidth

    var body: some View {
        HStack(alignment: .top, spacing: Constants.spacing) {
            Group {
                if let card = event.action.featuredCard {
                    GameLogCardThumbnail(name: card, art: art[card])
                } else if event.isDecisive {
                    Image(systemName: Constants.decisiveSymbol)
                        .font(.title3)
                        .foregroundStyle(.tint)
                } else {
                    Color.clear
                }
            }
            .frame(width: thumbnailWidth)
            VStack(alignment: .leading, spacing: Constants.detailSpacing) {
                line(event)
                    .font(event.isRoutine ? .subheadline : .body)
                    .fontWeight(event.isDecisive ? .semibold : nil)
                    .foregroundStyle(event.isRoutine ? .themeSecondaryText : .themeText)
                items(event)
                ForEach(Array(event.details.enumerated()), id: \.offset) { _, detail in
                    line(detail)
                        .font(.subheadline)
                        .foregroundStyle(.themeSecondaryText)
                    items(detail)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private func line(_ event: LiveLogEvent) -> Text {
        if let title = event.title { return Text(title) }
        if case .other(let text) = event.action { return Text(language.readable(text)) }
        return Text(verbatim: "")
    }

    @ViewBuilder
    private func items(_ event: LiveLogEvent) -> some View {
        if !event.items.isEmpty {
            Text(event.action.listsCards ? event.items.formatted(.list(type: .and)) : event.items.joined(separator: TextSeparator.middleDot))
                .font(.footnote)
                .foregroundStyle(.themeSecondaryText)
        }
    }
}
