import SwiftUI

/// The All / Owned / Missing control while searching, drawn by the app
/// instead of `searchScopes`. The system scope bar spans the whole window,
/// so with the sidebar floating over the content (iPhone Duo unfolded) its
/// ends slid under the sidebar and the status pill. This one stays in the
/// column's safe area.
struct SearchScopePicker: View {
    @Binding var filter: OwnershipFilter
    @Environment(\.isSearching) private var isSearching

    var body: some View {
        if isSearching {
            Picker(.setDetailFilterPicker, selection: $filter) {
                ForEach(OwnershipFilter.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }
}
