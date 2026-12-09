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
        // Reports and the tools to build your own, used with `import QuantumReports`
        // (it re-exports Quantum, so one import is enough).
        .library(name: "QuantumReports", targets: ["QuantumReports"]),
        // Example program: `swift run QuantumDemo`.
        .executable(name: "QuantumDemo", targets: ["QuantumDemo"]),
    ],
    targets: [
        .target(
            name: "Quantum",
            swiftSettings: swiftSettings,
            linkerSettings: [
                // `squareRoot()` lowers to libm's `sqrt` in debug builds on Linux.
                .linkedLibrary("m", .when(platforms: [.linux])),
            ],
        ),
        .target(
            name: "QuantumReports",
            dependencies: ["Quantum"],
            swiftSettings: swiftSettings,
        ),
        .executableTarget(
            name: "QuantumDemo",
            dependencies: ["QuantumReports"],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "QuantumTests",
            dependencies: ["Quantum"],
            swiftSettings: swiftSettings,
        ),
        .testTarget(
            name: "QuantumReportsTests",
            dependencies: ["QuantumReports"],
            swiftSettings: swiftSettings,
        ),
    ]
)
