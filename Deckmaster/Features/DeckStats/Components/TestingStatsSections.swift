import SwiftUI

/// The deck's testing, apart from its main stats: every session's record by
/// version, then each session with its own versions.
struct TestingStatsSections: View {
    /// Newest first.
    let sessions: [TestingSession]

    var body: some View {
        let versions = TestingStatsCalculator.versions(in: sessions.flatMap { $0.matches ?? [] }.map(\.summary))
        if !versions.isEmpty {
            GlassSection(title: Text(.deckStatsTestingHeader)) {
                ForEach(versions) { version in
                    TestingVersionRow(version: version)
                }
            } footer: {
                Text(.deckStatsTestingFooter)
            }
        }
        GlassSection(title: Text(.deckStatsTestingSessionsHeader)) {
            ForEach(sessions) { session in
                GlassNavigationRow(value: .testingSession(id: session.uuid)) {
                    TestingSessionRow(session: session, detail: session.versionsText ?? session.dateAndDeckText)
                }
            }
        }
    }
}
