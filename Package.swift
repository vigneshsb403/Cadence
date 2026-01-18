// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Cadence",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Cadence", targets: ["Cadence"]),
        .library(name: "CadenceCore", targets: ["CadenceCore"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-log", from: "1.8.0"),
    ],
    targets: [
        // Core business logic
        .target(
            name: "CadenceCore",
            dependencies: [
                .product(name: "Logging", package: "swift-log"),
            ],
            swiftSettings: [
                .enableUpcomingFeature("StrictConcurrency")
            ]
        ),

        // macOS app
        .executableTarget(
            name: "Cadence",
            dependencies: [
                "CadenceCore",
                .product(name: "Logging", package: "swift-log"),
            ],
            exclude: ["Resources"],
            swiftSettings: [
                .enableUpcomingFeature("StrictConcurrency")
            ]
        ),

        // Tests
        .testTarget(
            name: "CadenceTests",
            dependencies: ["CadenceCore"]
        ),
    ]
)
