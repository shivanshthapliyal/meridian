// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Meridian",
    platforms: [.macOS(.v26)],
    targets: [
        .executableTarget(
            name: "Meridian",
            path: "Sources/Meridian",
            swiftSettings: [
                .swiftLanguageMode(.v5)
            ]
        )
    ]
)
