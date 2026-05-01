import SwiftUI

/// Forest — mossy greens with gentle multi-point sway, evoking light wind
/// through canopy. Low amplitude on every inner point at slightly different
/// frequencies so the motion never lines up.
public struct ForestTheme: DynamicTheme {
    public static let name: String = "forest"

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
                colors: meshColors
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
        let t = Float(time * 0.20)
        // Each inner point sways slightly, all out of sync
        let topMidX = 0.50 + 0.06 * sin(t * 0.7)
        let midLeftY = 0.50 + 0.05 * sin(t * 0.5)
        let centerX = 0.50 + 0.08 * cos(t * 0.4)
        let centerY = 0.50 + 0.06 * sin(t * 0.6 + 1.2)
        let midRightY = 0.50 + 0.05 * cos(t * 0.45 + 0.7)
        let botMidX = 0.50 - 0.06 * sin(t * 0.55)
        return [
            SIMD2(0.00, 0.00),     SIMD2(topMidX, 0.00), SIMD2(1.00, 0.00),
            SIMD2(0.00, midLeftY), SIMD2(centerX, centerY), SIMD2(1.00, midRightY),
            SIMD2(0.00, 1.00),     SIMD2(botMidX, 1.00), SIMD2(1.00, 1.00)
        ]
    }

    private var meshColors: [Color] {
        let p = Palette.forest.colors
        return [
            p[0], p[1], p[0],
            p[1], p[4], p[2],
            p[0], p[3], p[0]
        ]
    }
}
