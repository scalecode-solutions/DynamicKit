//
// SunsetGlow.metal
// DynamicKit — original work, MIT licensed.
//
// Adds a warm pulsing glow to the lower half of the frame, simulating
// warm air radiating from a sunset horizon. Strongest at the bottom,
// fades out toward the middle of the frame.
//

#include <metal_stdlib>
using namespace metal;

/// Warm glow overlay concentrated in the lower half of the frame.
///
/// Combines a vertical mask (lower half), a slow time pulse, and a slow
/// horizontal wave so the glow isn't a perfectly even band. Tinted warm
/// orange/gold and added to the source color.
///
/// - Parameter position: Auto-injected pixel position.
/// - Parameter color: Auto-injected source color.
/// - Parameter size: View size in user space.
/// - Parameter time: Elapsed seconds. Wrap before casting to Float.
/// - Parameter intensity: Glow strength. 0...1; 0.5 is a good default.
[[ stitchable ]] half4 sunsetGlow(float2 position, half4 color, float2 size, float time, float intensity) {
    float2 uv = position / size;
    float t = time * 0.4f;

    // Lower-half mask — strongest at the very bottom, fades to zero
    // by the vertical midpoint.
    float mask = smoothstep(0.0f, 0.5f, 1.0f - uv.y);

    // Slow pulsing brightness so the glow breathes.
    float pulse = sin(t) * 0.5f + 0.5f;

    // Slow horizontal wave so the glow shifts side to side over time.
    float wave = sin(uv.x * 3.0f + t * 0.3f) * 0.5f + 0.5f;

    float glow = mask * pulse * wave * intensity;

    // Warm gold/orange tint — heavier on red, mid green, light blue.
    half g = half(glow);
    half3 warm = half3(g * 1.0h, g * 0.6h, g * 0.2h);

    return half4(color.rgb + warm, color.a);
}
