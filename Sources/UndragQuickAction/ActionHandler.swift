import AppKit
import UndragCore

/// Runs when "Move to…" is clicked in Finder's Preview pane or Quick Actions menu.
/// The name must match NSExtensionPrincipalClass in Resources/QuickAction-Info.plist.
@objc(ActionHandler)
final class ActionHandler: NSObject, NSExtensionRequestHandling {
    func beginRequest(with context: NSExtensionContext) {
        let providers = context.inputItems
            .compactMap { $0 as? NSExtensionItem }
            .flatMap { $0.attachments ?? [] }

        Task {
            var files: [URL] = []
            for provider in providers {
                if let file = await Self.fileURL(from: provider) { files.append(file) }
            }
            guard !files.isEmpty else {
                context.cancelRequest(withError: CocoaError(.fileNoSuchFile))
                return
            }
            Handoff.sendToUndrag(files) { error in
                // Finder replaces the selected files with whatever an action returns. Undrag moves
                // them itself, so end as "cancelled", which tells Finder to leave them alone.
                context.cancelRequest(withError: error ?? CocoaError(.userCancelled))
            }
        }
    }

    /// Finder describes each file by its type rather than sending its address.
    private static func fileURL(from provider: NSItemProvider) async -> URL? {
        guard let type = provider.registeredTypeIdentifiers.first else { return nil }
        return await withCheckedContinuation { continuation in
            _ = provider.loadInPlaceFileRepresentation(forTypeIdentifier: type) { url, isInPlace, _ in
                // Never pass on a temporary copy: moving that would leave the real file behind.
                continuation.resume(returning: isInPlace ? url : nil)
            }
        }
    }
}
