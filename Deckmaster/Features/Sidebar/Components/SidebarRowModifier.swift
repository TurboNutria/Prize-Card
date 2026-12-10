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
