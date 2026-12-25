import SwiftUI

struct ProfileSettingsRow: View {
    private enum Constants {
        static let avatarSide: CGFloat = 52
        static let spacing: CGFloat = 12
        static let titleSpacing: CGFloat = 2
        static let verticalPadding: CGFloat = 4
    }

    let name: String
    let avatar: TrainerAvatar

    var body: some View {
        HStack(spacing: Constants.spacing) {
            TrainerAvatarView(avatar: avatar)
                .frame(width: Constants.avatarSide, height: Constants.avatarSide)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.titleSpacing) {
                Text(name.isEmpty ? String(localized: .commonDefaultTrainerNameLabel) : name)
                    .font(.headline)
                Text(.settingsProfileRowSubtitle)
                    .font(.subheadline)
                    .foregroundStyle(.themeSecondaryText)
            }
        }
        .padding(.vertical, Constants.verticalPadding)
    }
}
