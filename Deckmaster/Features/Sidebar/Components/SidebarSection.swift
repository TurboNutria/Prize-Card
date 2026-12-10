import SwiftUI

/// A titled group of sidebar rows. The title says what it lists. On the Mac
/// it folds, with the chevron that shows on hover; on iOS it doesn't.
struct SidebarSection<Content: View>: View {
    let title: LocalizedStringResource
    @Binding var isExpanded: Bool
    @ViewBuilder let content: Content

    var body: some View {
        #if os(macOS)
        Section(isExpanded: $isExpanded) {
            content
        } header: {
            Text(title)
        }
        #else
        Section {
            content
        } header: {
            Text(title)
                .font(.display(.title3))
                .foregroundStyle(.themeText)
                .textCase(nil)
                .accessibilityAddTraits(.isHeader)
        }
        #endif
    }
}
