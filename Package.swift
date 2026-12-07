// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "AdvancedModMenu",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "ModCore", targets: ["ModCore"])
    ],
    targets: [
        // Lógica pura (sem UIKit/SpriteKit): compila e testa em Linux, macOS e iOS.
        .target(name: "ModCore", path: "Sources/ModCore"),
        .testTarget(
            name: "ModCoreTests",
            dependencies: ["ModCore"],
            path: "Tests/ModCoreTests"
        )
    ]
)
