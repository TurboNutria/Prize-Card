import SwiftUI

/// The avatar, name, Player ID and start date, centred at the top of the
/// page, with the way to edit them.
struct TrainerHeaderView: View {
    private enum Constants {
        static let avatarSide: CGFloat = 96
        static let spacing: CGFloat = 8
        static let buttonTopPadding: CGFloat = 4
    }

    let profile: TrainerProfile?

    @ScaledMetric(relativeTo: .largeTitle) private var avatarSide = Constants.avatarSide
    @Environment(\.dependencies) private var dependencies
    #if os(macOS)
    @Environment(\.openSettings) private var openSettings
    #else
    @State private var isEditing = false
    #endif

    var body: some View {
        VStack(spacing: Constants.spacing) {
            TrainerAvatarView(avatar: profile?.avatar ?? .none)
                .frame(width: avatarSide, height: avatarSide)
                .accessibilityHidden(true)
            Text(name)
                .font(.display(.title))
                .multilineTextAlignment(.center)
            Text(details)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .multilineTextAlignment(.center)
            Button(.trainerEditProfileButton) { edit() }
                .buttonStyle(.glass)
                .padding(.top, Constants.buttonTopPadding)
        }
        .frame(maxWidth: .infinity)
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
