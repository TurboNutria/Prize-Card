import SwiftUI

/// The avatar, name, Player ID and start date, with the way to edit them, on
/// glass: centred at the top of the page with the avatar rising over the
/// edge, or in one row across a wide one.
struct TrainerHeaderView: View {
    private enum Constants {
        static let avatarSide: CGFloat = 96
        static let spacing: CGFloat = 8
        static let buttonTopPadding: CGFloat = 4
        static let rowSpacing: CGFloat = 16
        /// How much of the avatar rises over the glass.
        static let avatarOverhang = 0.6
    }

    let profile: TrainerProfile?
    var axis: Axis = .vertical

    @ScaledMetric(relativeTo: .largeTitle) private var avatarSide = Constants.avatarSide
    @Environment(\.dependencies) private var dependencies
    #if os(macOS)
    @Environment(\.openSettings) private var openSettings
    #else
    @State private var isEditing = false
    #endif

    var body: some View {
        TrainerHeaderLayout(axis: axis, spacing: Constants.spacing, rowSpacing: Constants.rowSpacing, buttonTopPadding: Constants.buttonTopPadding) {
            avatar
            nameText
            detailsText
            editButton
        }
        .multilineTextAlignment(axis == .vertical ? .center : .leading)
        .glassPlate(overhang: axis == .vertical ? avatarSide * Constants.avatarOverhang : .zero)
        #if os(iOS)
        .sheet(isPresented: $isEditing) {
            NavigationStack {
                ProfileView(viewModel: ProfileViewModel(dependencies: dependencies, profile: profile))
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(.commonDoneButton) { isEditing = false }
                        }
                    }
            }
        }
        #endif
    }

    private var avatar: some View {
        TrainerAvatarView(avatar: profile?.avatar ?? .none)
            .frame(width: avatarSide, height: avatarSide)
            .lightSweep()
            .accessibilityHidden(true)
    }

    private var nameText: some View {
        Text(name)
            .font(.display(.title))
    }

    private var detailsText: some View {
        Text(details)
            .font(.subheadline)
            .foregroundStyle(.themeSecondaryText)
            .monospacedDigit()
    }

    private var editButton: some View {
        Button(.trainerEditProfileButton) { edit() }
            .insetButtonStyle()
    }

    private var name: String {
        let name = profile?.name ?? ""
        return name.isEmpty ? String(localized: .commonDefaultTrainerNameLabel) : name
    }

    /// "Player ID 2847193 · Trainer since Aug 2026".
    private var details: String {
        var parts: [String] = []
        if let playerID = profile?.playerID {
            parts.append(String(localized: .trainerPlayerIdLabel(playerID)))
        }
        if let createdAt = profile?.createdAt {
            parts.append(String(localized: .trainerSinceLabel(createdAt.formatted(.dateTime.month(.abbreviated).year()))))
        }
        return parts.joined(separator: TextSeparator.middleDot)
    }

    private func edit() {
        #if os(macOS)
        openSettings()
        #else
        isEditing = true
        #endif
    }
}
