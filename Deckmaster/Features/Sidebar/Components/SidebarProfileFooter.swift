#if os(macOS)
import SwiftUI

/// The trainer at the foot of the Mac sidebar; opens the trainer page, and
/// Settings from its context menu.
struct SidebarProfileFooter: View {
    private enum Constants {
        static let avatarSide: CGFloat = 28
        static let spacing: CGFloat = 8
        /// Lines the avatar up with the rows' icons above it.
        static let horizontalPadding: CGFloat = 20
        static let verticalPadding: CGFloat = 12
        static let rowPadding: CGFloat = 6
        static let cornerRadius: CGFloat = 8
    }

    let name: String
    let avatar: TrainerAvatar
    let isSelected: Bool
    let onSelect: () -> Void

    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: Constants.spacing) {
                TrainerAvatarView(avatar: avatar)
                    .frame(width: Constants.avatarSide, height: Constants.avatarSide)
                    .accessibilityHidden(true)
                Text(name)
                    .lineLimit(1)
                Spacer(minLength: .zero)
            }
            .padding(Constants.rowPadding)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: Constants.cornerRadius, style: .continuous)
                        .fill(.selection)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Constants.horizontalPadding - Constants.rowPadding)
        .padding(.vertical, Constants.verticalPadding - Constants.rowPadding)
        .accessibilityHint(Text(.sidebarTrainerButton))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .contextMenu {
            Button(.sidebarSettingsButton) { openSettings() }
        }
    }
}
#endif
