import SwiftUI

/// Matches the iPhone hasn't counted yet. They go on their own when it's in reach.
struct HomeUnsentRow: View {
    let count: Int

    var body: some View {
        Label {
            Text(.homeUnsentLabel(count))
        } icon: {
            Image(systemName: "arrow.up.circle")
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
    }
}
