import SwiftUI

/// Sunset — warm orange/magenta/purple palette with a slow vertical drift,
/// like a sun gradually descending past the horizon.
///
/// Three shader layers stack on top of the base mesh gradient:
/// 1. **Grain** (`SunsetGrain.metal`, `colorEffect`) — subtle per-pixel
///    noise so downstream distortion has something visible to move.
/// 2. **Heat haze** (`HeatHaze.metal`, `distortionEffect`) — vertical and
///    horizontal wobble strongest at the bottom, tapering to nothing in
///    the upper half. Pushes the grain around making the haze visible.
/// 3. **Warm glow** (`SunsetGlow.metal`, `colorEffect`) — pulsing warm
///    light in the lower half, simulating heat radiating from the horizon.
public struct SunsetTheme: DynamicTheme {
    public static let name: String = "sunset"

    public let state: RenderState

    public init(state: RenderState) {
        self.state = state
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
                // 1. Add subtle grain so the haze has something to distort.
                .colorEffect(
                    ShaderLibrary.bundle(.module).sunsetGrain(
                        .float(grainIntensity)
                    )
                )
                // 2. Heat-haze distortion in the lower half.
                .distortionEffect(
                    ShaderLibrary.bundle(.module).heatHaze(
                        .float2(Float(size.width), Float(size.height)),
                        .float(shaderTime),
                        .float(hazeStrength)
                    ),
                    maxSampleOffset: CGSize(width: 30, height: 30)
                )
                // 3. Warm glow on top of the distorted result.
                .colorEffect(
                    ShaderLibrary.bundle(.module).sunsetGlow(
                        .float2(Float(size.width), Float(size.height)),
                        .float(shaderTime),
                        .float(glowIntensity)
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
        let t = Float(time * 0.12)
        let centerY = 0.50 + 0.10 * sin(t)
        let centerX = 0.50 + 0.08 * cos(t * 0.6)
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

    // MARK: - Shader parameters

    /// Static grain — only present when motion is enabled (otherwise the
    /// noise would still be visible while the haze is paused, which looks weird).
    private var grainIntensity: Float {
        switch state {
        case .playing:                  return 0.04
        case .paused, .staticFallback: return 0.0
        }
    }

    private var hazeStrength: Float {
        switch state {
        case .playing:                  return 4.0
        case .paused, .staticFallback: return 0.0
        }
    }

    private var glowIntensity: Float {
        switch state {
        case .playing:                  return 0.5
        case .paused, .staticFallback: return 0.0
        }
    }
}
