import SwiftUI

/// The header, record and deck, the record by version, the matches with
/// Log match, notes, Finish and Delete; the toolbar shares the record as an image.
struct TestingSessionDetailContentView: View {
    private enum Constants {
        static let addSymbol = "plus.circle.fill"
        static let finishSymbol = "flag.checkered"
        static let deleteSymbol = "trash"
        static let shareSymbol = "square.and.arrow.up"
        static let headerPadding: CGFloat = 16
    }

    let session: TestingSession
    let viewModel: TestingSessionDetailViewModel

    @State private var sheet: TestingSessionDetailSheet?
    @State private var isConfirmingDelete = false
    @Environment(\.dependencies) private var dependencies
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let versions = session.versionRecords
        GlassPage {
            TestingSessionDetailHeaderView(session: session)
                .padding(.horizontal, Constants.headerPadding)
            GlassSection {
                LabeledContent {
                    Text(session.record.recordText).monospaced()
                } label: {
                    Text(.tournamentRecordLabel)
                }
                deckRow
            }
            if !versions.isEmpty {
                GlassSection(title: Text(.testingSessionByVersionHeader), titleStyle: .secondary) {
                    ForEach(versions) { version in
                        TestingVersionRow(version: version)
                    }
                } footer: {
                    Text(.testingSessionByVersionFooter)
                }
            }
            GlassSection(title: Text(.testingSessionMatchesHeader), titleStyle: .secondary) {
                ForEach(sortedMatches) { match in
                    GlassNavigationRow(value: .match(id: match.uuid)) {
                        MatchRow(match: match, title: match.opponentTitle, detail: detail(of: match))
                    }
                }
                Button(.logMatchTitle, systemImage: Constants.addSymbol) { sheet = .logMatch }
            }
            if !session.notes.isEmpty {
                GlassSection(title: Text(.matchDetailNotesHeader), titleStyle: .secondary) {
                    Text(session.notes)
                }
            }
            GlassSection {
                if !session.isFinished {
                    Button(.testingSessionFinishButton, systemImage: Constants.finishSymbol, action: viewModel.finish)
                }
                Button(.testingSessionDeleteButton, systemImage: Constants.deleteSymbol, role: .destructive) {
                    isConfirmingDelete = true
                }
                .foregroundStyle(.red)
            } footer: {
                if let actionError = viewModel.actionError {
                    Text(actionError).foregroundStyle(.red)
                }
            }
        }
        .labeledContentStyle(RowLabeledContentStyle())
        .navigationTitle(session.name)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(.deckImageTitle, systemImage: Constants.shareSymbol) { sheet = .shareImage }
            }
            ToolbarItem(placement: .primaryAction) {
                Button(.matchDetailEditButton) { sheet = .edit }
            }
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .logMatch:
                LogMatchView(viewModel: .new(dependencies: dependencies, testingSessionID: session.uuid))
            case .edit:
                TestingSessionEditorView(viewModel: .edit(session, dependencies: dependencies))
            case .shareImage:
                PlayShareView(session: session)
            }
        }
        .confirmationDialog(.testingSessionDeleteConfirmTitle, isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button(.matchDetailDeleteConfirmButton, role: .destructive) {
                if viewModel.delete() { dismiss() }
            }
        } message: {
            Text(.testingSessionDeleteConfirmMessage)
        }
    }

    @ViewBuilder
    private var deckRow: some View {
        if let deckID = session.deckID, !session.deckName.isEmpty {
            GlassNavigationRow(value: .deck(id: deckID)) {
                LabeledContent(.logMatchDeckLabel, value: session.deckName)
            }
        } else {
            LabeledContent(.logMatchDeckLabel, value: session.deckName)
        }
    }

    /// In the order they were played.
    private var sortedMatches: [Match] {
        (session.matches ?? []).sorted { ($0.date, $0.createdAt) < ($1.date, $1.createdAt) }
    }

    /// "v2 · 18:40".
    private func detail(of match: Match) -> String {
        let version = match.version.map { String(localized: .deckDetailVersionLabel($0.number)) }
            ?? String(localized: .testingSessionUnknownVersionLabel)
        return [version, match.date.formatted(date: .omitted, time: .shortened)].joined(separator: TextSeparator.middleDot)
    }
}
