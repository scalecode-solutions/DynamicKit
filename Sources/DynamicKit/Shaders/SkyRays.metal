//
// SkyRays.metal
// DynamicKit — original work, MIT licensed.
//
// Adds soft diagonal light shafts (god rays / crepuscular rays) to the
// source color, simulating sunlight cutting through a cloudy sky.
//

#include <metal_stdlib>
using namespace metal;

/// Soft diagonal additive light beams that drift slowly across the frame.
///
/// Three sin patterns at different angles and frequencies are summed,
/// thresholded, and sharpened into beam-like bands. A vertical mask fades
/// the beams toward the bottom of the frame so they dissipate naturally.
/// Tinted warm-white for the "sunlight through atmosphere" feel.
///
/// - Parameter position: Auto-injected pixel position.
/// - Parameter color: Auto-injected source color.
/// - Parameter size: View size in user space.
/// - Parameter time: Elapsed seconds. Wrap before casting to Float.
/// - Parameter intensity: Beam brightness. 0...1; 0.4 is a good default.
[[ stitchable ]] half4 skyRays(float2 position, half4 color, float2 size, float time, float intensity) {
    float2 uv = position / size;
    float t = time * 0.15f;

    // Three diagonal sine patterns at different angles + frequencies for
    // organic, non-repeating beam spacing.
    float ray1 = sin((uv.x + uv.y * 0.3f) * 12.0f + t);
    float ray2 = sin((uv.x + uv.y * 0.5f) * 8.0f  - t * 0.7f);
    float ray3 = sin((uv.x + uv.y * 0.4f) * 18.0f + t * 0.5f);

    // Weighted sum, normalized.
    float beam = (ray1 + ray2 * 0.7f + ray3 * 0.5f) / 2.2f;

    // Threshold + power: turns smooth waves into sharp beam-like bands.
    beam = max(0.0f, beam);
    beam = pow(beam, 3.0f);

    // Vertical mask — full strength at top, fades by lower 20%.
    // Light shafts dissipate as they descend through atmosphere.
    float verticalMask = smoothstep(0.8f, 0.2f, uv.y);

    beam *= verticalMask * intensity;

    // Warm cream-white tint — sunlight filtered through atmosphere.
    half b = half(beam);
    half3 light = half3(b * 1.0h, b * 0.95h, b * 0.85h);

    return half4(color.rgb + light, color.a);
}
