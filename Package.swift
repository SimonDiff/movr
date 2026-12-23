// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "Undrag",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "UndragCore"),
        .executableTarget(name: "Undrag", dependencies: ["UndragCore"]),
        // The button in Finder's Preview pane and Quick Actions menu.
        .executableTarget(
            name: "UndragQuickAction",
            dependencies: ["UndragCore"],
            swiftSettings: [.unsafeFlags(["-application-extension"])],
            // App extensions start in the system's own main function.
            linkerSettings: [.unsafeFlags([
                "-Xlinker", "-e", "-Xlinker", "_NSExtensionMain",
                "-Xlinker", "-application_extension",
            ])]
        ),
        // The app that sits in Finder's toolbar.
        .executableTarget(name: "UndragToolbarButton", dependencies: ["UndragCore"]),
        .testTarget(name: "UndragCoreTests", dependencies: ["UndragCore"]),
    ]
)
