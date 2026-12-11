import SwiftUI

/// Fine film grain over a blurred or gradient wash, so it reads as a
/// surface rather than a flat smear and doesn't band when stretched.
struct BackdropGrainModifier: ViewModifier {
    private enum Constants {
        static let amount: Float = 0.035
    }

    @Environment(\.displayScale) private var displayScale

    func body(content: Content) -> some View {
        content.colorEffect(ShaderLibrary.backdropGrain(.float(displayScale), .float(Constants.amount)))
    }
}

extension View {
    func backdropGrain() -> some View {
        modifier(BackdropGrainModifier())
    }
}
