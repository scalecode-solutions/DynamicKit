import SwiftUI

/// Sky — animated mesh gradient with horizontal cloud-like drift, plus
/// soft diagonal light shafts overlaid via `colorEffect` to simulate
/// sunlight cutting through clouds.
///
/// Three points (top-middle, center, bottom-middle) drift left-right at
/// different frequencies for the cloud-drift base, and the `SkyRays`
/// shader adds drifting beam-shaped highlights.
///
/// Adapts to `colorScheme` — uses a toned-down palette + reduced ray
/// intensity in dark mode.
public struct SkyTheme: DynamicTheme {
    public static let name: String = "sky"

    public let state: RenderState

    @Environment(\.colorScheme) private var colorScheme

    public init(state: RenderState) {
        self.state = state
    }

    private var palette: Palette {
        colorScheme == .dark ? .skyDark : .sky
    }

    public var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                let time = effectiveTime(context.date)
                let shaderTime = Float(time.truncatingRemainder(dividingBy: 1024))
                let size = proxy.size
                MeshGradient(
                    width: 3,
                    height: 3,
                    points: meshPoints(time: time),
                    colors: meshColors
                )
                .colorEffect(
                    ShaderLibrary.bundle(.module).skyRays(
                        .float2(Float(size.width), Float(size.height)),
                        .float(shaderTime),
                        .float(rayIntensity)
                    )
                )
            }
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
        let p = palette.colors
        return [
            p[0], p[1], p[0],
            p[3], p[1], p[3],
            p[2], p[4], p[2]
        ]
    }

    private var rayIntensity: Float {
        switch state {
        case .playing:
            return colorScheme == .dark ? 0.20 : 0.40
        case .paused, .staticFallback:
            return 0.0
        }
    }
}
