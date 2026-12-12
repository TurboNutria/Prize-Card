import SwiftUI

/// The trainer's placeholder: a person on a disc in the theme's colour.
struct TrainerAvatarSymbolView: View {
    private enum Constants {
        static let symbol = "person.fill"
        static let glyphFraction: CGFloat = 0.5
        static let glyphOffsetFraction: CGFloat = 0.04
    }

    @Environment(\.self) private var environment

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            DimensionalSurface(color: SymbolTone.theme.fillColor(in: environment), shape: Circle())
                .overlay {
                    Image(systemName: Constants.symbol)
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(SymbolTone.theme.glyphColor(in: environment))
                        .frame(width: side * Constants.glyphFraction, height: side * Constants.glyphFraction)
                        .offset(y: side * Constants.glyphOffsetFraction)
                }
                .frame(width: side, height: side)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
