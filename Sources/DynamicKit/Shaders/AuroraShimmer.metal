//
// AuroraShimmer.metal
// DynamicKit — original work, MIT licensed.
//
// Adds a subtle moving brightness modulation to simulate the rippling
// "curtain" effect of real aurora light. Multiplicative — preserves the
// underlying color hues (only modulates intensity).
//

#include <metal_stdlib>
using namespace metal;

/// A color shader that adds a slow, organic shimmer to the source color.
///
/// Uses phase-modulated sine waves for non-repeating ribbon-like patterns,
/// then a power curve to concentrate the bright peaks. The output multiplies
/// the source color by a factor in roughly [1.0, 1 + intensity*0.4], so
/// hues are preserved and only brightness moves.
///
/// - Parameter position: Auto-injected pixel position.
/// - Parameter color: Auto-injected source color.
/// - Parameter size: View size in user space.
/// - Parameter time: Elapsed seconds. Wrap (e.g. `truncatingRemainder`) before
///   casting to Float, otherwise float32 precision freezes the animation.
/// - Parameter intensity: Brightness boost amount. 0...1; 0.5 is a good default.
[[ stitchable ]] half4 auroraShimmer(float2 position, half4 color, float2 size, float time, float intensity) {
    float2 uv = position / size;
    float t = time * 0.5;

    // Phase-modulated vertical ribbons drifting horizontally.
    // Inner sin warps the outer sin's input, breaking regularity into
    // organic curtain shapes.
    float ribbon = sin(uv.x * 4.0 + t * 0.6 + sin(uv.y * 3.0 + t * 0.4));
    ribbon = ribbon * 0.5 + 0.5;     // remap [-1, 1] → [0, 1]

    // Power curve concentrates the bright peaks into ribbon-like bands.
    ribbon = pow(ribbon, 3.0);

    // Multiplicative boost: 1.0 (no change) up to 1.0 + intensity*0.4.
    // Preserves color hues while modulating brightness.
    float boost = 1.0 + ribbon * 0.4 * intensity;

    return half4(color.rgb * half(boost), color.a);
}
