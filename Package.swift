// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "Quantum",
    products: [
        // The simulator, used with `import Quantum`.
        .library(name: "Quantum", targets: ["Quantum"]),
        // Example program: `swift run QuantumDemo`.
        .executable(name: "QuantumDemo", targets: ["QuantumDemo"]),
    ],
    targets: [
        .target(
            name: "Quantum",
            swiftSettings: swiftSettings,
        ),
        .executableTarget(
            name: "QuantumDemo",
            dependencies: ["Quantum"],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "QuantumTests",
            dependencies: ["Quantum"],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "QuantumDemoTests",
            dependencies: ["QuantumDemo", "Quantum"],
            swiftSettings: swiftSettings,
        ),
    ]
)
