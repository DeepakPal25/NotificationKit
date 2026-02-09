// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "NotificationKitDemo",
    platforms: [.iOS(.v17), .macOS(.v14)],
    dependencies: [
        .package(path: "../")
    ],
    targets: [
        .executableTarget(
            name: "NotificationKitDemo",
            dependencies: ["NotificationKit"],
            path: "NotificationKitDemo"
        )
    ]
)
