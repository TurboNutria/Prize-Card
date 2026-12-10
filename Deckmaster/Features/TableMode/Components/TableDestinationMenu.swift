import SwiftUI

/// Switches between the deck's testing session, its tournament and casual.
/// The button shows only the event's name; the menu says what each one does.
struct TableDestinationMenu: View {
    private enum Constants {
        static let symbol = "chevron.up.chevron.down"
    }

    let destinations: [QuickLogDestination]
    @Binding var selection: QuickLogDestination

    var body: some View {
        Menu {
            Picker(.tableModeDestinationLabel, selection: $selection) {
                ForEach(destinations, id: \.self) { destination in
                    Text(Self.title(of: destination)).tag(destination)
                }
            }
            .pickerStyle(.inline)
        } label: {
            Label {
                Text(shortTitle)
                    .lineLimit(1)
            } icon: {
                Image(systemName: Constants.symbol)
            }
            .labelStyle(.titleAndIcon)
        }
        .accessibilityLabel(Text(.tableModeDestinationLabel))
        .accessibilityValue(Text(Self.title(of: selection)))
    }

    private var shortTitle: String {
        switch selection {
        case .testing(let session): session.name
        case .tournament(let tournament): tournament.name
        case .casual: String(localized: .tableModeCasualOption)
        }
    }

    /// What each destination does: "League Cup, next round".
    static func title(of destination: QuickLogDestination) -> LocalizedStringResource {
        switch destination {
        case .testing(let session): .quickLogDestinationTestingOption(session.name)
        case .tournament(let tournament): .quickLogDestinationTournamentOption(tournament.name)
        case .casual: .tableModeCasualOption
        }
    }
}
