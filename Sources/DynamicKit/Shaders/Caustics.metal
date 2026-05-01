//
// Caustics.metal
// DynamicKit — original work, MIT licensed.
//
// Adds diffuse organic caustic light bands to the source color, simulating
// sunlight refracting through rippling water.
//

#include <metal_stdlib>
using namespace metal;

/// A color shader that adds diffuse caustic highlights to the source color.
///
/// Uses phase-modulated sine waves — inner sin/cos warp the outer sin's
/// input space, producing organic lensoid shapes instead of regular
/// crosshatch grids. `smoothstep` for soft edges; lower base frequencies
/// for wider, more spread-out bands.
///
/// - Parameter position: User-space coordinate of the current pixel (auto).
/// - Parameter color: Source color at this pixel (auto).
/// - Parameter size: Size of the rendered view in user space.
/// - Parameter time: Elapsed seconds since the shader started running.
///   Should be wrapped (e.g. via `truncatingRemainder`) before being cast
///   to Float, otherwise float32 precision freezes the animation.
/// - Parameter intensity: Brightness multiplier for the caustic bands. 0...1.
/// - Returns: Source color plus caustic highlights.
[[ stitchable ]] half4 waterCaustics(float2 position, half4 color, float2 size, float time, float intensity) {
    float2 uv = position / size;
    float t = time * 0.15;

    // Phase modulation: inner sin/cos perturb the outer sin's argument,
    // breaking the regular grid pattern into organic lensoid shapes.
    // Lower frequencies (6-9 vs the previous 18-35) give wider bands.
    float a = sin(uv.x * 8.0  + t        + sin(uv.y * 9.0 + t * 1.1));
    float b = sin(uv.y * 7.0  + t * 0.8  + cos(uv.x * 6.0 + t * 0.6));

    // Multiplied bands → hot spots where both peak together.
    // abs() so negative-times-negative also lights up (richer pattern).
    float c = abs(a * b);

    // Smoothstep: gradient transition between bands and dark areas,
    // not a hard threshold. Gives the diffuse, soft-edge look.
    c = smoothstep(0.15, 0.85, c);

    // Final brightness scale.
    c *= 0.6 * intensity;

    // Cool blue-white highlight — slight white core, fades to cyan.
    // (Real caustics carry sunlight; cooler than the deep water below.)
    half cf = half(c);
    half3 highlight = half3(cf * 0.65h, cf * 0.85h, cf * 1.0h);

    return half4(color.rgb + highlight, color.a);
}
