import AppKit
import SwiftUI

/// Shown when Undrag is opened. Explains where "Move to…" is and how to change it.
final class SetupWindow: NSObject, NSWindowDelegate {
    var onClose: () -> Void = {}
    private var window: NSWindow?

    var isVisible: Bool { window != nil }

    func show() {
        if window == nil {
            let window = NSWindow(contentViewController: NSHostingController(rootView: SetupView()))
            window.title = "Undrag"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.center()
            self.window = window
        }
        // Undrag normally has no Dock icon or menus. It needs both while this window is open.
        NSApp.setActivationPolicy(.regular)
        NSApp.mainMenu = Self.menu()
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func windowWillClose(_ notification: Notification) {
        window = nil
        NSApp.setActivationPolicy(.accessory)
        onClose()
    }

    private static func menu() -> NSMenu {
        let appMenu = NSMenu()
        appMenu.addItem(
            withTitle: "Close Window", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        appMenu.addItem(
            withTitle: "Quit Undrag", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let menu = NSMenu()
        let item = NSMenuItem()
        item.submenu = appMenu
        menu.addItem(item)
        return menu
    }
}

private struct SetupView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(spacing: 14) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: 56, height: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Move files from Finder").font(.title2.bold())
                    Text("Select files or folders, then use “Move to…” in any of these ways.")
                        .foregroundColor(.secondary)
                }
            }

            Way(
                symbol: "keyboard",
                title: "Keyboard shortcut",
                text: "Press ⌃⌘M in Finder. To change it, open Files and Folders under Services "
                    + "and double-click the shortcut next to “Move to…”.",
                button: "Keyboard Settings…"
            ) {
                openSettings("com.apple.Keyboard-Settings.extension?Services")
            }

            Way(
                symbol: "sidebar.right",
                title: "Preview pane",
                text: "In Finder, choose View > Show Preview. The button is at the bottom of the pane. "
                    + "To turn it on or off, choose More… > Customize… there."
            )

            Way(
                symbol: "macwindow",
                title: "Finder toolbar",
                text: "Click Show Button, then hold ⌘ and drag “Move to…” into the toolbar of a "
                    + "Finder window. Allow access to Finder the first time you use it. "
                    + "To remove it, hold ⌘ and drag it out.",
                button: "Show Button"
            ) {
                NSWorkspace.shared.activateFileViewerSelecting([toolbarButton])
            }

            Way(
                symbol: "cursorarrow.click.2",
                title: "Right-click menu",
                text: "“Move to…” is near the bottom, or under Services. You can turn it off in the "
                    + "same place as the shortcut."
            )
        }
        .padding(28)
        .frame(width: 560)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var toolbarButton: URL {
        Bundle.main.bundleURL.appendingPathComponent("Contents/Helpers/Move to….app")
    }

    private func openSettings(_ pane: String) {
        guard let url = URL(string: "x-apple.systempreferences:\(pane)") else { return }
        NSWorkspace.shared.open(url)
    }
}

private struct Way: View {
    let symbol: String
    let title: String
    let text: String
    var button: String?
    var action: () -> Void = {}

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundColor(.accentColor)
                .frame(width: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(text)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let button {
                    Button(button, action: action).padding(.top, 4)
                }
            }
        }
    }
}
