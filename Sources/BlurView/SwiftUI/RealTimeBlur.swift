//
//  RealTimeBlur.swift
//  BlurView
//
//  Created by EZOU on 2025/12/8.
//

import SwiftUI

/// Internal bridge that simply sets values on RealTimeBlurView.
struct RealTimeBlurViewBridge: UIViewRepresentable {
    let blurRadius: CGFloat
    let scale: CGFloat
    let tintColor: UIColor?
    let tintBlendMode: BlurBlendMode
    let blendOrder: TintBlendOrder

    func makeUIView(context: Context) -> RealTimeBlurView {
        let view = RealTimeBlurView()
        view.blurRadius = blurRadius
        view.scale = scale
        view.blendOrder = blendOrder  // Set blend order before tint to ensure correct layer setup
        view.blurTintColor = tintColor
        view.tintBlendMode = tintBlendMode
        return view
    }

    func updateUIView(_ uiView: RealTimeBlurView, context: Context) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        uiView.blendOrder = blendOrder  // Update blend order first
        uiView.blurRadius = blurRadius
        uiView.scale = scale
        uiView.blurTintColor = tintColor
        uiView.tintBlendMode = tintBlendMode
        CATransaction.commit()
    }
}

// MARK: - Public Animatable SwiftUI Views

/// SwiftUI wrapper for RealTimeBlurView with full animation support.
///
/// All visual properties are animatable, including tint color transitions.
/// Color transitions match UIKit behavior:
/// - color → nil: RGB stays constant, only alpha fades to 0 (no darkening)
/// - nil → color: RGB adopts target immediately, alpha fades from 0 to target
/// - color → color: RGB and alpha interpolate linearly
///
/// Usage:
/// ```swift
/// @State var blurRadius: CGFloat = 10
/// @State var tintColor: UIColor? = .blue
///
/// RealTimeBlur(blurRadius: blurRadius, tintColor: tintColor)
///     .onTapGesture {
///         withAnimation(.spring(duration: 0.5)) {
///             blurRadius = blurRadius == 10 ? 25 : 10
///             tintColor = tintColor == .blue ? .red : .blue
///         }
///     }
/// ```
public struct RealTimeBlur: View, Animatable {
    // Animatable properties
    public var blurRadius: CGFloat
    public var scale: CGFloat

    /// Animatable color state (RGB + alpha as visibility)
    internal var colorState: AnimatableColorState

    // Non-animatable properties
    /// Blend mode for the tint layer (not animatable, changes instantly).
    public var tintBlendMode: BlurBlendMode

    /// Order of blend mode application relative to blur (not animatable).
    /// - `.afterBlur`: Blur first, then blend tint (default, frosted glass effect)
    /// - `.beforeBlur`: Blend first, then blur (bloom/glow effect)
    public var blendOrder: TintBlendOrder

    /// The tint color (animatable). The alpha component controls tint intensity.
    /// Animation is handled correctly via premultiplied alpha in AnimatableColorState.
    public var tintColor: UIColor? {
        get { colorState.uiColor() }
        set {
            if let color = newValue {
                colorState = AnimatableColorState(from: color)
            } else {
                colorState = .zero
            }
        }
    }

    public init(
        blurRadius: CGFloat = 10,
        scale: CGFloat = 0.25,
        tintColor: UIColor? = nil,
        tintBlendMode: BlurBlendMode = .normal,
        blendOrder: TintBlendOrder = .auto
    ) {
        self.blurRadius = blurRadius
        self.scale = scale
        self.colorState = tintColor.map { AnimatableColorState(from: $0) } ?? .zero
        self.tintBlendMode = tintBlendMode
        self.blendOrder = blendOrder
    }

    // MARK: - Animatable

    /// Animatable data includes blur, scale, and color state (RGBA).
    public var animatableData: AnimatablePair<
        AnimatablePair<CGFloat, CGFloat>,
        AnimatableColorState
    > {
        get {
            AnimatablePair(
                AnimatablePair(blurRadius, scale),
                colorState
            )
        }
        set {
            blurRadius = newValue.first.first
            scale = newValue.first.second
            colorState = newValue.second
        }
    }

    // MARK: - Body

    public var body: some View {
        RealTimeBlurViewBridge(
            blurRadius: blurRadius,
            scale: scale,
            tintColor: colorState.uiColor(),
            tintBlendMode: tintBlendMode,
            blendOrder: blendOrder
        )
    }
}
