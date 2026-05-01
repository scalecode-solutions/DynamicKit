// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DynamicKit",
    platforms: [
        .iOS(.v18),
        .macOS(.v15),
        .visionOS(.v2)
    ],
    products: [
        .library(
            name: "DynamicKit",
            targets: ["DynamicKit"]
        ),
    ],
    targets: [
        .target(
            name: "DynamicKit",
            resources: [
                .process("Shaders")
            ]
        ),
        .testTarget(
            name: "DynamicKitTests",
            dependencies: ["DynamicKit"]
        ),
    ]
)
