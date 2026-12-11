import SwiftData
import SwiftUI

/// The trainer's page: who they are, and everything they've played and
/// collected. Shares the passport; on iOS it also opens Settings. On a wide
/// page the header turns into a row and the sections take two columns.
struct TrainerView: View {
    private enum Constants {
        static let columnSpacing: CGFloat = 16
        static let sectionSpacing: CGFloat = 32
        static let maxContentWidth: CGFloat = 900
        static let wideMaxContentWidth: CGFloat = 1200
        static let passportSymbol = "person.text.rectangle"
        static let settingsSymbol = "gearshape"
    }

    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Query private var matches: [Match]
    @Query(sort: \Tournament.date, order: .reverse) private var tournaments: [Tournament]
    @Query private var decks: [Deck]
    @Query private var owned: [OwnedCard]
    @Query private var binders: [Binder]
    @Query private var sets: [CatalogSet]
    @State private var isShowingPassport = false
    @State private var isRecordScrolledPast = false
    @State private var headerGeometry = HeaderGeometry()
    @Environment(\.dependencies) private var dependencies
    #if os(iOS)
    @State private var isShowingSettings = false
    #endif

    var body: some View {
        let profile = profiles.first
        let data = TrainerViewData(
            profile: profile,
            matches: matches,
            tournaments: tournaments,
            decks: decks,
            owned: owned,
            binderCount: binders.count,
            sets: sets
        )
        WideLayoutReader { isWide in
            // The same page and sections either way: they move between one
            // column and two, and the scroll position and backdrop stay put.
            GlassPage(maxContentWidth: isWide ? Constants.wideMaxContentWidth : Constants.maxContentWidth) {
                header(profile, axis: isWide ? .horizontal : .vertical)
                SectionColumnsLayout(isSplit: isWide, spacing: Constants.sectionSpacing, columnSpacing: Constants.columnSpacing) {
                    TrainerPlaySection(stats: data.stats, signatureDeck: data.signatureDeck, isRecordScrolledPast: $isRecordScrolledPast)
                    tournamentsSection(data)
                        .sectionColumn(.trailing)
                    TrainerCollectionSection(collection: data.stats.collection, decks: data.stats.decks)
                        .sectionColumn(.trailing)
                }
            } backdrop: {
                backdrop(profile)
            }
        }
        .recordCapsule(isShown: isRecordScrolledPast && data.stats.record.total > .zero) {
            RecordCapsuleView(recordText: data.stats.record.recordText, recentResults: data.stats.recentResults)
        }
        .navigationTitle(.trainerRootTitle)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(.trainerPassportButton, systemImage: Constants.passportSymbol) {
                    isShowingPassport = true
                }
            }
            #if os(iOS)
            ToolbarItem(placement: .primaryAction) {
                Button(.sidebarSettingsButton, systemImage: Constants.settingsSymbol) {
                    isShowingSettings = true
                }
            }
            #endif
        }
        #if os(iOS)
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(viewModel: SettingsViewModel(dependencies: dependencies))
        }
        #endif
        .sheet(isPresented: $isShowingPassport) {
            PassportView(profile: profile, stats: data.stats, signatureDeck: data.signatureDeck)
        }
    }

    private func header(_ profile: TrainerProfile?, axis: Axis) -> some View {
        TrainerHeaderView(profile: profile, axis: axis)
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { [headerGeometry] in
                headerGeometry.bottom = $0
            }
    }

    private func backdrop(_ profile: TrainerProfile?) -> some View {
        TrainerBackdropView(avatar: profile?.avatar ?? .none, headerGeometry: headerGeometry)
    }

    @ViewBuilder
    private func tournamentsSection(_ data: TrainerViewData) -> some View {
        if !data.stats.stamps.isEmpty {
            TrainerTournamentsSection(stats: data.stats, hasVenues: data.hasVenues)
        }
    }
}
