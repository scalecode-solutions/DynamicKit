import SwiftUI

/// A renderable dynamic theme.
///
/// Conforming types are SwiftUI views that take a `RenderState` and produce
/// a background appropriate for that state. Themes are registered by name
/// in `DynamicThemeRegistry` and looked up via `DynamicBackgroundView`.
///
/// Example:
///
/// ```swift
/// struct AuroraTheme: DynamicTheme {
///     static let name = "aurora"
///     let state: RenderState
///     init(state: RenderState) { self.state = state }
///     var body: some View {
///         // ... MeshGradient, distortion, etc.
///     }
/// }
/// ```
public protocol DynamicTheme: View {
    /// The string identifier used to look up this theme. Must be unique.
    static var name: String { get }

    /// Initialize the theme with a render state.
    init(state: RenderState)
}
