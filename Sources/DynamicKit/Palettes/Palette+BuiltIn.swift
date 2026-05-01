import SwiftUI

public extension Palette {
    /// Aurora — purples, teals, magentas. Northern-lights vibe.
    static let aurora = Palette(
        name: "aurora",
        colors: [
            Color(red: 0.10, green: 0.05, blue: 0.30),  // deep indigo
            Color(red: 0.40, green: 0.10, blue: 0.70),  // royal purple
            Color(red: 0.05, green: 0.50, blue: 0.65),  // teal
            Color(red: 0.20, green: 0.80, blue: 0.55),  // mint green
            Color(red: 0.75, green: 0.30, blue: 0.85)   // magenta
        ]
    )

    /// Sky — soft blues, dawn pinks, cloud whites.
    static let sky = Palette(
        name: "sky",
        colors: [
            Color(red: 0.55, green: 0.75, blue: 0.95),  // pale blue
            Color(red: 0.85, green: 0.90, blue: 1.00),  // cloud white
            Color(red: 0.95, green: 0.70, blue: 0.65),  // dawn pink
            Color(red: 0.40, green: 0.60, blue: 0.85),  // deeper sky
            Color(red: 0.98, green: 0.85, blue: 0.70)   // sunlight
        ]
    )

    /// Water — deep blues, caustic teals.
    static let water = Palette(
        name: "water",
        colors: [
            Color(red: 0.05, green: 0.20, blue: 0.40),  // deep ocean
            Color(red: 0.10, green: 0.40, blue: 0.55),  // mid-water
            Color(red: 0.25, green: 0.65, blue: 0.75),  // shallow teal
            Color(red: 0.50, green: 0.80, blue: 0.85),  // light caustic
            Color(red: 0.05, green: 0.15, blue: 0.30)   // abyss
        ]
    )

    /// Sunset — warm oranges, magentas, deep purples.
    static let sunset = Palette(
        name: "sunset",
        colors: [
            Color(red: 1.00, green: 0.55, blue: 0.20),  // sun gold
            Color(red: 0.95, green: 0.40, blue: 0.40),  // coral
            Color(red: 0.75, green: 0.25, blue: 0.55),  // magenta
            Color(red: 0.35, green: 0.15, blue: 0.50),  // dusk purple
            Color(red: 0.10, green: 0.08, blue: 0.30)   // night indigo
        ]
    )

    /// Forest — mossy greens, earth, sun-dappled accents.
    static let forest = Palette(
        name: "forest",
        colors: [
            Color(red: 0.10, green: 0.25, blue: 0.15),  // deep canopy
            Color(red: 0.20, green: 0.45, blue: 0.25),  // mid green
            Color(red: 0.45, green: 0.60, blue: 0.30),  // sage
            Color(red: 0.30, green: 0.20, blue: 0.10),  // warm earth
            Color(red: 0.75, green: 0.85, blue: 0.50)   // sunlit leaf
        ]
    )

    /// Embers — hot reds, oranges, fading to ash.
    static let embers = Palette(
        name: "embers",
        colors: [
            Color(red: 0.95, green: 0.35, blue: 0.10),  // hot orange
            Color(red: 0.75, green: 0.15, blue: 0.05),  // deep red
            Color(red: 1.00, green: 0.65, blue: 0.20),  // yellow-orange
            Color(red: 0.20, green: 0.05, blue: 0.02),  // cooled ember
            Color(red: 0.05, green: 0.02, blue: 0.02)   // ash
        ]
    )
}
