import SwiftUI

/// Sky — animated mesh gradient with horizontal cloud-like drift.
///
/// Three points (top-middle, center, bottom-middle) drift left-right at
/// different frequencies and amplitudes to evoke clouds moving across.
public struct SkyTheme: DynamicTheme {
    public static let name: String = "sky"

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
        let t = Float(time * 0.18)
        let topX = 0.5 + 0.12 * sin(t * 0.7)
        let midX = 0.5 - 0.18 * sin(t * 0.5)
        let botX = 0.5 + 0.10 * sin(t * 0.9)
        return [
            SIMD2(0.00, 0.00), SIMD2(topX, 0.00), SIMD2(1.00, 0.00),
            SIMD2(0.00, 0.50), SIMD2(midX, 0.50), SIMD2(1.00, 0.50),
            SIMD2(0.00, 1.00), SIMD2(botX, 1.00), SIMD2(1.00, 1.00)
        ]
    }

    private var meshColors: [Color] {
        let p = Palette.sky.colors
        return [
            p[0], p[1], p[0],
            p[3], p[1], p[3],
            p[2], p[4], p[2]
        ]
    }
}
