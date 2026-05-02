import SwiftUI

/// Forest — mossy greens with gentle multi-point sway, plus a subtle
/// raindrop overlay rendered via `colorEffect`.
///
/// Two layers stack:
/// 1. **Mesh** — six points sway low-amplitude at desynchronized
///    frequencies for "wind through canopy" motion.
/// 2. **Rain** (`ForestRain.metal`) — falling raindrops as thin
///    vertical streaks with per-drop speed and opacity variation.
///    Cool blue-white tinted, additive over the green base.
///
/// Adapts to `colorScheme` — uses a toned-down palette + reduced rain
/// intensity in dark mode.
public struct ForestTheme: DynamicTheme {
    public static let name: String = "forest"

    public let state: RenderState

    @Environment(\.colorScheme) private var colorScheme

    public init(state: RenderState) {
        self.state = state
    }

    private var palette: Palette {
        colorScheme == .dark ? .forestDark : .forest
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
                    ShaderLibrary.bundle(.module).forestRain(
                        .float2(Float(size.width), Float(size.height)),
                        .float(shaderTime),
                        .float(rainIntensity)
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
        let t = Float(time * 0.20)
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
        let p = palette.colors
        return [
            p[0], p[1], p[0],
            p[1], p[4], p[2],
            p[0], p[3], p[0]
        ]
    }

    private var rainIntensity: Float {
        switch state {
        case .playing:
            return colorScheme == .dark ? 0.40 : 0.60
        case .paused, .staticFallback:
            return 0.0
        }
    }
}
