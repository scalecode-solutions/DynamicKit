import SwiftUI

/// Sunset — warm orange/magenta/purple palette with a slow vertical drift,
/// like a sun gradually descending past the horizon.
public struct SunsetTheme: DynamicTheme {
    public static let name: String = "sunset"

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
        let t = Float(time * 0.12)  // very slow — the sun isn't in a rush
        let centerY = 0.50 + 0.10 * sin(t)
        let centerX = 0.50 + 0.08 * cos(t * 0.6)
        // NOTE: edge midpoints must stay on their edges, otherwise the mesh
        // pulls inward and dark bands appear at the frame boundary.
        return [
            SIMD2(0.00, 0.00), SIMD2(0.50, 0.00),           SIMD2(1.00, 0.00),
            SIMD2(0.00, 0.50), SIMD2(centerX, centerY),     SIMD2(1.00, 0.50),
            SIMD2(0.00, 1.00), SIMD2(0.50, 1.00),           SIMD2(1.00, 1.00)
        ]
    }

    private var meshColors: [Color] {
        let p = Palette.sunset.colors
        return [
            p[3], p[2], p[3],
            p[1], p[0], p[1],
            p[4], p[3], p[4]
        ]
    }
}
