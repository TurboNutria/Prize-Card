import SwiftUI

/// "In progress" or "Finished", the name, and the date.
struct TestingSessionDetailHeaderView: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let inProgressSymbol = "clock"
        static let finishedSymbol = "checkmark.circle.fill"
    }

    let session: TestingSession

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            status
                .font(.subheadline.weight(.semibold))
            Text(session.name)
                .font(.display(.title, weight: .semibold))
            Text(session.date.formatted(.playDay))
                .font(.subheadline)
                .foregroundStyle(.themeSecondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPlate()
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var status: some View {
        if session.isFinished {
            Label {
                Text(.testingSessionFinishedLabel)
                    .foregroundStyle(.themeSecondaryText)
            } icon: {
                Image(systemName: Constants.finishedSymbol).symbolTone(.success)
            }
        } else {
            Label(.testingSessionInProgressLabel, systemImage: Constants.inProgressSymbol)
                .foregroundStyle(.themeInk)
        }
    }
}
