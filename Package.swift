// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
    .treatAllWarnings(as: .error),
]

let package = Package(
    name: "HelpPages",
    defaultLocalization: "en-GB",
    platforms: [.macOS(.v27)],
    products: [
        .library(name: "HelpContent", targets: ["HelpContent"]),
        .library(name: "HelpViewer", targets: ["HelpViewer"]),
    ],
    targets: [
        .target(
            name: "HelpContent",
            exclude: ["README.md"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "HelpViewer",
            dependencies: ["HelpContent"],
            exclude: ["README.md"],
            resources: [.process("Localizable.xcstrings")],
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "HelpContentTests",
            dependencies: ["HelpContent"],
            resources: [.copy("Resources")],
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "HelpViewerTests",
            dependencies: ["HelpContent", "HelpViewer"],
            swiftSettings: sharedSwiftSettings,
        ),
    ]
)
