import SwiftUI

/// The cards side by side, one per screen. Only those near the one showing exist.
struct CardPagerScrollView: View {
    private enum Constants {
        static let tiltResetDuration = 0.25
        static let settleAnimation = Animation.snappy(duration: 0.3)
    }

    let viewModel: CardPagerViewModel
    let sets: [CatalogSet]

    @State private var isPaging = false
    @State private var position: ScrollPosition
    #if os(macOS)
    /// The trackpad swipe under way. Written on every scroll frame, so it
    /// lives outside SwiftUI's observation.
    fileprivate final class Swipe {
        var isFollowing = false
        var offset: CGFloat = 0
        var startOffset: CGFloat = 0
        var startIndex = 0
    }

    @State private var swipe = Swipe()
    #endif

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
                #if os(macOS)
                .background {
                    TrackpadSwipeMonitor { forward in
                        forward ? currentIndex < viewModel.cardIDs.count - 1 : currentIndex > 0
                    } onSwipe: {
                        follow($0, pageWidth: geometry.size.width + geometry.safeAreaInsets.leading + geometry.safeAreaInsets.trailing)
                    }
                }
                #endif
            }
            #if os(macOS)
            .scrollTargetBehavior(SuspendablePaging(swipe: swipe))
            #else
            .scrollTargetBehavior(.paging)
            #endif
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
            #if os(macOS)
            .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.x } action: { [swipe] _, offset in
                swipe.offset = offset
            }
            #endif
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

    #if os(macOS)
    private var currentIndex: Int {
        viewModel.cardIDs.firstIndex(of: viewModel.currentID) ?? 0
    }

    private func follow(_ phase: TrackpadSwipeMonitor.Phase, pageWidth: CGFloat) {
        guard pageWidth > 0 else { return }
        switch phase {
        case .began:
            swipe.isFollowing = true
            swipe.startIndex = currentIndex
            swipe.startOffset = swipe.offset
            withAnimation(.smooth(duration: Constants.tiltResetDuration)) { isPaging = true }
        case .moved(let distance):
            let end = CGFloat(viewModel.cardIDs.count - 1) * pageWidth
            position.scrollTo(x: min(max(swipe.startOffset + distance, 0), end))
        case .ended(let distance, let velocity):
            swipe.isFollowing = false
            let index = viewModel.swipeTarget(from: swipe.startIndex, pages: distance / pageWidth, velocity: velocity)
            viewModel.currentID = viewModel.cardIDs[index]
            if abs(swipe.offset - CGFloat(index) * pageWidth) < 1 {
                // Already there: no animation will report coming to rest.
                isPaging = false
                viewModel.settle()
            } else {
                withAnimation(Constants.settleAnimation) { position.scrollTo(id: viewModel.currentID) }
            }
        }
    }
    #endif
}

#if os(macOS)
/// Paging, except while the pager follows a trackpad swipe: paging rounds
/// every position to a whole card, so the page would sit still under the fingers.
private struct SuspendablePaging: ScrollTargetBehavior {
    let swipe: CardPagerScrollView.Swipe

    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        guard !swipe.isFollowing else { return }
        PagingScrollTargetBehavior().updateTarget(&target, context: context)
    }
}
#endif

extension EnvironmentValues {
    /// Whether a swipe between cards is under way: the art lies flat meanwhile.
    @Entry var isCardPaging = false
}
