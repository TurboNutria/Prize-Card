import SwiftUI

/// The cards side by side, one per screen. Only the one showing and its
/// neighbours exist, placed by hand: a lazy stack keeps old page widths after
/// a resize, and then loses track of which card is where.
struct CardPagerScrollView: View {
    private enum Constants {
        static let tiltResetDuration = 0.25
        static let settleAnimation = Animation.snappy(duration: 0.3)
    }

    let viewModel: CardPagerViewModel
    let sets: [CatalogSet]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    #if os(macOS)
    /// Only `.key` while no sheet covers the window.
    @Environment(\.controlActiveState) private var windowState
    #endif
    @State private var isPaging = false
    @State private var position = ScrollPosition()
    /// The page to open on, as a fraction of the way through.
    @State private var startAnchor: UnitPoint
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
        let lastIndex = max(viewModel.cardIDs.count - 1, 1)
        _startAnchor = State(initialValue: UnitPoint(x: CGFloat(viewModel.currentIndex) / CGFloat(lastIndex), y: 0))
    }

    var body: some View {
        // The pager runs edge to edge and hands each page the insets back, so
        // the pages scroll under the bars as they do on their own.
        GeometryReader { geometry in
            let insets = geometry.safeAreaInsets
            let pageSize = CGSize(
                width: geometry.size.width + insets.leading + insets.trailing,
                height: geometry.size.height + insets.top + insets.bottom
            )
            ScrollView(.horizontal) {
                ZStack(alignment: .topLeading) {
                    ForEach(viewModel.nearbyIndices, id: \.self) { index in
                        let cardID = viewModel.cardIDs[index]
                        CardDetailView(
                            viewModel: viewModel.page(for: cardID),
                            sets: sets,
                            isSettled: cardID == viewModel.settledID
                        )
                        .environment(\.allowsBackdropTilt, cardID == viewModel.settledID)
                        .safeAreaPadding(insets)
                        .frame(width: pageSize.width, height: pageSize.height)
                        .offset(x: CGFloat(index) * pageSize.width)
                        .transition(.identity)
                    }
                }
                .frame(width: CGFloat(viewModel.cardIDs.count) * pageSize.width, height: pageSize.height, alignment: .topLeading)
                #if os(macOS)
                .background {
                    TrackpadSwipeMonitor { forward in
                        forward ? viewModel.currentIndex < viewModel.cardIDs.count - 1 : viewModel.currentIndex > 0
                    } onSwipe: {
                        follow($0, pageWidth: pageSize.width)
                    }
                }
                #endif
            }
            #if os(macOS)
            .scrollTargetBehavior(SuspendablePaging(swipe: swipe))
            #else
            .scrollTargetBehavior(.paging)
            #endif
            .defaultScrollAnchor(startAnchor, for: .initialOffset)
            .scrollPosition($position)
            .scrollIndicators(.hidden)
            .scrollEdgeEffectStyle(.soft, for: .top)
            // The pages always reach under the title bar, which on its own
            // would keep the bar's band on even with nothing scrolled under it.
            .scrollEdgeEffectHidden(!viewModel.page(for: viewModel.currentID).isScrolled, for: .top)
            .onScrollPhaseChange { _, phase in
                let isPaging = phase == .interacting || phase == .decelerating || phase == .animating
                if isPaging != self.isPaging {
                    withAnimation(.smooth(duration: Constants.tiltResetDuration)) { self.isPaging = isPaging }
                }
                if phase == .interacting { viewModel.cancelStepping() }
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
            .onChange(of: viewModel.steppingIndex) { _, index in
                guard let index else { return }
                step(to: index, pageWidth: pageSize.width)
            }
            // Rotating, folding or resizing: the same card, at the new width.
            .onChange(of: pageSize.width) { _, width in
                position.scrollTo(x: CGFloat(viewModel.currentIndex) * width)
            }
            .environment(\.isCardPaging, isPaging)
            .focusedSceneValue(\.cardCommands, commands)
            .ignoresSafeArea()
        }
    }

    /// None under a sheet: its text fields need the arrow keys.
    private var commands: CardCommands? {
        #if os(macOS)
        guard windowState == .key else { return nil }
        #endif
        return CardCommands(
            hasPrevious: viewModel.currentIndex > 0,
            hasNext: viewModel.currentIndex < viewModel.cardIDs.count - 1,
            step: viewModel.step
        )
    }

    /// The arrow keys: the same slide a swipe ends with.
    private func step(to index: Int, pageWidth: CGFloat) {
        let offset = CGFloat(index) * pageWidth
        guard !reduceMotion else {
            position.scrollTo(x: offset)
            viewModel.settle()
            return
        }
        withAnimation(.smooth(duration: Constants.tiltResetDuration)) { isPaging = true }
        withAnimation(Constants.settleAnimation) { position.scrollTo(x: offset) }
    }

    #if os(macOS)
    private func follow(_ phase: TrackpadSwipeMonitor.Phase, pageWidth: CGFloat) {
        guard pageWidth > 0 else { return }
        switch phase {
        case .began:
            swipe.isFollowing = true
            viewModel.cancelStepping()
            swipe.startIndex = viewModel.currentIndex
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
                withAnimation(Constants.settleAnimation) { position.scrollTo(x: CGFloat(index) * pageWidth) }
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
