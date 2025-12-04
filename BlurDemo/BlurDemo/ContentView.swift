//
//  ContentView.swift
//  BlurDemo
//
//  Created by EZOU on 2025/12/8.
//

import SwiftUI
import BlurView

// MARK: - ContentView

struct ContentView: View {
    // Animation state
    @State private var blurRadius: CGFloat = 10
    @State private var scale: CGFloat = 0.25
    @State private var baseTintColor: UIColor? = nil  // Base color (alpha will be applied separately)
    @State private var gradientType: BlurGradientType = .linear(
        startPoint: CGPoint(x: 0.5, y: 0),
        endPoint: CGPoint(x: 0.5, y: 1),
        stops: [
            .init(location: 0, intensity: 1),
            .init(location: 1, intensity: 0)
        ]
    )
    @State private var blendMode: BlurBlendMode = .normal

    @State private var blueCircleFloat: CGSize = .zero
    @State private var redCircleFloat: CGSize = .zero

    /// Computed tint color with alpha applied
    private var tintColor: UIColor? {
        baseTintColor?.withAlphaComponent(0.3)
    }

    // Drag state - using GestureState for smooth dragging
    @State private var systemBlurOffset: CGSize = .init(width: -80, height: 0)
    @State private var variableBlurOffset: CGSize = .init(width: 80, height: 0)
    @GestureState private var systemDragOffset: CGSize = .zero
    @GestureState private var variableDragOffset: CGSize = .zero

    var body: some View {
        ZStack {
            // Background content
            LinearGradient(
                colors: [
                    Color(red: 0x1a/255.0, green: 0x1a/255.0, blue: 0x2e/255.0),
                    Color(red: 0x16/255.0, green: 0x21/255.0, blue: 0x3e/255.0),
                    Color(red: 0x0f/255.0, green: 0x34/255.0, blue: 0x60/255.0)
                ],
                startPoint: .top,
                endPoint: .bottom,
            )
            .ignoresSafeArea()

            VStack {
                Text("SwiftUI Animation Test")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.top, 60)

                Text("Tap blur views or use controls")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))

                Spacer()

                ZStack(alignment: .center) {
                    Circle().fill(.blue).frame(width: 220.0).offset(x: 100.0 + blueCircleFloat.width, y: 30.0 + blueCircleFloat.height)
                    Circle().fill(.red).frame(width: 190.0).offset(x: -80.0 + redCircleFloat.width, y: -50.0 + redCircleFloat.height)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 300.0)
                .onAppear {
                    withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                        blueCircleFloat = CGSize(width: 18, height: -10.0)
                        redCircleFloat = CGSize(width: -14, height: 19.0)
                    }
                }

                Spacer()

                // Controls
                VStack(spacing: 12) {
                    // Blur Radius
                    HStack {
                        Text("Blur: \(Int(blurRadius))")
                            .foregroundColor(.white)
                            .frame(width: 80, alignment: .leading)
                        Slider(value: $blurRadius, in: 0...30)
                    }

                    // Scale
                    HStack {
                        Text("Scale: \(String(format: "%.2f", scale))")
                            .foregroundColor(.white)
                            .frame(width: 80, alignment: .leading)
                        Slider(value: $scale, in: 0.1...1.0)
                    }

                    // Tint Color Picker
                    HStack(spacing: 8) {
                        Text("Tint:")
                            .foregroundColor(.white)
                        ForEach([nil, UIColor.white, UIColor.systemBlue, UIColor.systemRed, UIColor.systemGreen, UIColor.systemPurple], id: \.self) { color in
                            ZStack {
                                Circle()
                                    .foregroundColor(color.map { Color($0) } ?? Color.clear)
                                Circle()
                                    .strokeBorder(baseTintColor == color ? Color.white : Color.clear, lineWidth: 2)
                                if color == nil {
                                    Image(systemName: "xmark")
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(width: 28, height: 28)
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    baseTintColor = color
                                }
                            }
                        }
                    }

                    // Blend Mode Picker
                    HStack(spacing: 8) {
                        Text("Blend:")
                            .foregroundColor(.white)
                        ForEach([BlurBlendMode.normal, .colorDodge, .multiply, .screen, .overlay], id: \.self) { mode in
                            Text(blendModeLabel(mode))
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 4)
                                .background(blendMode == mode ? Color.white : Color.white.opacity(0.2))
                                .foregroundColor(blendMode == mode ? .black : .white)
                                .cornerRadius(6)
                                .onTapGesture {
                                    blendMode = mode
                                }
                        }
                    }

                    HStack {
                        Button("Randomize\nw/o Animation") {
                            blurRadius = CGFloat.random(in: 5...25)
                            scale = CGFloat.random(in: 0.2...0.8)
                        }
                        .buttonStyle(.bordered)
                        Button("Randomize with Animation") {
                            withAnimation(.spring(duration: 0.6)) {
                                blurRadius = CGFloat.random(in: 5...25)
                                scale = CGFloat.random(in: 0.2...0.8)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(16)
                .padding()
            }

            // RealTimeBlur - uniform blur effect
            RealTimeBlur(
                blurRadius: blurRadius,
                scale: scale,
                tintColor: tintColor,
                tintBlendMode: blendMode
            )
            .frame(width: 120, height: 120)
            .cornerRadius(20)
            .overlay(
                Text("Uniform")
                    .font(.caption.bold())
                    .foregroundColor(.white)
            )
            .shadow(radius: 5)
            .offset(
                x: systemBlurOffset.width + systemDragOffset.width,
                y: systemBlurOffset.height + systemDragOffset.height
            )
            .gesture(
                DragGesture()
                    .updating($systemDragOffset) { value, state, _ in
                        state = value.translation
                    }
                    .onEnded { value in
                        systemBlurOffset = CGSize(
                            width: systemBlurOffset.width + value.translation.width,
                            height: systemBlurOffset.height + value.translation.height
                        )
                    }
            )

            // RealTimeVariableBlur - gradient blur effect
            RealTimeVariableBlur(
                blurRadius: blurRadius,
                scale: scale,
                gradientType: gradientType,
                tintColor: tintColor,
                tintBlendMode: blendMode
            )
            .frame(width: 120, height: 160)
            .cornerRadius(20)
            .overlay(
                Text("Variable")
                    .font(.caption.bold())
                    .foregroundColor(.white)
            )
            .shadow(radius: 5)
            .offset(
                x: variableBlurOffset.width + variableDragOffset.width,
                y: variableBlurOffset.height + variableDragOffset.height
            )
            .gesture(
                DragGesture()
                    .updating($variableDragOffset) { value, state, _ in
                        state = value.translation
                    }
                    .onEnded { value in
                        variableBlurOffset = CGSize(
                            width: variableBlurOffset.width + value.translation.width,
                            height: variableBlurOffset.height + value.translation.height
                        )
                    }
            )
        }
    }
}

// MARK: - Helper Functions

private func blendModeLabel(_ mode: BlurBlendMode) -> String {
    switch mode {
    case .normal: return "Normal"
    case .colorDodge: return "Dodge"
    case .colorBurn: return "Burn"
    case .multiply: return "Multiply"
    case .screen: return "Screen"
    case .overlay: return "Overlay"
    case .softLight: return "Soft"
    case .hardLight: return "Hard"
    case .darken: return "Darken"
    case .lighten: return "Lighten"
    case .difference: return "Diff"
    case .exclusion: return "Excl"
    }
}

#Preview {
    ContentView()
}
