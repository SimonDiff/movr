import AppKit
import UndragCore

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var pending: [[URL]] = []
    private var isBusy = false
    private let setup = SetupWindow()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.servicesProvider = self
        setup.onClose = { [weak self] in self?.quitWhenIdle() }

        // False when macOS starts Undrag for the service rather than because it was opened.
        let isOpened = notification.userInfo?[NSApplication.launchIsDefaultUserInfoKey] as? Bool
        if isOpened ?? true { opened() } else { quitWhenIdle() }
    }

    /// Undrag was opened again while it was already running.
    func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows: Bool) -> Bool {
        opened()
        return false
    }

    /// Opened either by one of its own buttons in Finder, with files to move, or by the user.
    private func opened() {
        let files = Handoff.receive()
        if !files.isEmpty {
            enqueue(files)
        } else if !isBusy {
            setup.show()
        }
    }

    /// Called by macOS when "Move to…" is chosen in Finder.
    /// The name must match NSMessage in Resources/Info.plist.
    @objc func moveTo(
        _ pasteboard: NSPasteboard,
        userData: String,
        error: AutoreleasingUnsafeMutablePointer<NSString>
    ) {
        let options: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
        let urls = pasteboard.readObjects(forClasses: [NSURL.self], options: options) as? [URL]
        guard let urls, !urls.isEmpty else {
            error.pointee = "No files were selected."
            return
        }
        enqueue(urls)
    }

    private func enqueue(_ urls: [URL]) {
        guard !urls.isEmpty else { return }
        // filePathURL turns Finder's file-reference URLs into ordinary paths.
        pending.append(urls.map { ($0 as NSURL).filePathURL ?? $0 })
        // Finder waits for the calling method, so return first and show the folder picker after.
        perform(#selector(handlePending), with: nil, afterDelay: 0)
    }

    /// Undrag doesn't stay in the background: macOS starts it again when it's needed.
    /// The short wait lets a request that is already on its way arrive first.
    private func quitWhenIdle() {
        let quit = #selector(quitIfIdle)
        NSObject.cancelPreviousPerformRequests(withTarget: self, selector: quit, object: nil)
        perform(quit, with: nil, afterDelay: 10)
    }

    @objc private func quitIfIdle() {
        if !isBusy, pending.isEmpty, !setup.isVisible { NSApp.terminate(nil) }
    }

    @objc private func handlePending() {
        guard !isBusy else { return }
        isBusy = true
        defer {
            isBusy = false
            quitWhenIdle()
        }
        while !pending.isEmpty {
            chooseFolderAndMove(pending.removeFirst())
        }
    }

    private func chooseFolderAndMove(_ sources: [URL]) {
        NSApp.activate(ignoringOtherApps: true)

        let what = sources.count == 1
            ? "“\(displayName(sources[0]))”"
            : "\(sources.count) items"
        let panel = NSOpenPanel()
        panel.message = "Move \(what) to:"
        panel.prompt = "Move"
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.level = .modalPanel
        guard panel.runModal() == .OK, let folder = panel.url else { return }

        let result = FileMover().move(sources, to: folder) { source in
            self.askAboutConflict(source, in: folder)
        }
        if !result.failures.isEmpty { report(result.failures) }
    }

    private func askAboutConflict(_ source: URL, in folder: URL) -> ConflictChoice {
        let alert = NSAlert()
        alert.messageText =
            "“\(displayName(source))” already exists in “\(displayName(folder))”."
        alert.informativeText = "Keep Both adds a number to the name of the item you're moving."
        alert.addButton(withTitle: "Keep Both")
        alert.addButton(withTitle: "Skip")
        alert.addButton(withTitle: "Stop")
        switch show(alert) {
        case .alertFirstButtonReturn: return .keepBoth
        case .alertSecondButtonReturn: return .skip
        default: return .stop
        }
    }

    private func report(_ failures: [MoveFailure]) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = failures.count == 1
            ? "“\(displayName(failures[0].source))” couldn't be moved."
            : "\(failures.count) items couldn't be moved."
        var lines = failures.prefix(5).map { "\(displayName($0.source)): \($0.message)" }
        if failures.count > 5 { lines.append("…and \(failures.count - 5) more.") }
        alert.informativeText = lines.joined(separator: "\n")
        _ = show(alert)
    }

    private func show(_ alert: NSAlert) -> NSApplication.ModalResponse {
        NSApp.activate(ignoringOtherApps: true)
        alert.window.level = .modalPanel
        return alert.runModal()
    }

    private func displayName(_ url: URL) -> String {
        FileManager.default.displayName(atPath: url.path)
    }
}
