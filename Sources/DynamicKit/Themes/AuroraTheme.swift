import SwiftUI

/// Aurora — animated mesh gradient cycling through the aurora palette.
///
/// The center cell slowly cycles between teal, mint, magenta, and purple
/// (~60s per full cycle) so no single hue dominates. The middle column
/// cycles on a different phase to add subtle counter-motion. Top corners
/// are anchored to deep indigo (night sky) and bottom corners to mint
/// (the green base of a real aurora) for visual stability.
public struct AuroraTheme: DynamicTheme {
    public static let name: String = "aurora"

    public let state: RenderState

    public init(state: RenderState) {
        self.state = state
    }

    /// RGB stops for the aurora palette, used for time-based interpolation.
    /// Indices match `Palette.aurora.colors`:
    /// 0=indigo, 1=purple, 2=teal, 3=mint, 4=magenta.
    private static let stops: [(r: Double, g: Double, b: Double)] = [
        (0.10, 0.05, 0.30),
        (0.40, 0.10, 0.70),
        (0.05, 0.50, 0.65),
        (0.20, 0.80, 0.55),
        (0.75, 0.30, 0.85)
    ]

    public var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                let time = effectiveTime(context.date)
                // Wrap before casting to Float — float32 precision at ~789M
                // (seconds since 2001) freezes shader animation otherwise.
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
        case .playing:                  return 0.5
        case .paused, .staticFallback: return 0.0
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
        let t = time * 0.10  // slow — ~63s per full sine cycle

        // Center oscillates over palette indices [1, 4] (purple → teal → mint → magenta).
        // Reaches magenta only at the peak of the sine wave, so pink no longer dominates.
        let centerIndex = 1.0 + (sin(t) + 1) * 1.5             // 1.0 ... 4.0
        let center = blendedColor(at: centerIndex)

        // Middle column (top + bottom of the center column) cycles between teal and mint
        // on a phase offset so the side never matches the center.
        let columnIndex = 2.0 + (sin(t * 0.7 + .pi / 2) + 1) * 0.5  // 2.0 ... 3.0
        let column = blendedColor(at: columnIndex)

        // Side cells: also cycling but on yet another phase, between teal and purple.
        // Cooler tones balance the center when it reaches magenta.
        let sideIndex = 1.5 + (cos(t * 0.5) + 1) * 0.5         // 1.5 ... 2.5
        let side = blendedColor(at: sideIndex)

        let indigo = staticColor(at: 0)
        let mint = staticColor(at: 3)

        return [
            indigo,  column, indigo,
            side,    center, side,
            mint,    column, mint
        ]
    }

    /// Linearly interpolate between two adjacent palette stops by a fractional
    /// index. Wraps around at the array boundary.
    private func blendedColor(at index: Double) -> Color {
        let stops = Self.stops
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
        let s = Self.stops[index]
        return Color(red: s.r, green: s.g, blue: s.b)
    }
}
