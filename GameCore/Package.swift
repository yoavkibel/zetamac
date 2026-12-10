// swift-tools-version: 6.3
import PackageDescription

let package = Package(
    name: "GameCore",
    platforms: [.macOS(.v14), .iOS(.v17)],
    products: [.library(name: "GameCore", targets: ["GameCore"])],
    targets: [
        .target(name: "GameCore"),
        .testTarget(name: "GameCoreTests", dependencies: ["GameCore"]),
    ],
    swiftLanguageModes: [.v6]
)
