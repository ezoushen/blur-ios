// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "BlurView",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "BlurView",
            targets: ["BlurView"]
        ),
    ],
    targets: [
        .target(
            name: "BlurView",
            dependencies: [],
            path: "Sources/BlurView"
        ),
        .testTarget(
            name: "BlurViewTests",
            dependencies: ["BlurView"],
            path: "Tests/BlurViewTests"
        ),
    ]
)
