import SwiftUI

/// A stamp for every tournament, newest first, each opening its tournament;
/// then the best finish, the count by kind and the cities, which open the map.
struct TrainerTournamentsSection: View {
    let stats: TrainerStats
    let hasVenues: Bool

    var body: some View {
        GlassSection(title: Text(.trainerTournamentsHeader(stats.stamps.count)).font(.sectionTitle).foregroundStyle(.themeInk), titleStyle: .primary) {
            TrainerStampStrip(stamps: stats.stamps)
            if stats.stamps.count > 1 {
                if let best = stats.bestFinish, let placing = best.placingText {
                    GlassNavigationRow(value: .tournament(id: best.id)) {
                        LabeledContent {
                            Text(verbatim: [placing, best.name].joined(separator: TextSeparator.middleDot))
                                .multilineTextAlignment(.trailing)
                        } label: {
                            Text(.trainerBestFinishLabel)
                        }
                    }
                }
                ForEach(stats.byCategory, id: \.category) { entry in
                    LabeledContent {
                        Text(entry.count, format: .number)
                            .monospacedDigit()
                    } label: {
                        Text(entry.category.title)
                    }
                }
            }
            if stats.cityCount > .zero {
                if hasVenues {
                    GlassNavigationRow(value: .venueMap) { cities }
                } else {
                    cities
                }
            }
        }
        .labeledContentStyle(RowLabeledContentStyle(valueStyle: .primary.opacity(0.78)))
    }

    private var cities: some View {
        LabeledContent {
            Text(stats.cityCount, format: .number)
                .monospacedDigit()
        } label: {
            Text(.trainerCitiesLabel)
        }
    }
}
