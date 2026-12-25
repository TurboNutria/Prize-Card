import SwiftUI

struct ThemeRow: View {
    private enum Constants {
        static let swatchSide: CGFloat = 44
        static let selectedSymbol = "checkmark"
    }

    let theme: AppTheme
    let isSelected: Bool
    let onSelect: () -> Void

    @ScaledMetric(relativeTo: .body) private var swatchSide = Constants.swatchSide

    var body: some View {
        Button(action: onSelect) {
            HStack {
                ThemeSwatchView()
                    .frame(width: swatchSide, height: swatchSide)
                    .appTheme(theme)
                    .accessibilityHidden(true)
                Text(theme.name)
                Spacer()
                if isSelected {
                    Image(systemName: Constants.selectedSymbol)
                        .fontWeight(.semibold)
                        .foregroundStyle(.themeHighlight)
                }
            }
            .contentShape(.rect)
        }
        #if os(macOS)
        // A Mac form draws a bare Button as a bordered push button.
        .buttonStyle(.plain)
        #endif
        .tint(ThemeColor.themeText)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
