import SwiftUI
import WidgetKit

/// Opens Prize Card from the watch face. It shows no data, by design: the
/// app keeps to having no widgets with live numbers.
struct LauncherComplication: Widget {
    private enum Constants {
        static let kind = "dev.aurasilos.Deckmaster.launcher"
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Constants.kind, provider: LauncherProvider()) { _ in
            LauncherComplicationView()
        }
        .configurationDisplayName(Text(verbatim: "Prize Card"))
        .description(Text(.complicationLauncherDescription))
        .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryInline])
    }
}
