import SwiftUI

/// A way to start, as a large row of glass: a filled symbol, a title and a line.
struct OnboardingFirstStepRow: View {
    private enum Constants {
        static let spacing: CGFloat = 14
        static let textSpacing: CGFloat = 2
        static let iconSide: CGFloat = 44
        static let iconCornerRadius: CGFloat = 12
        static let padding: CGFloat = 16
        static let cornerRadius: CGFloat = 18
        static let disabledOpacity = 0.5
    }

    let symbol: String
    let title: LocalizedStringResource
    let detail: LocalizedStringResource
    let action: () -> Void

    @ScaledMetric(relativeTo: .body) private var iconSide = Constants.iconSide
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: Constants.spacing) {
                Image(systemName: symbol)
                    .font(.title3)
                    .foregroundStyle(.themeOnAccent)
                    .frame(width: iconSide, height: iconSide)
                    .background(.themeFill, in: .rect(cornerRadius: Constants.iconCornerRadius, style: .continuous))
                VStack(alignment: .leading, spacing: Constants.textSpacing) {
                    Text(title)
                        .font(.headline)
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(.themeSecondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
            }
            .padding(Constants.padding)
            .glassPanel(.rect(cornerRadius: Constants.cornerRadius, style: .continuous), isInteractive: true)
            .contentShape(.rect(cornerRadius: Constants.cornerRadius))
            .opacity(isEnabled ? 1 : Constants.disabledOpacity)
        }
        .buttonStyle(.plain)
    }
}
