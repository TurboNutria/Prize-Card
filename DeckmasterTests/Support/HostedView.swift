import SwiftUI
import Testing
import UIKit

/// A view in a window of the test app, at its top leading corner, for what
/// only happens on screen: its tasks, and its glass.
final class HostedView {
    private static let size = CGSize(width: 200, height: 200)

    private let window: UIWindow
    private let controller = UIHostingController(rootView: AnyView(EmptyView()))

    init(_ content: some View) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        window = UIWindow(windowScene: scene)
        window.frame = CGRect(origin: .zero, size: Self.size)
        window.rootViewController = controller
        controller.safeAreaRegions = []
        show(content)
        window.isHidden = false
    }

    /// Updates the view in place, as a change in its parent would.
    func show(_ content: some View) {
        controller.rootView = AnyView(content.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading))
        window.layoutIfNeeded()
    }

    /// What's drawn at a point: its red, green and blue.
    func color(at point: CGPoint) throws -> [UInt8] {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let screen = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        var pixel = [UInt8](repeating: .zero, count: 4)
        let context = try #require(CGContext(
            data: &pixel,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        // Core Graphics counts up from the bottom.
        let origin = CGPoint(x: -point.x, y: point.y + 1 - Self.size.height)
        try context.draw(#require(screen.cgImage), in: CGRect(origin: origin, size: Self.size))
        return Array(pixel.prefix(3))
    }

    /// Whether `color` is drawn at a point within a few seconds.
    func turns(_ color: [UInt8], at point: CGPoint) async throws -> Bool {
        for _ in 0..<50 {
            if try self.color(at: point) == color { return true }
            try await Task.sleep(for: .milliseconds(100))
        }
        return false
    }
}
