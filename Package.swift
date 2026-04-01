// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Meridian",
    platforms: [.macOS(.v26)],
    dependencies: [],
    targets: [
        .target(
            name: "MeridianCore",
            path: "Sources/MeridianCore",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .executableTarget(
            name: "Meridian",
            dependencies: ["MeridianCore"],
            path: "Sources/Meridian",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
