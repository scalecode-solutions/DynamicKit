//
// ForestRain.metal
// DynamicKit — original work, MIT licensed.
//
// Subtle falling raindrops as thin vertical streaks with per-drop variation
// in size, fall speed, opacity, and horizontal wind drift. Each drop has
// independent random properties so no two look alike.
//

#include <metal_stdlib>
using namespace metal;

/// Falling raindrops as thin vertical streaks with per-drop variety.
///
/// Drops are rendered as ellipses heavily stretched along Y. Per-drop
/// size, speed, opacity, and a slow wind-drift sine give natural-feeling
/// rainfall. Bigger drops appear "near" (longer + thicker), smaller drops
/// appear "far" (shorter + thinner). Speed variation makes some drops
/// streak past while others linger.
///
/// - Parameter position: Auto-injected pixel position.
/// - Parameter color: Auto-injected source color.
/// - Parameter size: View size in user space.
/// - Parameter time: Elapsed seconds. Wrap before casting to Float.
/// - Parameter intensity: Rain brightness multiplier. 0...1.
[[ stitchable ]] half4 forestRain(float2 position, half4 color, float2 size, float time, float intensity) {
    float2 uv = position / size;

    constexpr int   DROP_COUNT     = 26;
    constexpr float BASE_LIFETIME  = 5.0f;     // calm misty rain
    constexpr float STREAK_LENGTH  = 0.05f;
    constexpr float STREAK_WIDTH   = 0.0035f;

    half3 rainColor = half3(0.85h, 0.92h, 1.0h);  // cool blue-white
    half3 totalLight = half3(0.0h);

    for (int i = 0; i < DROP_COUNT; i++) {
        float idx = float(i);

        // Five independent hashes — one per varied property.
        float hX       = fract(sin(idx * 91.40f         ) * 43758.5453f);  // horizontal lane
        float hSpeed   = fract(sin(idx * 27.30f + 1.70f ) * 12345.6780f);  // fall speed
        float hOpacity = fract(sin(idx * 17.10f + 0.90f ) * 54321.8760f);  // peak brightness
        float hSize    = fract(sin(idx * 53.70f + 2.30f ) * 98765.4321f);  // streak size
        float hWind    = fract(sin(idx * 71.20f + 4.10f ) * 77777.7000f);  // wind phase

        // Per-drop fall speed — 0.5x to 1.5x of base. Some drops linger,
        // some streak past quickly.
        float speed = 0.5f + hSpeed;
        float dropLife = BASE_LIFETIME / speed;

        // Stagger spawn times.
        float spawnOffset = idx * (BASE_LIFETIME / float(DROP_COUNT)) * 0.5f;
        float age = fmod(time + spawnOffset, dropLife);
        float life = age / dropLife;          // 0...1

        // Per-drop size — affects both length and width together for
        // consistent depth (big drops are both longer and thicker).
        float sizeMul = 0.5f + hSize * 0.9f;  // 0.5x to 1.4x
        float streakLength = STREAK_LENGTH * sizeMul;
        float streakWidth  = STREAK_WIDTH  * sizeMul;

        // Subtle wind drift — small horizontal sway over the drop's life.
        float windDrift = sin(time * 0.3f + hWind * 6.2832f) * 0.015f;

        // Fall path.
        float py = mix(-0.05f, 1.05f, life);
        float px = hX + windDrift;

        // Streak shape — ellipse stretched vertically.
        float dx = (uv.x - px) / streakWidth;
        float dy = (uv.y - py) / streakLength;
        float dist2 = dx * dx + dy * dy;

        // Sharp inverse-square falloff for crisp streaks.
        float streak = 1.0f / (1.0f + dist2);
        streak = streak * streak;

        // Per-drop opacity (0.3...1.0) — distant drops fainter.
        float maxBright = 0.3f + hOpacity * 0.7f;

        // Brightness envelope — fade in at top, peak mid-fall, fade at bottom.
        float bright = sin(life * 3.14159f);
        bright = bright * maxBright;

        float contribution = streak * bright * intensity;
        totalLight += rainColor * half(contribution);
    }

    return half4(color.rgb + totalLight, color.a);
}
