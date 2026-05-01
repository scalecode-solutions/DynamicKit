//
// HeatHaze.metal
// DynamicKit — original work, MIT licensed.
//
// A distortion shader that simulates rising heat distortion. Strongest
// at the bottom of the frame (horizon, hot surface), fades to nothing
// higher up. Two layered frequencies for organic shimmer.
//

#include <metal_stdlib>
using namespace metal;

/// A distortion shader that produces a heat-haze effect.
///
/// The displacement strength tapers from full at the bottom to zero
/// near the middle, simulating warm air rising and dissipating. Both
/// horizontal and vertical displacements are used — horizontal for the
/// classic heat shimmer, vertical for the rising-air feel.
///
/// - Parameter position: Auto-injected pixel position.
/// - Parameter size: View size in user space.
/// - Parameter time: Elapsed seconds. Wrap (e.g. `truncatingRemainder`)
///   before casting to Float to avoid float32 precision freezes.
/// - Parameter strength: Distortion magnitude. 1...5 work; 2.5 is gentle.
/// - Returns: New pixel sampling coordinate.
[[ stitchable ]] float2 heatHaze(float2 position, float2 size, float time, float strength) {
    float2 uv = position / size;
    float t = time * 0.6;

    // Heat gradient: 1.0 at bottom, smoothly tapering to 0.0 by mid-frame.
    // smoothstep gives a soft falloff curve.
    float heatGradient = smoothstep(0.0f, 0.55f, 1.0f - uv.y);

    // Wrapped phase to keep sin args sane.
    const float TWO_PI = 6.28318530718f;
    float phase = fmod(t, TWO_PI);

    // Horizontal shimmer — varies with vertical position so different rows
    // shimmer differently (the classic heat-haze ripple look).
    // Two frequencies layered for organic feel.
    float horiz = sin(uv.y * 30.0f + phase * 2.0f) * 0.5f;
    horiz     += sin(uv.y * 55.0f + phase * 1.5f) * 0.3f;

    // Subtle vertical displacement — the "rising" component.
    float vert = sin(uv.x * 20.0f + phase) * 0.25f;

    float adjustedStrength = strength / 100.0f;
    horiz *= heatGradient * adjustedStrength;
    vert  *= heatGradient * adjustedStrength;

    // Edge fade so the shader doesn't sample outside the source frame
    // and produce black bands at the boundary.
    float edgeFade = min(min(uv.x, 1.0f - uv.x), min(uv.y, 1.0f - uv.y));
    edgeFade = smoothstep(0.0f, 0.05f, edgeFade);

    uv.x += horiz * edgeFade;
    uv.y += vert  * edgeFade;

    return uv * size;
}
