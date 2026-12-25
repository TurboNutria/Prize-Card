import SwiftUI

/// A testing session being played: the row that opens it, and Log match below.
struct InProgressTestingRows: View {
    private enum Constants {
        static let addSymbol = "plus.circle"
    }

    let session: TestingSession
    let onLogMatch: () -> Void

    var body: some View {
        GlassNavigationRow(value: .testingSession(id: session.uuid)) {
            PlayLogRow(item: .testingSession(session))
        }
        Button(.logMatchTitle, systemImage: Constants.addSymbol, action: onLogMatch)
            .foregroundStyle(.themeInk)
    }
}
