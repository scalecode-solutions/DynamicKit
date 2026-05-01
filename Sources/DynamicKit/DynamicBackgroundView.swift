import SwiftUI

/// Renders a registered dynamic theme by name.
///
/// The primary entry point for consumers. Pass a theme name and an optional
/// `RenderState`; the view resolves the theme via `DynamicThemeRegistry`.
///
/// ```swift
/// DynamicBackgroundView(themeName: "aurora")
/// DynamicBackgroundView(themeName: "aurora", state: .staticFallback)
/// ```
///
/// If the theme name is not registered, renders an `EmptyView` (the caller
/// is responsible for providing a fallback such as a static color or image).
public struct DynamicBackgroundView: View {
    public let themeName: String
    public let state: RenderState

    public init(themeName: String, state: RenderState = .playing) {
        self.themeName = themeName
        self.state = state
    }

    public var body: some View {
        DynamicThemeRegistry.shared.view(for: themeName, state: state)
    }
}
