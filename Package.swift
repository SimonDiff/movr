// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "Movr",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "MovrCore"),
        .executableTarget(name: "Movr", dependencies: ["MovrCore"]),
        .testTarget(name: "MovrCoreTests", dependencies: ["MovrCore"]),
    ]
)
