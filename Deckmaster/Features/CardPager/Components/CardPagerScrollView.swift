import SwiftUI

/// The cards side by side, one per screen. Only those near the one showing exist.
struct CardPagerScrollView: View {
    private enum Constants {
        static let tiltResetDuration = 0.25
    }

    let viewModel: CardPagerViewModel
    let sets: [CatalogSet]

    @State private var isPaging = false
    @State private var position: ScrollPosition

    init(viewModel: CardPagerViewModel, sets: [CatalogSet]) {
        self.viewModel = viewModel
        self.sets = sets
        _position = State(initialValue: ScrollPosition(id: viewModel.currentID))
    }

    var body: some View {
        // The pager runs edge to edge and hands each page the insets back, so
        // the pages scroll under the bars as they do on their own.
        GeometryReader { geometry in
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(viewModel.cardIDs, id: \.self) { cardID in
                        CardDetailView(
                            viewModel: viewModel.page(for: cardID),
                            sets: sets,
                            isSettled: cardID == viewModel.settledID
                        )
                        .safeAreaPadding(geometry.safeAreaInsets)
                        .containerRelativeFrame([.horizontal, .vertical])
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition($position)
            .scrollIndicators(.hidden)
            // The pages always reach under the title bar, which on its own
            // would keep the bar's band on even with nothing scrolled under it.
            .scrollEdgeEffectHidden(!viewModel.page(for: viewModel.currentID).isScrolled, for: .top)
            .onScrollPhaseChange { _, phase in
                let isPaging = phase == .interacting || phase == .decelerating || phase == .animating
                if isPaging != self.isPaging {
                    withAnimation(.smooth(duration: Constants.tiltResetDuration)) { self.isPaging = isPaging }
                }
                if phase == .idle { viewModel.settle() }
            }
            .onScrollGeometryChange(for: Int?.self) { geometry in
                let width = geometry.containerSize.width
                return width > 0 ? Int((geometry.contentOffset.x / width).rounded()) : nil
            } action: { _, index in
                // Only a swipe changes the card. Resizing moves the offset too.
                guard isPaging, let index, viewModel.cardIDs.indices.contains(index) else { return }
                viewModel.currentID = viewModel.cardIDs[index]
            }
            // Rotating, folding or resizing: the same card, at the new width.
            .onChange(of: geometry.size.width + geometry.safeAreaInsets.leading + geometry.safeAreaInsets.trailing) {
                position.scrollTo(id: viewModel.currentID)
            }
            .environment(\.isCardPaging, isPaging)
            .ignoresSafeArea(.container)
        }
    }
}

extension EnvironmentValues {
    /// Whether a swipe between cards is under way: the art lies flat meanwhile.
    @Entry var isCardPaging = false
}
