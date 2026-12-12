import SwiftUI

/// One of the sections at the top of the sidebar. Trainer shows the
/// trainer's avatar.
struct SidebarSectionRow: View {
    private enum Constants {
        static let avatarSide: CGFloat = 28
    }

    let section: AppSection
    let avatar: TrainerAvatar

    @ScaledMetric(relativeTo: .body) private var avatarSide = Constants.avatarSide

    var body: some View {
        Label {
            Text(section.title)
        } icon: {
            if section == .trainer {
                TrainerAvatarView(avatar: avatar)
                    .frame(width: avatarSide, height: avatarSide)
                    .accessibilityHidden(true)
            } else {
                SymbolTileView(symbol: section.symbol, tone: section.tone, appearance: .navigation)
            }
        }
    }
}
