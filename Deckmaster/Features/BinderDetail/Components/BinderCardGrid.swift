import SwiftUI

/// The binder's cards, at the chosen zoom. In the binder's own order, drag
/// one to move it (iOS 27 and later); its menu puts it on the cover or takes
/// it out of the binder.
struct BinderCardGrid: View {
    private enum Constants {
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
        static let addToCoverSymbol = "book.closed"
        static let removeFromCoverSymbol = "book.closed.fill"
        static let removeSymbol = "trash"
    }

    let items: [BinderDetailViewData.Item]
    /// False while sorted: the order isn't the binder's.
    let isReorderable: Bool
    let isCoverFull: Bool
    let onToggleCover: (String) -> Void
    let onRemove: (String) -> Void
    let onMove: ([String], String?) -> Void

    @AppStorage(CardGridZoom.storageKey) private var zoom = CardGridZoom.medium
    @ScaledMetric(relativeTo: .body) private var textScale = 1.0

    var body: some View {
        // Dragging to reorder needs iOS 27 or macOS 27; before that the order is fixed.
        if #available(iOS 27, macOS 27, *), isReorderable {
            grid { cells.reorderable() }
                .reorderContainer(for: BinderDetailViewData.Item.self) { difference in
                    switch difference.destination.position {
                    case .before(let id): onMove(difference.sources, id)
                    case .end: onMove(difference.sources, nil)
                    }
                }
        } else {
            grid { cells }
        }
    }

    private func grid(@ViewBuilder content: () -> some View) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: zoom.minimumWidth(scaledBy: textScale)), spacing: Constants.columnSpacing)], spacing: Constants.rowSpacing, content: content)
            .animation(Motion.layout, value: items.map(\.id))
    }

    private var cells: ForEach<[BinderDetailViewData.Item], BinderDetailViewData.Item.ID, some View> {
        ForEach(items) { item in
            NavigationLink(value: Route.card(id: item.id)) {
                BinderCardCell(item: item)
            }
            .buttonStyle(.plain)
            .routeZoomTarget(.card(id: item.id))
            .contextMenu {
                if item.isOnCover {
                    Button(.binderDetailRemoveFromCoverButton, systemImage: Constants.removeFromCoverSymbol) { onToggleCover(item.id) }
                } else {
                    Button(.binderDetailAddToCoverButton, systemImage: Constants.addToCoverSymbol) { onToggleCover(item.id) }
                        .disabled(isCoverFull)
                }
                Button(.binderDetailRemoveButton, systemImage: Constants.removeSymbol, role: .destructive) { onRemove(item.id) }
            }
        }
    }
}
