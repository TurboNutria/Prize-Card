import SwiftUI

/// A thin completion bar, as used by set rows. It glides to a new value; with
/// `fillsOnAppear`, it also fills up from empty the first time it's shown.
struct ProgressBarView: View {
    let fraction: Double
    var fillsOnAppear = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isFilled = false

    var body: some View {
        ProgressView(value: isFilled || !fillsOnAppear ? fraction : .zero)
            .progressViewStyle(.linear)
            .animation(reduceMotion ? nil : Motion.reveal, value: fraction)
            .accessibilityValue(Text(fraction, format: .wholePercent))
            .onAppear {
                guard fillsOnAppear, !isFilled else { return }
                withAnimation(reduceMotion ? nil : Motion.reveal) { isFilled = true }
            }
    }
}
