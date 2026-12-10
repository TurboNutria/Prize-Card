import SwiftUI

/// The passport as an image: a band with the title, the trainer's photo and
/// details, then what they chose to show (record, stamps, collection), and
/// the machine-readable lines at the foot. Drawn in the environment's theme.
/// Laid out without lazy stacks, which leave off-screen rows out of a render.
struct PassportCanvas: View {
    enum Constants {
        static let padding: CGFloat = 20
        static let spacing: CGFloat = 18
    }

    let content: PassportContent
    let images: [URL: PlatformImage]
    let options: PassportOptions
    var animatesStamps = false

    var body: some View {
        VStack(spacing: .zero) {
            PassportBandView()
            VStack(alignment: .leading, spacing: Constants.spacing) {
                PassportIdentityView(content: content, images: images, showsPlayerID: options.includesPlayerID)
                if options.includesRecord {
                    PassportRecordView(record: content.record, tournamentCount: content.tournamentCount)
                }
                if options.includesStamps {
                    PassportStampsView(
                        stamps: content.stamps,
                        moreCount: content.moreStampCount,
                        animatesFoil: animatesStamps
                    )
                }
                if options.includesCollection {
                    PassportCollectionView(collection: content.collection, deckCount: content.deckCount)
                }
            }
            .padding(Constants.padding)
            PassportMachineLinesView(lines: PassportMachineLines.lines(
                name: content.name,
                playerID: options.includesPlayerID ? content.playerID : nil,
                record: options.includesRecord ? content.record : nil,
                since: content.since
            ))
        }
        .background {
            ZStack {
                Rectangle().fill(.themeBackground)
                PassportPatternView()
            }
        }
    }
}
