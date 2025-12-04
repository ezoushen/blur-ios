# BlurView

A Swift package providing customizable real-time blur views with CABackdropLayer for iOS.

## Features

- **RealTimeBlurView**: Uniform blur using extracted UIVisualEffectView internals
- **RealTimeVariableBlurView**: Gradient-based variable intensity blur
- **SwiftUI Support**: Full SwiftUI wrappers with smooth animation support
- **Customizable**: Blur radius, resolution scale, tint color (alpha-driven)
- **Fallback Safe**: Automatically falls back to `UIVisualEffectView` if extraction fails

## Requirements

- iOS 15.0+
- Swift 5.9+

## Installation

### Swift Package Manager (Local)

Add the package as a local dependency in your Xcode project:

1. File > Add Package Dependencies
2. Click "Add Local..."
3. Select the `BlurView` folder

Or add to your `Package.swift`:

```swift
dependencies: [
    .package(path: "../BlurView")
]
```

## Usage

### UIKit

```swift
import BlurView

// Uniform blur
let blurView = RealTimeBlurView()
blurView.blurRadius = 15
blurView.blurTintColor = .systemBlue.withAlphaComponent(0.3)
view.addSubview(blurView)

// Variable blur
let variableBlur = RealTimeVariableBlurView()
variableBlur.blurRadius = 20
variableBlur.gradientType = .linear(
    startPoint: CGPoint(x: 0.5, y: 0),
    endPoint: CGPoint(x: 0.5, y: 1),
    stops: [
        .init(location: 0.0, intensity: 1.0),
        .init(location: 0.7, intensity: 0.3),
        .init(location: 1.0, intensity: 0.0)
    ]
)
view.addSubview(variableBlur)
```

### SwiftUI

```swift
import SwiftUI
import BlurView

struct ContentView: View {
    @State private var blurRadius: CGFloat = 10
    @State private var tintColor: UIColor? = UIColor.systemBlue.withAlphaComponent(0.3)
    private let gradientStops = [
        BlurGradientStop(location: 0.0, intensity: 1.0),
        BlurGradientStop(location: 0.6, intensity: 0.4),
        BlurGradientStop(location: 1.0, intensity: 0.0)
    ]

    var body: some View {
        ZStack {
            // Background content
            Image("background")

            // Uniform blur with animation
            RealTimeBlur(
                blurRadius: blurRadius,
                tintColor: tintColor
            )
            .frame(width: 200, height: 200)
            .cornerRadius(20)
            .onTapGesture {
                withAnimation(.spring(duration: 0.5)) {
                    blurRadius = blurRadius == 10 ? 25 : 10
                    tintColor = tintColor == nil
                        ? UIColor.systemBlue.withAlphaComponent(0.3)
                        : nil
                }
            }

            // Variable blur
            RealTimeVariableBlur(
                blurRadius: 20,
                gradientType: .linear(
                    startPoint: CGPoint(x: 0.5, y: 0),
                    endPoint: CGPoint(x: 0.5, y: 1),
                    stops: gradientStops
                ),
                tintColor: UIColor.systemPurple
            )
        }
    }
}
```

## API Reference

### RealTimeBlurView (UIKit)

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `blurRadius` | `CGFloat` | 10 | Blur intensity (sigma) |
| `scale` | `CGFloat` | 0.25 | Resolution scale for captured content (lower = faster, higher = sharper) |
| `blurTintColor` | `UIColor?` | nil | Overlay tint; control intensity via the color's alpha |

### RealTimeVariableBlurView (UIKit)

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `blurRadius` | `CGFloat` | 20 | Maximum blur intensity (sigma) |
| `scale` | `CGFloat` | 1.0 | Resolution scale for captured content |
| `gradientType` | `BlurGradientType` | `.linear(startPoint: (0.5,0), endPoint: (0.5,1), stops: defaultStops)` | Multi-stop gradient mask controlling blur distribution |
| `blurTintColor` | `UIColor?` | nil | Overlay tint applied through the same gradient mask |

### RealTimeBlur (SwiftUI)

SwiftUI wrapper for `RealTimeBlurView` with animation support. All properties are animatable:
- `blurRadius` (default 10)
- `scale` (default 0.25)
- `tintColor` (default `nil`, intensity from alpha)

### RealTimeVariableBlur (SwiftUI)

SwiftUI wrapper for `RealTimeVariableBlurView` with animation support. Animatable:
- `blurRadius` (default 20)
- `scale` (default 1.0)
- `tintColor` (default `nil`, intensity from alpha)

Non-animatable:
- `gradientType` (default `.linear(startPoint: (0.5,0), endPoint: (0.5,1), stops: [.init(location: 0, intensity: 1), .init(location: 1, intensity: 0)])`)

### BlurGradientType & Stops

- `.linear(startPoint: CGPoint, endPoint: CGPoint, stops: [BlurGradientStop])`
  - Points are normalized (0...1). Stops are ordered pairs of `location` (0...1) and `intensity` (0...1).
- `.radial(center: CGPoint, startRadius: CGFloat, endRadius: CGFloat, stops: [BlurGradientStop])`
  - Center is normalized; radii are normalized against the max dimension.
- `.custom(image: CGImage)`

`BlurGradientStop` uses `intensity` as the mask alpha (1 = max blur, 0 = no blur). If fewer than two stops are provided, defaults to `[0:1, 1:0]`.

## Animation Support

SwiftUI views support smooth animations via the `Animatable` protocol:

```swift
withAnimation(.spring(duration: 0.5)) {
    blurRadius = 25
    tintColor = UIColor.red.withAlphaComponent(0.5)
}
```

UIKit views support `UIView.animate`:

```swift
UIView.animate(withDuration: 0.3) {
    blurView.blurRadius = 25
    blurView.blurTintColor = .red
}
```

## License

MIT License
