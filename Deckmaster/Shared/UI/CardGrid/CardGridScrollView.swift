import SwiftUI

extension EnvironmentValues {
    @Entry var cardGridZoom = CardGridZoom.medium
}

/// Only the preview follows the fingers. The columns and shared preference
/// change once, when the gesture finishes.
struct CardGridScrollView<Content: View>: View {
    @ViewBuilder let content: Content

    @AppStorage(CardGridZoom.storageKey) private var zoom = CardGridZoom.medium
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.returnCard) private var returnCard
    @GestureState private var location: CGPoint?
    @State private var preview = CardGridPinch()

    var body: some View {
        ScrollViewReader { proxy in
            grid
                .onChange(of: returnCard?.cardID) { _, cardID in
                    // Only as far as needed: a card already in view stays put.
                    if let cardID { proxy.scrollTo(cardID) }
                }
        }
    }

    private var grid: some View {
        ScrollView {
            content
                .environment(\.cardGridZoom, zoom)
                .modifier(CardGridPreview(preview: preview, location: location))
        }
        .keepsScrollPositionInBackground()
        // Let cards change rows without also moving the viewport. This
        // applies to both the toolbar and a pinch, only while zoom changes.
        .transaction(value: zoom) { transaction in
            transaction.scrollContentOffsetAdjustmentBehavior = .disabled
            transaction.animation = reduceMotion ? nil : Motion.layout
        }
        // Lazy grids refine their content height over several layout passes.
        .transaction { transaction in
            if location != nil || preview.isSettling {
                transaction.scrollContentOffsetAdjustmentBehavior = .disabled
            }
        }
        // A simultaneous gesture can also activate both links under the fingers.
        .highPriorityGesture(
            MagnifyGesture()
                .updating($location) { value, state, _ in
                    if state == nil { state = value.startLocation }
                }
                .onChanged { value in
                    guard !reduceMotion else { return }
                    var transaction = Transaction(animation: .interactiveSpring(response: 0.08, dampingFraction: 1))
                    transaction.isContinuous = true
                    withTransaction(transaction) {
                        preview.scale = zoom.previewScale(for: value.magnification)
                    }
                }
                .onEnded { value in
                    let target = zoom.nearest(to: value.magnification)
                    preview.settle(reduceMotion: reduceMotion) {
                        if zoom != target { zoom = target }
                    }
                }
        )
        .onChange(of: location) { _, point in
            // A cancelled gesture resets its location without calling onEnded.
            if point == nil, preview.scale != 1 {
                preview.settle(reduceMotion: reduceMotion)
            }
        }
        #if os(macOS)
        .sensoryFeedback(.levelChange, trigger: zoom)
        #else
        .sensoryFeedback(.selection, trigger: zoom)
        #endif
    }
}

/// Sample the scroll offset once and interpolate between gesture events
/// using only the scale and translation of the entire grid.
private struct CardGridPreview: ViewModifier {
    let preview: CardGridPinch
    let location: CGPoint?
    @State private var point = CGPoint.zero

    func body(content: Content) -> some View {
        let factor = preview.scale
        content
            .scaleEffect(factor, anchor: .topLeading)
            .offset(x: point.x * (1 - factor), y: point.y * (1 - factor))
            .background {
                if let location {
                    GeometryReader { geometry in
                        Color.clear.onAppear {
                            let origin = geometry.frame(in: .scrollView).origin
                            point = CGPoint(x: location.x - origin.x, y: location.y - origin.y)
                        }
                    }
                }
                #if os(iOS)
                CardGridRefreshRate(isActive: location != nil || preview.isSettling)
                    .frame(width: 1, height: 1)
                #endif
            }
    }
}
