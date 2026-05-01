import SwiftUI

/// Embers — warm reds/oranges with a slow breathing pulse, like a fire
/// catching light and dimming in a steady rhythm (~7s period).
///
/// The breathing effect is achieved by **modulating the center color's
/// brightness**, not by moving mesh points. Edge midpoints in a
/// `MeshGradient` must stay on their respective edges; moving them inward
/// pulls the gradient away from the frame and leaves dark bands visible.
public struct EmbersTheme: DynamicTheme {
    public static let name: String = "embers"

    public let state: RenderState

    public init(state: RenderState) {
        self.state = state
    }

    public var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            let time = effectiveTime(context.date)
            MeshGradient(
                width: 3,
                height: 3,
                points: meshPoints(time: time),
                colors: meshColors(time: time)
            )
        }
        .ignoresSafeArea()
    }

    private func effectiveTime(_ date: Date) -> TimeInterval {
        switch state {
        case .playing:           return date.timeIntervalSinceReferenceDate
        case .paused, .staticFallback: return 0
        }
    }

    private func meshPoints(time: TimeInterval) -> [SIMD2<Float>] {
        let t = Float(time * 0.90)
        // Only the center wobbles. Edges and corners stay pinned.
        let cx: Float = 0.50 + 0.06 * cos(t * 1.3)
        let cy: Float = 0.50 + 0.06 * sin(t * 1.1)
        return [
            SIMD2(0.00, 0.00), SIMD2(0.50, 0.00), SIMD2(1.00, 0.00),
            SIMD2(0.00, 0.50), SIMD2(cx, cy),     SIMD2(1.00, 0.50),
            SIMD2(0.00, 1.00), SIMD2(0.50, 1.00), SIMD2(1.00, 1.00)
        ]
    }

    private func meshColors(time: TimeInterval) -> [Color] {
        let t = time * 0.90
        let breath = 0.5 * (1 + sin(t))  // 0...1, ~7s period

        // Center pulses between deep red (dim) and bright yellow-orange (hot).
        // RGB values come from the embers palette stops.
        let centerColor = Color(
            red:   0.75 + 0.25 * breath,
            green: 0.15 + 0.50 * breath,
            blue:  0.05 + 0.15 * breath
        )

        let p = Palette.embers.colors
        return [
            p[3], p[1], p[3],
            p[1], centerColor, p[1],
            p[4], p[3], p[4]
        ]
    }
}
