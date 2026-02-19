// swift-tools-version: 5.7
//
//  Package.swift
//  SwiftUINavigationPilot - SPM Ready Version
//

import PackageDescription

let package = Package(
    name: "SwiftNavCore",
    platforms: [
        .iOS(.v15),
        .macOS(.v11)
    ],
    products: [
        .library(
            name: "SwiftNavCore",
            targets: ["SwiftNavCore"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "SwiftNavCore",
            dependencies: [],
            path: "Sources/SwiftNavCore",
            linkerSettings: [
                .linkedFramework("UIKit", .when(platforms: [.iOS]))
            ]
        ),
        .testTarget(
            name: "SwiftNavCoreTests",
            dependencies: ["SwiftNavCore"],
            path: "Tests/SwiftNavCoreTests"
        ),
    ]
)
