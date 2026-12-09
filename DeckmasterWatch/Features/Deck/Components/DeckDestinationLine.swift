import SwiftUI

/// Where the match goes: "Mirror practice", or "Cup Madrid · R4". A link to
/// change it when the deck has an event in progress, plain text otherwise.
/// Its record shows once a match is logged.
struct DeckDestinationLine: View {
    let viewModel: DeckViewModel

    var body: some View {
        if viewModel.destinations.count > 1 {
            NavigationLink {
                DeckDestinationList(viewModel: viewModel)
            } label: {
                line(showsChevron: true)
            }
            .buttonStyle(.plain)
        } else {
            line(showsChevron: false)
        }
    }

    private var symbol: String {
        switch viewModel.destination {
        case .casual: "rectangle.portrait.on.rectangle.portrait.fill"
        case .testing: "flask.fill"
        case .tournament: "trophy.fill"
        }
    }

    private func line(showsChevron: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: symbol)
                .foregroundStyle(.tint)
            if let event = viewModel.event(for: viewModel.destination) {
                Text(verbatim: event.name)
                    .lineLimit(1)
                if let round = event.nextRound {
                    Text(.deckRoundNumberLabel(round))
                        .monospacedDigit()
                        .layoutPriority(1)
                }
            } else {
                Text(.deckCasualOption)
            }
            if showsChevron {
                Image(systemName: "chevron.right")
                    .imageScale(.small)
            }
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(.rect)
    }
}
