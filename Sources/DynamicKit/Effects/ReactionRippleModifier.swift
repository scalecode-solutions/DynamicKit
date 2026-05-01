import SwiftUI

/// Triggers a transient ripple distortion at a specified origin.
///
/// TODO: implement using `.distortionEffect` with a Metal ripple shader.
/// Stub for now — no-op pass-through.
///
/// Intended use: subscribe to chat reaction events, calculate the origin
/// (e.g. the bubble that received the reaction), and pass the latest
/// reaction timestamp as `trigger`. The ripple animates outward and decays.
public struct ReactionRippleModifier: ViewModifier {
    public let origin: CGPoint
    public let trigger: Date

    public init(origin: CGPoint, trigger: Date) {
        self.origin = origin
        self.trigger = trigger
    }

    public func body(content: Content) -> some View {
        // TODO: apply .distortionEffect(...) with a ripple shader,
        //       parameterized by (now - trigger) and origin.
        content
    }
}

public extension View {
    /// Apply a transient ripple distortion centered at `origin`, triggered
    /// each time `trigger` changes.
    func reactionRipple(at origin: CGPoint, trigger: Date) -> some View {
        modifier(ReactionRippleModifier(origin: origin, trigger: trigger))
    }
}
