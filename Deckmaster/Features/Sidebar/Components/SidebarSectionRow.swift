import SwiftUI

/// One of the sections at the top of the sidebar. Trainer shows the
/// trainer's avatar.
struct SidebarSectionRow: View {
    private enum Constants {
        static let iconSide: CGFloat = 28
    }

    let section: AppSection
    let avatar: TrainerAvatar

    @Environment(\.sidebarSelection) private var selection
    @Environment(\.self) private var environment
    @ScaledMetric(relativeTo: .body) private var iconSide = Constants.iconSide

    var body: some View {
        Label {
            Text(section.title)
        } icon: {
            if section == .trainer {
                TrainerAvatarView(avatar: avatar)
                    .frame(width: iconSide, height: iconSide)
                    .accessibilityHidden(true)
            } else {
                section.navigationImage(selected: selection == .section(section))
                    .symbolRenderingMode(.monochrome)
                    .font(.system(size: iconSide * 0.72, weight: .medium))
                    .foregroundStyle(section.tone.color(in: environment))
                    .frame(width: iconSide, height: iconSide)
                    .accessibilityHidden(true)
            }
        }
    }
}
