import SwiftUI

/// A short pulse behind the saved checkmark, keyed to the saved match.
struct TableSavedRipple: View {
    private static let duration: TimeInterval = 0.64

    let matchID: UUID
    let tint: Color
    let diameter: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startedAt: Date?

    var body: some View {
        Group {
            if let startedAt, !reduceMotion {
                TimelineView(.animation) { context in
                    let progress = min(max(context.date.timeIntervalSince(startedAt) / Self.duration, 0), 1)
                    Circle()
                        .fill(ShaderLibrary.tableSavedRipple(.boundingRect, .float(progress), .color(tint)))
                }
            }
        }
        .frame(width: diameter, height: diameter)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task(id: reduceMotion ? nil : matchID) {
            startedAt = nil
            guard !reduceMotion else { return }
            startedAt = .now
            do {
                try await Task.sleep(for: .seconds(Self.duration))
                startedAt = nil
            } catch {
                // A new confirmation or Reduce Motion can replace this task.
            }
        }
    }
}
