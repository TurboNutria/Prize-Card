import SwiftData
import SwiftUI

/// "All sets", then the binders in the trainer's order. Drag a binder to move it;
/// long-press it to rename or delete it, as its page's menu does.
struct CollectionSidebarSection: View {
    private enum Constants {
        static let expandedKey = "sidebar.collection.expanded"
        static let allSetsSymbol = "square.grid.2x2"
        static let newBinderSymbol = "plus"
        static let renameSymbol = "pencil"
        static let deleteSymbol = "trash"
    }

    /// The binder a menu acted on, by value: a deleted model traps when read.
    private struct BinderTarget {
        let id: UUID
        let name: String
    }

    @Query(sort: [SortDescriptor(\Binder.sortOrder), SortDescriptor(\Binder.createdAt)]) private var binders: [Binder]
    @SceneStorage(Constants.expandedKey) private var isExpanded = true
    @State private var isCreating = false
    @State private var renaming: BinderTarget?
    @State private var deleting: BinderTarget?
    @State private var viewModel: BinderActionsViewModel
    @Environment(NavigationModel.self) private var navigation: NavigationModel?

    init(viewModel: BinderActionsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        // Captured now: closing the alert clears `renaming` around the time its button runs.
        let renameTarget = renaming
        SidebarSection(title: .sidebarCollectionHeader, isExpanded: $isExpanded) {
            NavigationLink(value: SidebarItem.allSets) {
                Label(.sidebarAllSetsLink, systemImage: Constants.allSetsSymbol)
            }
            ForEach(binders) { binder in
                BinderSidebarRow(binder: binder)
                    .tag(SidebarItem.binder(id: binder.uuid))
                    .contextMenu { menu(for: binder) }
                    // On the row, so its popover points at the binder, not the middle of the section.
                    .confirmationDialog(
                        Text(.binderDetailDeleteTitle),
                        isPresented: isDeleting(binder.uuid),
                        titleVisibility: .visible,
                        presenting: deleting
                    ) { target in
                        Button(.binderDetailDeleteButton, role: .destructive) { delete(target) }
                    } message: { _ in
                        Text(.binderDetailDeleteMessage)
                    }
            }
            .onMove(perform: move)
            Button(.sidebarNewBinderButton, systemImage: Constants.newBinderSymbol) { isCreating = true }
        }
        .binderNameAlert(.bindersNewTitle, confirmLabel: .bindersCreateButton, isPresented: $isCreating) { name in
            guard let binderID = viewModel.create(named: name) else { return }
            navigation?.show(.binder(id: binderID))
        }
        .binderNameAlert(
            .binderDetailRenameTitle,
            confirmLabel: .binderDetailRenameButton,
            isPresented: isPresented($renaming),
            initialName: renameTarget?.name ?? ""
        ) { name in
            guard let binderID = renameTarget?.id else { return }
            viewModel.rename(binderID, to: name)
        }
        .binderActionErrorAlert($viewModel.actionError)
    }

    @ViewBuilder
    private func menu(for binder: Binder) -> some View {
        let target = BinderTarget(id: binder.uuid, name: binder.name)
        Section {
            Button(.binderDetailRenameButton, systemImage: Constants.renameSymbol) { renaming = target }
        }
        Section {
            Button(.binderDetailDeleteButton, systemImage: Constants.deleteSymbol, role: .destructive) { deleting = target }
        }
    }

    private func delete(_ target: BinderTarget) {
        // A failed delete leaves the binder in the list, where it can be tried again.
        guard viewModel.delete(target.id) else { return }
        // Its page was open: the detail column goes back to the collection, as deleting from the page does.
        if navigation?.selection == .binder(id: target.id) {
            navigation?.show(.allSets)
        }
    }

    private func move(from offsets: IndexSet, to destination: Int) {
        var binderIDs = binders.map(\.uuid)
        binderIDs.move(fromOffsets: offsets, toOffset: destination)
        viewModel.reorder(binderIDs)
    }

    /// The delete question, open on the row of the binder it asks about.
    private func isDeleting(_ binderID: UUID) -> Binding<Bool> {
        Binding { deleting?.id == binderID } set: { if !$0 { deleting = nil } }
    }

    /// Open while a binder is chosen; closing it forgets the binder.
    private func isPresented(_ target: Binding<BinderTarget?>) -> Binding<Bool> {
        Binding { target.wrappedValue != nil } set: { if !$0 { target.wrappedValue = nil } }
    }
}
