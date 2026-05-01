# DynamicKit

A SwiftUI library for animated, interactive backgrounds. Built for messaging
apps but useful anywhere you want ambient motion that respects accessibility
and battery state.

## Features

- **6 built-in themes** — Aurora, Sky, Water, Sunset, Forest, Embers — each
  with a distinct motion fingerprint
- **Real Metal shader effects** — Water uses both pixel-displacement
  distortion and additive caustic light bands
- **Registry-driven render path** — pass a name, get a view; register your
  own custom themes at runtime
- **Native fallbacks** — `.staticFallback` render state for Reduce Motion
  and Low Power Mode
- **Apple-platform native** — built on `MeshGradient`, `.colorEffect`,
  `.distortionEffect`, and `TimelineView`. Zero third-party Swift dependencies.

## Requirements

- iOS 18+ / macOS 15+ / visionOS 2+
- Swift 6.0+
- Xcode 16+

## Install

Add via Xcode → File → Add Package Dependencies → enter the repo URL.

Or in `Package.swift`:

```swift
.package(url: "https://github.com/scalecode-solutions/DynamicKit.git", from: "0.1.0")
```

Then add `"DynamicKit"` to your target's dependencies.

## Usage

### Render a background

```swift
import DynamicKit

DynamicBackgroundView(themeName: "aurora")

// With explicit state (e.g. respect Reduce Motion)
DynamicBackgroundView(
    themeName: "aurora",
    state: reduceMotion ? .staticFallback : .playing
)
```

### List available themes

```swift
DynamicThemeRegistry.shared.registeredNames
// ["aurora", "embers", "forest", "sky", "sunset", "water"]
```

### Custom themes

```swift
struct CustomTheme: DynamicTheme {
    static let name = "custom"
    let state: RenderState
    init(state: RenderState) { self.state = state }
    var body: some View {
        // Your view here
    }
}

DynamicThemeRegistry.shared.register(CustomTheme.self)
```

## Built-in themes

| Name | Motion character |
|---|---|
| `aurora` | Slowly cycles through teal, mint, magenta, and purple over a ~60s sine envelope. Center mesh point drifts in a figure-8. |
| `sky` | Top, middle, and bottom mesh points drift horizontally at different frequencies — cloud-drift feel. |
| `water` | Mesh wave undulation + Metal `.distortionEffect` ripple + Metal `.colorEffect` caustic light bands. |
| `sunset` | Slow vertical bob and horizontal drift on the center point. Warm orange/magenta/indigo palette. |
| `forest` | Six points sway low-amplitude at desynchronized frequencies. Mossy green palette. |
| `embers` | Center point wobbles while center color cycles between deep red and bright yellow-orange on a ~7s breath. |

## Demo

A SwiftUI demo app lives under `Demo/`, generated via [xcodegen](https://github.com/yonaskolb/XcodeGen).

```bash
cd Demo
xcodegen generate
open DynamicKitDemo.xcodeproj
```

The demo lets you:

- Switch between all built-in themes via a horizontal chip row
- Toggle the render state (Playing / Paused / Static fallback)
- Tap anywhere to hide controls and see the background unobstructed

## License

MIT — see [LICENSE](./LICENSE).

## Attributions

`Sources/DynamicKit/Shaders/Water.metal` is adapted from
[Inferno](https://github.com/twostraws/Inferno) by Paul Hudson, used under the
MIT license. See [ATTRIBUTIONS.md](./ATTRIBUTIONS.md) for full details.
