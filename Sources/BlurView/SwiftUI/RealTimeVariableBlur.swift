//
//  RealTimeVariableBlur.swift
//  BlurView
//
//  Created by EZOU on 2025/12/8.
//

import SwiftUI

// MARK: - Internal Bridge

/// Internal bridge that simply sets values on RealTimeVariableBlurView.
struct RealTimeVariableBlurViewBridge: UIViewRepresentable {
    let blurRadius: CGFloat
    let scale: CGFloat
    let tintColor: UIColor?
    let tintBlendMode: BlurBlendMode
    let blendOrder: TintBlendOrder
    let gradientType: BlurGradientType

    func makeUIView(context: Context) -> RealTimeVariableBlurView {
        let view = RealTimeVariableBlurView()
        view.blurRadius = blurRadius
        view.scale = scale
        view.gradientType = gradientType
        view.blendOrder = blendOrder  // Set blend order before tint to ensure correct layer setup
        view.blurTintColor = tintColor
        view.tintBlendMode = tintBlendMode
        return view
    }

    func updateUIView(_ uiView: RealTimeVariableBlurView, context: Context) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        if uiView.gradientType != gradientType {
            uiView.gradientType = gradientType
        }
        uiView.blendOrder = blendOrder  // Update blend order first
        uiView.blurRadius = blurRadius
        uiView.scale = scale
        uiView.blurTintColor = tintColor
        uiView.tintBlendMode = tintBlendMode
        CATransaction.commit()
    }
}

// MARK: - Public Animatable SwiftUI Views

/// SwiftUI wrapper for RealTimeVariableBlurView with full animation support.
///
/// All visual properties are animatable, including tint color transitions.
/// Color transitions match UIKit behavior:
/// - color → nil: RGB stays constant, only alpha fades to 0 (no darkening)
/// - nil → color: RGB adopts target immediately, alpha fades from 0 to target
/// - color → color: RGB and alpha interpolate linearly
///
/// Usage:
/// ```swift
/// @State var blurRadius: CGFloat = 20
/// @State var tintColor: UIColor? = .purple
/// let stops = [
///     BlurGradientStop(location: 0, intensity: 1),
///     BlurGradientStop(location: 0.7, intensity: 0.3),
///     BlurGradientStop(location: 1, intensity: 0)
/// ]
///
/// RealTimeVariableBlur(
///     blurRadius: blurRadius,
///     gradientType: .linear(
///         startPoint: CGPoint(x: 0.5, y: 0),
///         endPoint: CGPoint(x: 0.5, y: 1),
///         stops: stops
///     ),
///     tintColor: tintColor
/// )
/// .onTapGesture {
///     withAnimation(.easeInOut(duration: 0.5)) {
///         blurRadius = blurRadius == 20 ? 5 : 20
///         tintColor = tintColor == .purple ? .green : .purple
///     }
/// }
/// ```
public struct RealTimeVariableBlur: View, Animatable {
    // Animatable properties
    public var blurRadius: CGFloat
    public var scale: CGFloat

    /// Animatable color state (RGB + alpha as visibility)
    internal var colorState: AnimatableColorState

    // Non-animatable properties
    public var gradientType: BlurGradientType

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
        blurRadius: CGFloat = 20,
        scale: CGFloat = 1.0,
        gradientType: BlurGradientType = .linear(
            startPoint: CGPoint(x: 0.5, y: 0),
            endPoint: CGPoint(x: 0.5, y: 1),
            stops: BlurGradientType.defaultStops
        ),
        tintColor: UIColor? = nil,
        tintBlendMode: BlurBlendMode = .normal,
        blendOrder: TintBlendOrder = .auto
    ) {
        self.blurRadius = blurRadius
        self.scale = scale
        self.gradientType = gradientType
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
        RealTimeVariableBlurViewBridge(
            blurRadius: blurRadius,
            scale: scale,
            tintColor: colorState.uiColor(),
            tintBlendMode: tintBlendMode,
            blendOrder: blendOrder,
            gradientType: gradientType
        )
    }
}
