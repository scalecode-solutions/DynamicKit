import SwiftUI

/// A named color palette for use in mesh gradient themes.
///
/// Palettes are stops in color space; themes interpolate between them.
public struct Palette: Sendable {
    public let name: String
    public let colors: [Color]

    public init(name: String, colors: [Color]) {
        precondition(!colors.isEmpty, "Palette must contain at least one color")
        self.name = name
        self.colors = colors
    }
}
