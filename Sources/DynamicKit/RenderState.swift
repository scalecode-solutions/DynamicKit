import Foundation

/// Controls how a `DynamicTheme` renders.
///
/// Themes consult this state to decide whether to animate, freeze, or
/// degrade to a static representation. The render-site is responsible for
/// deciding which state applies (e.g. `.staticFallback` when Reduce Motion
/// or Low Power Mode is active).
public enum RenderState: Equatable, Sendable {
    /// Full animation. Default.
    case playing

    /// Animation paused. The theme renders its current frame but does not
    /// advance time. Used when the chat is in the background or scrolled
    /// out of view.
    case paused

    /// Static rendering — no animation. Used to honor Reduce Motion,
    /// Low Power Mode, or an explicit user preference.
    case staticFallback
}
