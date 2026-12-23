import AppKit

/// Passes files from the parts of Undrag that live inside its bundle to Undrag itself,
/// so that asking for a folder and moving happen in one place.
///
/// The files travel on a private pasteboard. Asking macOS to open the files with Undrag
/// fails from the Preview pane button, which has to run in a sandbox.
public enum Handoff {
    private static let pasteboard = NSPasteboard(
        name: NSPasteboard.Name("app.undrag.handoff"))

    public static func sendToUndrag(_ files: [URL], completion: @escaping (Error?) -> Void) {
        pasteboard.clearContents()
        pasteboard.writeObjects(files as [NSURL])
        NSWorkspace.shared.openApplication(
            at: enclosingApp(of: Bundle.main.bundleURL),
            configuration: NSWorkspace.OpenConfiguration()
        ) { _, error in
            if error != nil { pasteboard.clearContents() }
            completion(error)
        }
    }

    /// The files waiting for Undrag, if it was opened to move some. Each request is returned once.
    public static func receive() -> [URL] {
        let options: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
        let files = pasteboard.readObjects(forClasses: [NSURL.self], options: options) as? [URL]
        pasteboard.clearContents()
        return files ?? []
    }

    /// The Undrag.app that contains `bundle`, which sits in Contents/PlugIns or Contents/Helpers.
    private static func enclosingApp(of bundle: URL) -> URL {
        bundle
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }
}
