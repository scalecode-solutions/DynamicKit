import SwiftUI

/// Embers — warm reds/oranges with a slow breathing pulse plus floating
/// ember particles rising from the fire zone.
///
/// Two layers stack on top of the breathing mesh gradient:
/// 1. **Mesh** — center color cycles between deep red (dim breath) and
///    bright yellow-orange (hot breath) over a ~7s period; center point
///    wobbles slightly. Edge midpoints stay locked to their edges.
/// 2. **Ember particles** (`EmberParticles.metal`, `colorEffect`) —
///    GPU-rendered embers rising from the fire zone toward the top of
///    the frame, fading from hot orange to deeper red over their life.
///
/// Adapts to `colorScheme` — uses a toned-down palette + reduced particle
/// intensity + dimmer breathing center range in dark mode.
public struct EmbersTheme: DynamicTheme {
    public static let name: String = "embers"

    public let state: RenderState

    @Environment(\.colorScheme) private var colorScheme

    public init(state: RenderState) {
        self.state = state
    }

    private var palette: Palette {
        colorScheme == .dark ? .embersDark : .embers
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
                    ShaderLibrary.bundle(.module).emberParticles(
                        .float2(Float(size.width), Float(size.height)),
                        .float(shaderTime),
                        .float(particleIntensity)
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
        let t = Float(time * 0.90)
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
        let breath = 0.5 * (1 + sin(t))

        let p = palette.colors
        return [
            p[3], p[1], p[3],
            p[1], breathingCenter(breath: breath), p[1],
            p[4], p[3], p[4]
        ]
    }

    /// Center color that breathes between deep red (dim) and yellow-orange (hot).
    /// Range matches palette stops 1 (dim) and 2 (hot) for the active mode.
    private func breathingCenter(breath: Double) -> Color {
        if colorScheme == .dark {
            // Dark mode: between embersDark[1] (0.45, 0.09, 0.03) and embersDark[2] (0.60, 0.39, 0.12)
            return Color(
                red:   0.45 + 0.15 * breath,
                green: 0.09 + 0.30 * breath,
                blue:  0.03 + 0.09 * breath
            )
        } else {
            // Light mode: between embers[1] (0.75, 0.15, 0.05) and embers[2] (1.00, 0.65, 0.20)
            return Color(
                red:   0.75 + 0.25 * breath,
                green: 0.15 + 0.50 * breath,
                blue:  0.05 + 0.15 * breath
            )
        }
    }

    private var particleIntensity: Float {
        switch state {
        case .playing:
            return colorScheme == .dark ? 0.65 : 1.0
        case .paused, .staticFallback:
            return 0.0
        }
    }
}
