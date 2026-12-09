import SwiftUI
import WidgetKit

/// A pair of cards, the app's mark on the watch face; in the corner and
/// inline, with the app's name.
struct LauncherComplicationView: View {
    private enum Constants {
        static let symbol = "rectangle.portrait.on.rectangle.portrait.angled.fill"
        static let name = "Prize Card"
    }

    @Environment(\.widgetFamily) private var family

    var body: some View {
        content
            .containerBackground(for: .widget) {}
            .accessibilityLabel(Text(verbatim: Constants.name))
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .accessoryCorner:
            Image(systemName: Constants.symbol)
                .font(.title3)
                .widgetAccentable()
                .widgetLabel {
                    Text(verbatim: Constants.name)
                }
        case .accessoryInline:
            Label {
                Text(verbatim: Constants.name)
            } icon: {
                Image(systemName: Constants.symbol)
            }
        default:
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: Constants.symbol)
                    .font(.title3)
                    .widgetAccentable()
            }
        }
    }
}
