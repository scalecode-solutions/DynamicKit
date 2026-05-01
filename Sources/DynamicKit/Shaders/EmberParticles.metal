//
// EmberParticles.metal
// DynamicKit — original work, MIT licensed.
//
// GPU-rendered floating ember particles with per-particle variation in
// size, lifetime, spawn position, and peak brightness. Each particle has
// a deterministic horizontal lane, rises from the fire zone toward the
// top of the frame over its own lifetime, and fades in/out with a
// bell-curve brightness envelope. All particles run in parallel inside
// a single fragment shader call.
//

#include <metal_stdlib>
using namespace metal;

/// Floating ember particles rising from a virtual fire zone.
///
/// Each particle has independent randomized properties so no two look
/// alike — different sizes, lifetimes, spawn heights, and peak
/// brightnesses. Faster-life particles disappear before slower ones,
/// producing natural-feeling variability.
///
/// - Parameter position: Auto-injected pixel position.
/// - Parameter color: Auto-injected source color.
/// - Parameter size: View size in user space.
/// - Parameter time: Elapsed seconds. Wrap before casting to Float.
/// - Parameter intensity: Particle brightness multiplier. 0...1.
[[ stitchable ]] half4 emberParticles(float2 position, half4 color, float2 size, float time, float intensity) {
    float2 uv = position / size;

    constexpr int   PARTICLE_COUNT = 22;
    constexpr float BASE_LIFETIME  = 20.0f;   // base rise duration (seconds) — slow drift
    constexpr float TARGET_Y       = -0.05f;  // particles rise off-screen here

    half3 emberHot  = half3(1.00h, 0.55h, 0.18h);  // bright orange (fresh)
    half3 emberCool = half3(0.85h, 0.20h, 0.05h);  // deep red (aging)
    half3 totalLight = half3(0.0h);

    for (int i = 0; i < PARTICLE_COUNT; i++) {
        float idx = float(i);

        // Five independent hashes — one per varied property.
        float hX     = fract(sin(idx * 91.40f         ) * 43758.5453f);  // horizontal lane
        float hSize  = fract(sin(idx * 27.30f + 1.70f ) * 12345.6780f);  // particle radius
        float hLife  = fract(sin(idx * 53.70f + 2.30f ) * 98765.4321f);  // lifetime multiplier
        float hSpawn = fract(sin(idx * 17.10f + 0.90f ) * 54321.8760f);  // spawn Y
        float hMax   = fract(sin(idx * 71.20f + 4.10f ) * 77777.7000f);  // max brightness

        // Per-particle lifetime — 0.5x to 1.5x base. Shorter-life particles
        // cycle through faster (and so "disappear sooner" relative to others).
        float particleLife = BASE_LIFETIME * (0.5f + hLife);

        // Stagger spawn times across the cohort so emissions look continuous.
        float spawnOffset = idx * (BASE_LIFETIME / float(PARTICLE_COUNT));
        float age = fmod(time + spawnOffset, particleLife);
        float life = age / particleLife;       // 0...1

        // Per-particle radius: 0.006 (small/distant) to 0.020 (large/close).
        float radius = 0.006f + hSize * 0.014f;

        // Horizontal lane with center-pull and slow drift.
        float baseX = mix(hX, 0.5f, 0.3f);
        float driftX = sin(life * 4.0f + idx * 2.7f) * 0.04f;
        float px = baseX + driftX;

        // Per-particle spawn Y (around the fire zone, varied).
        float spawnY = 0.62f + hSpawn * 0.18f;  // 0.62 ... 0.80
        float py = mix(spawnY, TARGET_Y, life);

        // Inverse-square halo — fast and clean.
        float2 d = uv - float2(px, py);
        float dist2 = dot(d, d);
        float halo = (radius * radius) / (dist2 + radius * radius);
        halo = halo * halo;                    // sharper falloff

        // Per-particle peak brightness (0.35...1.0). Combined with bell envelope.
        float maxBright = 0.35f + hMax * 0.65f;
        float bright = sin(life * 3.14159f);
        bright = bright * bright * maxBright;

        // Color shifts hot → cool over the particle's life.
        half3 emberColor = mix(emberHot, emberCool, half(life));

        float contribution = halo * bright * intensity;
        totalLight += emberColor * half(contribution);
    }

    return half4(color.rgb + totalLight, color.a);
}
