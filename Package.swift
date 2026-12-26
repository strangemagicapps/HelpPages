// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// Do not add `.treatAllWarnings(as: .error)`. Xcode 26 hides the warnings of
// the packages that an app uses, and the two options together stop the build of
// the app. The CI workflow treats warnings as errors.
let sharedSwiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ApproachableConcurrency"),
]

let package = Package(
    name: "HelpPages",
    defaultLocalization: "en-GB",
    platforms: [.macOS(.v26)],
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
            resources: [.copy("Fixtures")],
            swiftSettings: sharedSwiftSettings,
        ),
        .testTarget(
            name: "HelpViewerTests",
            dependencies: ["HelpContent", "HelpViewer"],
            swiftSettings: sharedSwiftSettings,
        ),
    ]
)
