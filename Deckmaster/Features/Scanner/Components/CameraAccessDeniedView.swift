// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftUI
import UIKit

struct CameraAccessDeniedView: View {
    private enum Constants {
        static let symbol = "camera.slash"
    }

    @Environment(\.openURL) private var openURL

    var body: some View {
        ContentUnavailableView {
            EmptyStateLabel(.scannerCameraDeniedTitle, symbol: Constants.symbol, tone: .warning)
        } description: {
            Text(.scannerCameraDeniedDescription)
                .foregroundStyle(.themeSecondaryText)
        } actions: {
            Button(.scannerOpenSettingsButton) {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            }
            .themedProminentButtonStyle()
        }
    }
}
#endif
