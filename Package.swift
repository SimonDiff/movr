// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "Movr",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "MovrCore"),
        .executableTarget(name: "Movr", dependencies: ["MovrCore"]),
        // The button in Finder's Preview pane and Quick Actions menu.
        .executableTarget(
            name: "MovrQuickAction",
            dependencies: ["MovrCore"],
            swiftSettings: [.unsafeFlags(["-application-extension"])],
            // App extensions start in the system's own main function.
            linkerSettings: [.unsafeFlags([
                "-Xlinker", "-e", "-Xlinker", "_NSExtensionMain",
                "-Xlinker", "-application_extension",
            ])]
        ),
        // The app that sits in Finder's toolbar.
        .executableTarget(name: "MovrToolbarButton", dependencies: ["MovrCore"]),
        .testTarget(name: "MovrCoreTests", dependencies: ["MovrCore"]),
    ]
)
