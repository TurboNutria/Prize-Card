#if os(iOS)
import SwiftUI

/// A large, tappable section title that folds its section, drawn the same on every iPhone and iPad width.
/// The Mac uses the system's header instead (see `SidebarSection`).
struct SidebarSectionHeader: View {
    private enum Constants {
        static let chevronSymbol = "chevron.down"
        static let collapsedRotation: Double = -90
    }

    let title: LocalizedStringResource
    @Binding var isExpanded: Bool

    var body: some View {
        Button {
            withAnimation { isExpanded.toggle() }
        } label: {
            HStack {
                Text(title)
                    .font(.display(.title3))
                    .foregroundStyle(.themeText)
                Spacer()
                Image(systemName: Constants.chevronSymbol)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .rotationEffect(.degrees(isExpanded ? .zero : Constants.collapsedRotation))
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .textCase(nil)
        .accessibilityAddTraits(.isHeader)
        .accessibilityValue(isExpanded ? Text(.sidebarSectionExpandedLabel) : Text(.sidebarSectionCollapsedLabel))
    }
}
#endif
