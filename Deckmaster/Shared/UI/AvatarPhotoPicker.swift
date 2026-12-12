import PhotosUI
import SwiftUI

/// The avatar with buttons to pick a photo or remove the avatar. Reused by Settings › Profile.
struct AvatarPhotoPicker: View {
    private enum Constants {
        static let avatarSide: CGFloat = 96
        static let spacing: CGFloat = 12
    }

    let avatar: TrainerAvatar
    let isProcessing: Bool
    var avatarSide: CGFloat = Constants.avatarSide
    let onPick: (Data?) async -> Void

    var body: some View {
        VStack(spacing: Constants.spacing) {
            TrainerAvatarView(avatar: avatar)
                .frame(width: avatarSide, height: avatarSide)
                .overlay {
                    if isProcessing { ProgressView() }
                }
                .accessibilityHidden(true)
            AvatarPhotoActions(avatar: avatar, onPick: onPick)
        }
        .frame(maxWidth: .infinity)
    }
}

struct AvatarPhotoActions: View {
    let avatar: TrainerAvatar
    var showsIcon = false
    let onPick: (Data?) async -> Void
    @State private var item: PhotosPickerItem?

    var body: some View {
        HStack(spacing: 20) {
            PhotosPicker(selection: $item, matching: .images) {
                let title: LocalizedStringResource = avatar.photo == nil ? .avatarPickerChoosePhotoButton : .avatarPickerChangePhotoButton
                if showsIcon {
                    Label(title, systemImage: "photo")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(.rect)
                } else {
                    Text(title)
                }
            }
            if avatar != .none {
                Button(.avatarPickerRemoveButton, role: .destructive) {
                    item = nil
                    Task { await onPick(nil) }
                }
            }
        }
        // Several buttons in one Form row would all fire on a tap.
        .buttonStyle(.borderless)
        .task(id: item) {
            guard let item else { return }
            let data = try? await item.loadTransferable(type: Data.self)
            await onPick(data)
        }
    }
}
