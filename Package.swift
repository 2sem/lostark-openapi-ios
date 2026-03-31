// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LostArkAPI",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "LostArkAPI", targets: ["LostArkAPI"]),
    ],
    targets: [
        .target(
            name: "LostArkAPI",
            path: "Sources/LostArkAPI"
        ),
        .testTarget(
            name: "LostArkAPITests",
            dependencies: ["LostArkAPI"],
            path: "Tests/LostArkAPITests"
        ),
    ]
)
