import SwiftUI

struct OnboardingDeviceNoteView: View {
    private enum Constants {
        static let padding: CGFloat = 12
        static let cornerRadius: CGFloat = 14
    }

    let note: OnboardingDeviceNote

    var body: some View {
        Label {
            Text(note.text)
        } icon: {
            Image(systemName: note.symbol)
                .symbolTone(.play)
        }
        .font(.subheadline)
        .padding(Constants.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.fill.quaternary, in: .rect(cornerRadius: Constants.cornerRadius, style: .continuous))
    }
}
