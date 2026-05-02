import SwiftUI

/// Water — animated mesh gradient with two layered shader effects:
/// - **Distortion** (`Water.metal`): pixel-displacement ripple, subtle wobble.
/// - **Caustics** (`Caustics.metal`): additive moving light bands, simulating
///   sunlight refracting through water.
///
/// Plus the underlying mesh gradient itself oscillates vertically out of
/// phase between left and right edges for slow wave undulation.
///
/// Adapts to `colorScheme` — uses a toned-down palette + reduced shader
/// intensities in dark mode.
public struct WaterTheme: DynamicTheme {
    public static let name: String = "water"

    public let state: RenderState

    @Environment(\.colorScheme) private var colorScheme

    public init(state: RenderState) {
        self.state = state
    }

    private var palette: Palette {
        colorScheme == .dark ? .waterDark : .water
    }

    public var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                let time = effectiveTime(context.date)
                let shaderTime = Float(time.truncatingRemainder(dividingBy: 1024))
                let size = proxy.size
                baseMesh(time: time)
                    .distortionEffect(
                        ShaderLibrary.bundle(.module).water(
                            .float2(Float(size.width), Float(size.height)),
                            .float(shaderTime),
                            .float(distortionSpeed),
                            .float(distortionStrength),
                            .float(distortionFrequency)
                        ),
                        maxSampleOffset: CGSize(width: 50, height: 50)
                    )
                    .colorEffect(
                        ShaderLibrary.bundle(.module).waterCaustics(
                            .float2(Float(size.width), Float(size.height)),
                            .float(shaderTime),
                            .float(causticIntensity)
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

    private func baseMesh(time: TimeInterval) -> some View {
        let t = Float(time * 0.125)
        let leftY: Float = 0.50 + 0.14 * sin(t * 0.6)
        let rightY: Float = 0.50 + 0.14 * sin(t * 0.6 + .pi)
        let centerY: Float = 0.50 + 0.06 * cos(t * 0.9)
        let p = palette.colors
        return MeshGradient(
            width: 3,
            height: 3,
            points: [
                SIMD2(0.00, 0.00),  SIMD2(0.50, 0.00),  SIMD2(1.00, 0.00),
                SIMD2(0.00, leftY), SIMD2(0.50, centerY), SIMD2(1.00, rightY),
                SIMD2(0.00, 1.00),  SIMD2(0.50, 1.00),  SIMD2(1.00, 1.00)
            ],
            colors: [
                p[4], p[0], p[4],
                p[1], p[2], p[1],
                p[0], p[3], p[0]
            ]
        )
    }

    // MARK: - Shader parameters

    private var distortionSpeed: Float {
        switch state {
        case .playing:                  return 1.0
        case .paused, .staticFallback: return 0.0
        }
    }

    private var distortionStrength: Float {
        switch state {
        case .playing:
            return colorScheme == .dark ? 2.0 : 3.0
        case .paused, .staticFallback:
            return 0.0
        }
    }

    private let distortionFrequency: Float = 10.0

    private var causticIntensity: Float {
        switch state {
        case .playing:
            return colorScheme == .dark ? 0.6 : 1.0
        case .paused, .staticFallback:
            return 0.0
        }
    }
}
