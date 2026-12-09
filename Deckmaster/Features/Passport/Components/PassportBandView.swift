import SwiftUI

/// The band across the top in the theme's colour: the passport's title,
/// the app's name and its icon.
struct PassportBandView: View {
    private enum Constants {
        static let brand = "Prize Card"
        static let horizontalPadding: CGFloat = 20
        static let verticalPadding: CGFloat = 14
        static let lineSpacing: CGFloat = 2
        static let titleTracking: CGFloat = 2
        static let brandTracking: CGFloat = 1.5
        static let logoSide: CGFloat = 32
        /// Close to the home screen's icon corners at this size.
        static let logoCornerRadius: CGFloat = 7
        static let brandOpacity = 0.8
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: Constants.lineSpacing) {
                Text(.passportBandTitle)
                    .font(.display(.headline, weight: .heavy))
                    .tracking(Constants.titleTracking)
                    .textCase(.uppercase)
                Text(verbatim: Constants.brand)
                    .font(.caption2.weight(.semibold))
                    .tracking(Constants.brandTracking)
                    .textCase(.uppercase)
                    .opacity(Constants.brandOpacity)
            }
            Spacer()
            Image(.appIconPreviewClassic)
                .resizable()
                .frame(width: Constants.logoSide, height: Constants.logoSide)
                .clipShape(.rect(cornerRadius: Constants.logoCornerRadius, style: .continuous))
        }
        .foregroundStyle(.themeOnAccent)
        .padding(.horizontal, Constants.horizontalPadding)
        .padding(.vertical, Constants.verticalPadding)
        .background(.themeAccent)
    }
}
