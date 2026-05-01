import SwiftUI

/// Maps theme names to view factories.
///
/// Built-in themes are registered automatically. Custom themes can be
/// registered at app launch:
///
/// ```swift
/// DynamicThemeRegistry.shared.register(MyTheme.self)
/// ```
@MainActor
public final class DynamicThemeRegistry {
    public static let shared = DynamicThemeRegistry()

    private var factories: [String: (RenderState) -> AnyView] = [:]

    private init() {
        registerBuiltIns()
    }

    /// Register a theme type. Overwrites any prior registration with the same name.
    public func register<T: DynamicTheme>(_ type: T.Type) {
        factories[T.name] = { state in AnyView(T(state: state)) }
    }

    /// Resolve a theme by name. Returns an `EmptyView` if no theme matches.
    public func view(for name: String, state: RenderState) -> AnyView {
        factories[name]?(state) ?? AnyView(EmptyView())
    }

    /// Whether a theme is registered.
    public func isRegistered(_ name: String) -> Bool {
        factories[name] != nil
    }

    /// All registered theme names, sorted alphabetically.
    public var registeredNames: [String] {
        factories.keys.sorted()
    }

    private func registerBuiltIns() {
        register(AuroraTheme.self)
        register(SkyTheme.self)
        register(WaterTheme.self)
        register(SunsetTheme.self)
        register(ForestTheme.self)
        register(EmbersTheme.self)
    }
}
