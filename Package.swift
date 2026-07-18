// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "ScenePrivacyCoverKit",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "ScenePrivacyCoverKit",
            targets: ["ScenePrivacyCoverKit"]
        )
    ],
    targets: [
        .target(name: "ScenePrivacyCoverKit"),
        .testTarget(
            name: "ScenePrivacyCoverKitTests",
            dependencies: ["ScenePrivacyCoverKit"]
        )
    ]
)
