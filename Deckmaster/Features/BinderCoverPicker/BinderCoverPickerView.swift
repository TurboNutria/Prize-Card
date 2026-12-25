import SwiftUI

/// Chooses up to four of the binder's cards for its cover, in the order
/// tapped, with a preview above. Choosing none uses the first cards.
struct BinderCoverPickerView: View {
    private enum Constants {
        static let coverLimit = 4
        static let previewWidth: CGFloat = 120
        static let cellWidth: CGFloat = 90
        static let spacing: CGFloat = 20
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
    }

    let items: [BinderDetailViewData.Item]
    let onSave: ([String]) -> Void

    @State private var chosen: [String]
    @Environment(\.dismiss) private var dismiss
    @ScaledMetric(relativeTo: .body) private var cellWidth = Constants.cellWidth
    @ScaledMetric(relativeTo: .body) private var previewWidth = Constants.previewWidth

    init(items: [BinderDetailViewData.Item], chosen: [String], onSave: @escaping ([String]) -> Void) {
        self.items = items
        self.onSave = onSave
        _chosen = State(initialValue: chosen)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Constants.spacing) {
                    BinderCoverView(cardIDs: previewCardIDs)
                        .frame(width: previewWidth)
                        .accessibilityHidden(true)
                    Text(.binderCoverFooter)
                        .font(.footnote)
                        .foregroundStyle(.themeSecondaryText)
                        .multilineTextAlignment(.center)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: cellWidth), spacing: Constants.columnSpacing)], spacing: Constants.rowSpacing) {
                        ForEach(items) { item in
                            Button { toggle(item.id) } label: {
                                BinderCoverPickerCell(item: item, place: chosen.firstIndex(of: item.id).map { $0 + 1 })
                            }
                            .buttonStyle(.plain)
                            .disabled(!chosen.contains(item.id) && chosen.count >= Constants.coverLimit)
                        }
                    }
                }
                .padding()
            }
            .themeBackdrop(.quiet)
            .navigationTitle(.binderCoverTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton, role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonSaveButton, role: .confirm) {
                        onSave(chosen)
                        dismiss()
                    }
                }
            }
        }
        .sheetFrame()
    }

    private var previewCardIDs: [String] {
        chosen.isEmpty ? Array(items.prefix(Constants.coverLimit).map(\.id)) : chosen
    }

    private func toggle(_ cardID: String) {
        if let index = chosen.firstIndex(of: cardID) {
            chosen.remove(at: index)
        } else if chosen.count < Constants.coverLimit {
            chosen.append(cardID)
        }
    }
}
