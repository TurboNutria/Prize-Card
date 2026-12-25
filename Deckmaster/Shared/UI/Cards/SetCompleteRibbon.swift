import SwiftUI

/// Marks a set whose official cards are all owned: a seal and "Complete" in
/// the theme's highlight, its colour for what's done, on a faint capsule of it. The caller sets
/// the font, so it fits a tile or a header.
struct SetCompleteRibbon: View {
    private enum Constants {
        static let symbol = "checkmark.seal.fill"
        static let spacing: CGFloat = 3
        static let horizontalPadding: CGFloat = 6
        static let verticalPadding: CGFloat = 2
        static let backgroundOpacity = 0.18
    }

    var body: some View {
        HStack(spacing: Constants.spacing) {
            Image(systemName: Constants.symbol)
                .accessibilityHidden(true)
            Text(.commonSetCompleteBadge)
        }
        .bold()
        .lineLimit(1)
        .foregroundStyle(.themeHighlightInk)
        .padding(.horizontal, Constants.horizontalPadding)
        .padding(.vertical, Constants.verticalPadding)
        .background(.themeHighlight.opacity(Constants.backgroundOpacity), in: .capsule)
    }
}

#Preview {
    VStack {
        SetCompleteRibbon()
            .font(.caption2)
        SetCompleteRibbon()
            .font(.subheadline)
    }
    .padding()
}
