//
// SunsetGrain.metal
// DynamicKit — original work, MIT licensed.
//
// Adds subtle per-pixel noise to the source color. Static (does not vary
// with time) — its purpose is to give downstream distortion shaders
// something to push around so the displacement becomes visible against
// otherwise-smooth gradient backgrounds.
//

#include <metal_stdlib>
using namespace metal;

/// Hash-based pseudo-random noise added to source color.
///
/// - Parameter position: Auto-injected pixel position.
/// - Parameter color: Auto-injected source color.
/// - Parameter intensity: Noise amplitude. 0...0.1 stays subtle.
/// - Returns: Source color with subtle per-pixel grain.
[[ stitchable ]] half4 sunsetGrain(float2 position, half4 color, float intensity) {
    // Classic shadertoy-style hash — fast, no dependencies.
    float n = fract(sin(dot(position, float2(12.9898f, 78.233f))) * 43758.5453f);
    n = (n - 0.5f) * 2.0f * intensity;  // [-intensity, +intensity]

    half g = half(n);
    return half4(color.rgb + half3(g, g, g), color.a);
}
