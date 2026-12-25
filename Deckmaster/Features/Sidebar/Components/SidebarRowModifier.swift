import SwiftUI

extension EnvironmentValues {
    /// The sidebar's selection, so each row can draw itself selected.
    @Entry var sidebarSelection: SidebarItem?
}

extension View {
    /// A sidebar row for `item`. On iOS it also draws the selection: the
    /// plain list the iOS sidebar uses has clear rows, which show none.
    func sidebarRow(_ item: SidebarItem) -> some View {
        modifier(SidebarRowModifier(item: item))
    }

    /// What a row says under or beside its name. On the Mac the system's own
    /// style follows the selection's colours; on iOS the theme's stays
    /// readable over the backdrop's.
    func sidebarCaption() -> some View {
        #if os(macOS)
        foregroundStyle(.secondary)
        #else
        foregroundStyle(.themeSecondaryText)
        #endif
    }
}

private struct SidebarRowModifier: ViewModifier {
    private enum Constants {
        static let cornerRadius: CGFloat = 12
        static let horizontalInset: CGFloat = 8
        static let selectedOpacity: Double = 0.2
    }

    let item: SidebarItem

    @Environment(\.sidebarSelection) private var selection

    func body(content: Content) -> some View {
        content
            #if os(macOS)
            .labelStyle(SidebarLabelStyle())
            #endif
            .tag(item)
            #if os(iOS)
            .listRowBackground(
                RoundedRectangle(cornerRadius: Constants.cornerRadius, style: .continuous)
                    .fill(.themeAccent.opacity(selection == item ? Constants.selectedOpacity : .zero))
                    .padding(.horizontal, Constants.horizontalInset)
            )
            .accessibilityAddTraits(selection == item ? .isSelected : [])
            #endif
    }
}

#if os(macOS)
private struct SidebarLabelStyle: LabelStyle {
    // The cards fanned behind a 32-point avatar extend about 8 points on each side.
    @ScaledMetric(relativeTo: .body) private var artworkWidth: CGFloat = 48

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.icon.frame(width: artworkWidth)
            configuration.title
        }
    }
}
#endif
