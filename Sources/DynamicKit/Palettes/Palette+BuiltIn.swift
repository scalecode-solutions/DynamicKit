import SwiftUI

public extension Palette {
    /// Aurora — purples, teals, magentas. Northern-lights vibe (light mode).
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

    /// Aurora — toned-down for dark mode. Same hues, ~0.65× brightness.
    static let auroraDark = Palette(
        name: "auroraDark",
        colors: [
            Color(red: 0.07, green: 0.03, blue: 0.20),
            Color(red: 0.26, green: 0.07, blue: 0.46),
            Color(red: 0.03, green: 0.33, blue: 0.42),
            Color(red: 0.13, green: 0.52, blue: 0.36),
            Color(red: 0.49, green: 0.20, blue: 0.55)
        ]
    )

    /// Sky — soft blues, dawn pinks, cloud whites (light mode).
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

    /// Sky — toned-down for dark mode. Same hues, ~0.55× brightness.
    static let skyDark = Palette(
        name: "skyDark",
        colors: [
            Color(red: 0.30, green: 0.41, blue: 0.52),
            Color(red: 0.47, green: 0.50, blue: 0.55),
            Color(red: 0.52, green: 0.39, blue: 0.36),
            Color(red: 0.22, green: 0.33, blue: 0.47),
            Color(red: 0.54, green: 0.47, blue: 0.39)
        ]
    )

    /// Water — deep blues, caustic teals (light mode).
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

    /// Water — toned-down for dark mode. Same hues, ~0.65× brightness.
    static let waterDark = Palette(
        name: "waterDark",
        colors: [
            Color(red: 0.03, green: 0.13, blue: 0.26),
            Color(red: 0.07, green: 0.26, blue: 0.36),
            Color(red: 0.16, green: 0.42, blue: 0.49),
            Color(red: 0.33, green: 0.52, blue: 0.55),
            Color(red: 0.03, green: 0.10, blue: 0.20)
        ]
    )

    /// Sunset — warm oranges, magentas, deep purples (light mode).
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

    /// Sunset — toned-down for dark mode. Same hues, ~0.55× brightness.
    static let sunsetDark = Palette(
        name: "sunsetDark",
        colors: [
            Color(red: 0.55, green: 0.30, blue: 0.11),
            Color(red: 0.52, green: 0.22, blue: 0.22),
            Color(red: 0.41, green: 0.14, blue: 0.30),
            Color(red: 0.19, green: 0.08, blue: 0.28),
            Color(red: 0.06, green: 0.04, blue: 0.17)
        ]
    )

    /// Forest — mossy greens, earth, sun-dappled accents (light mode).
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

    /// Forest — toned-down for dark mode. Same hues, ~0.55× brightness.
    static let forestDark = Palette(
        name: "forestDark",
        colors: [
            Color(red: 0.055, green: 0.14, blue: 0.08),
            Color(red: 0.11,  green: 0.25, blue: 0.14),
            Color(red: 0.25,  green: 0.33, blue: 0.165),
            Color(red: 0.165, green: 0.11, blue: 0.055),
            Color(red: 0.41,  green: 0.47, blue: 0.275)
        ]
    )

    /// Embers — hot reds, oranges, fading to ash (light mode).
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

    /// Embers — toned-down for dark mode. Same hues, ~0.6× brightness.
    static let embersDark = Palette(
        name: "embersDark",
        colors: [
            Color(red: 0.57,  green: 0.21,  blue: 0.06),
            Color(red: 0.45,  green: 0.09,  blue: 0.03),
            Color(red: 0.60,  green: 0.39,  blue: 0.12),
            Color(red: 0.12,  green: 0.03,  blue: 0.012),
            Color(red: 0.03,  green: 0.012, blue: 0.012)
        ]
    )
}
