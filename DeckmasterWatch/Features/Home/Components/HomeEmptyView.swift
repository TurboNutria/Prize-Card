import SwiftUI

/// Before the iPhone has sent anything, or when it has no decks.
struct HomeEmptyView: View {
    let message: LocalizedStringResource

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Image(systemName: "iphone")
                    .font(.title2)
                    .foregroundStyle(.tint)
                Text(.homeEmptyTitle)
                    .font(.headline)
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
        }
    }
}
