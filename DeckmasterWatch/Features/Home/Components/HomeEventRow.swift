import SwiftUI

/// "Cup Madrid" over "Testing · 3–1–0".
struct HomeEventRow: View {
    let event: WatchEvent

    var body: some View {
        VStack(alignment: .leading) {
            Text(event.name)
                .lineLimit(2)
            Text(.homeTestingEventLabel(event.record.recordText))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}
