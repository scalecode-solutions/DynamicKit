import SwiftUI

/// Aurora — animated mesh gradient cycling through the aurora palette.
///
/// The center cell slowly cycles between teal, mint, magenta, and purple
/// (~60s per full cycle) so no single hue dominates. The middle column
/// cycles on a different phase to add subtle counter-motion. Top corners
/// are anchored to deep indigo (night sky) and bottom corners to mint
/// (the green base of a real aurora) for visual stability.
///
/// Adapts to `colorScheme` — uses a toned-down palette + reduced shimmer
/// intensity in dark mode.
public struct AuroraTheme: DynamicTheme {
    public static let name: String = "aurora"

    public let state: RenderState

    @Environment(\.colorScheme) private var colorScheme

    public init(state: RenderState) {
        self.state = state
    }

    /// RGB stops mirroring `Palette.aurora` — used for time-based blending.
    private static let lightStops: [(r: Double, g: Double, b: Double)] = [
        (0.10, 0.05, 0.30),
        (0.40, 0.10, 0.70),
        (0.05, 0.50, 0.65),
        (0.20, 0.80, 0.55),
        (0.75, 0.30, 0.85)
    ]

    /// RGB stops mirroring `Palette.auroraDark` — for dark mode rendering.
    private static let darkStops: [(r: Double, g: Double, b: Double)] = [
        (0.07, 0.03, 0.20),
        (0.26, 0.07, 0.46),
        (0.03, 0.33, 0.42),
        (0.13, 0.52, 0.36),
        (0.49, 0.20, 0.55)
    ]

    private var activeStops: [(r: Double, g: Double, b: Double)] {
        colorScheme == .dark ? Self.darkStops : Self.lightStops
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
                    colors: meshColors(time: time)
                )
                .colorEffect(
                    ShaderLibrary.bundle(.module).auroraShimmer(
                        .float2(Float(size.width), Float(size.height)),
                        .float(shaderTime),
                        .float(shimmerIntensity)
                    )
                )
            }
        }
        .ignoresSafeArea()
    }

    private var shimmerIntensity: Float {
        switch state {
        case .playing:
            return colorScheme == .dark ? 0.30 : 0.50
        case .paused, .staticFallback:
            return 0.0
        }
    }

    private func effectiveTime(_ date: Date) -> TimeInterval {
        switch state {
        case .playing:           return date.timeIntervalSinceReferenceDate
        case .paused, .staticFallback: return 0
        }
    }

    private func meshPoints(time: TimeInterval) -> [SIMD2<Float>] {
        let t = Float(time * 0.20)
        let dx: Float = 0.18 * sin(t)
        let dy: Float = 0.14 * cos(t * 1.3)
        return [
            SIMD2(0.00, 0.00), SIMD2(0.50, 0.00), SIMD2(1.00, 0.00),
            SIMD2(0.00, 0.50), SIMD2(0.50 + dx, 0.50 + dy), SIMD2(1.00, 0.50),
            SIMD2(0.00, 1.00), SIMD2(0.50, 1.00), SIMD2(1.00, 1.00)
        ]
    }

    /// 9 colors for the 3×3 mesh. The center cycles through the bright
    /// palette stops; the middle column cycles on an offset phase; corners
    /// are anchored to provide visual stability.
    private func meshColors(time: TimeInterval) -> [Color] {
        let t = time * 0.10

        let centerIndex = 1.0 + (sin(t) + 1) * 1.5
        let center = blendedColor(at: centerIndex)

        let columnIndex = 2.0 + (sin(t * 0.7 + .pi / 2) + 1) * 0.5
        let column = blendedColor(at: columnIndex)

        let sideIndex = 1.5 + (cos(t * 0.5) + 1) * 0.5
        let side = blendedColor(at: sideIndex)

        let indigo = staticColor(at: 0)
        let mint = staticColor(at: 3)

        return [
            indigo,  column, indigo,
            side,    center, side,
            mint,    column, mint
        ]
    }

    private func blendedColor(at index: Double) -> Color {
        let stops = activeStops
        let i = Int(index.rounded(.down)) % stops.count
        let frac = index - index.rounded(.down)
        let a = stops[i]
        let b = stops[(i + 1) % stops.count]
        return Color(
            red:   a.r + (b.r - a.r) * frac,
            green: a.g + (b.g - a.g) * frac,
            blue:  a.b + (b.b - a.b) * frac
        )
    }

    private func staticColor(at index: Int) -> Color {
        let s = activeStops[index]
        return Color(red: s.r, green: s.g, blue: s.b)
    }
}
