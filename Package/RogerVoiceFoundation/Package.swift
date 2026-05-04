// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "RogerVoiceFoundation",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "RogerVoiceFoundation",
            targets: ["RogerVoiceFoundation"]),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "RogerVoiceFoundation"
        ),
        .testTarget(
            name: "RogerVoiceFoundationTests",
            dependencies: ["RogerVoiceFoundation"]
        ),
    ],
    swiftLanguageModes: [.version("5.9")]
)
