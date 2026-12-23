import AppKit
import UndragCore

/// Sits in Finder's toolbar. Clicking it opens this app, which hands Finder's
/// current selection to Undrag and quits.
final class ToolbarButton: NSObject, NSApplicationDelegate {
    private static let notAllowed = -1743  // errAEEventNotPermitted

    func applicationDidFinishLaunching(_ notification: Notification) {
        var error: NSDictionary?
        let script = NSAppleScript(source: """
            tell application "Finder"
                set addresses to {}
                repeat with selectedItem in (get selection)
                    set end of addresses to URL of selectedItem
                end repeat
                return addresses
            end tell
            """)
        let reply = script?.executeAndReturnError(&error)

        if let error {
            if error[NSAppleScript.errorNumber] as? Int == Self.notAllowed {
                explainPermission()
            } else {
                show("Undrag couldn't read Finder's selection.",
                     error[NSAppleScript.errorMessage] as? String ?? "")
            }
            return NSApp.terminate(nil)
        }

        let count = reply?.numberOfItems ?? 0
        let files = (0..<count).compactMap { index in
            reply?.atIndex(index + 1)?.stringValue.flatMap(URL.init(string:))
        }
        guard !files.isEmpty else {
            show("Nothing is selected.", "Select files or folders in Finder, then click Move to… again.")
            return NSApp.terminate(nil)
        }
        Handoff.sendToUndrag(files) { error in
            DispatchQueue.main.async {
                if let error { self.show("Undrag couldn't be opened.", error.localizedDescription) }
                NSApp.terminate(nil)
            }
        }
    }

    private func explainPermission() {
        let settings = "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation"
        let response = show(
            "Undrag isn't allowed to see what's selected in Finder.",
            "In System Settings > Privacy & Security > Automation, turn on Finder under Undrag.",
            buttons: ["Open System Settings", "Cancel"]
        )
        if response == .alertFirstButtonReturn, let url = URL(string: settings) {
            NSWorkspace.shared.open(url)
        }
    }

    @discardableResult
    private func show(
        _ title: String, _ text: String, buttons: [String] = ["OK"]
    ) -> NSApplication.ModalResponse {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = text
        buttons.forEach { alert.addButton(withTitle: $0) }
        NSApp.activate(ignoringOtherApps: true)
        alert.window.level = .modalPanel
        return alert.runModal()
    }
}

let app = NSApplication.shared
let delegate = ToolbarButton()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
