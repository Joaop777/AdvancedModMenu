// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "AdvancedModMenu",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "ModCore", targets: ["ModCore"]),
        .executable(name: "modcore-cli", targets: ["ModCoreCLI"])
    ],
    targets: [
        .target(name: "ModCore", path: "Sources/ModCore"),
        .executableTarget(
            name: "ModCoreCLI",
            dependencies: ["ModCore"],
            path: "Sources/ModCoreCLI"
        ),
        .testTarget(
            name: "ModCoreTests",
            dependencies: ["ModCore"],
            path: "Tests/ModCoreTests"
        )
    ]
)
