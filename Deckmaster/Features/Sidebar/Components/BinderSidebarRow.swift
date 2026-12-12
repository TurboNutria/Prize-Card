import SwiftUI

struct BinderSidebarRow: View {
    private enum Constants {
        static let coverWidth: CGFloat = 32
        static let textSpacing: CGFloat = 2
    }

    let binder: Binder

    @ScaledMetric(relativeTo: .body) private var coverWidth = Constants.coverWidth

    var body: some View {
        if binder.isAlive {
            content
        }
    }

    private var content: some View {
        // A Label, so the name lines up with "All sets" above it.
        Label {
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(binder.name)
                Text(.bindersCardCountLabel(binder.uniqueCardCount))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            BinderCoverView(cardIDs: binder.displayedCoverCardIDs, name: binder.name)
                .frame(width: coverWidth)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }
}
