import Foundation

/// What to do when the destination already has an item with the same name.
public enum ConflictChoice {
    case keepBoth
    case skip
    case stop
}

public struct MoveFailure {
    public let source: URL
    public let message: String
}

public struct MoveResult {
    public var moved: [URL] = []
    public var failures: [MoveFailure] = []
}

/// Moves files and folders into a folder. Never overwrites an existing item.
public struct FileMover {
    private let fileManager = FileManager.default

    public init() {}

    public func move(
        _ sources: [URL],
        to folder: URL,
        onConflict: (URL) -> ConflictChoice
    ) -> MoveResult {
        var result = MoveResult()

        for source in sources {
            // Already there: nothing to do.
            if samePath(source.deletingLastPathComponent(), folder) { continue }

            if isInside(folder, source) {
                result.failures.append(MoveFailure(
                    source: source,
                    message: "A folder can't be moved into itself."
                ))
                continue
            }

            var destination = folder.appendingPathComponent(source.lastPathComponent)
            if fileManager.fileExists(atPath: destination.path) {
                switch onConflict(source) {
                case .keepBoth: destination = availableURL(for: source, in: folder)
                case .skip: continue
                case .stop: return result
                }
            }

            do {
                try coordinatedMove(from: source, to: destination)
                result.moved.append(destination)
            } catch {
                result.failures.append(MoveFailure(
                    source: source,
                    message: error.localizedDescription
                ))
            }
        }
        return result
    }

    /// File coordination keeps iCloud Drive and open documents in step with the move.
    private func coordinatedMove(from source: URL, to destination: URL) throws {
        let coordinator = NSFileCoordinator()
        var coordinationError: NSError?
        var moveError: Error?

        coordinator.coordinate(
            writingItemAt: source, options: .forMoving,
            writingItemAt: destination, options: .forReplacing,
            error: &coordinationError
        ) { from, to in
            do {
                // Fails, rather than overwrites, if something is already at `to`.
                try fileManager.moveItem(at: from, to: to)
                coordinator.item(at: from, didMoveTo: to)
            } catch {
                moveError = error
            }
        }
        if let error = moveError ?? coordinationError { throw error }
    }

    /// "Report.pdf" becomes "Report 2.pdf", then "Report 3.pdf", as in Finder.
    private func availableURL(for source: URL, in folder: URL) -> URL {
        let values = try? source.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey])
        let isPlainFolder = values?.isDirectory == true && values?.isPackage != true
        let ext = isPlainFolder ? "" : source.pathExtension
        let base = ext.isEmpty
            ? source.lastPathComponent
            : source.deletingPathExtension().lastPathComponent

        var number = 2
        while true {
            let name = ext.isEmpty ? "\(base) \(number)" : "\(base) \(number).\(ext)"
            let candidate = folder.appendingPathComponent(name)
            if !fileManager.fileExists(atPath: candidate.path) { return candidate }
            number += 1
        }
    }

    private func components(_ url: URL) -> [String] {
        url.resolvingSymlinksInPath().standardizedFileURL.pathComponents
    }

    private func samePath(_ a: URL, _ b: URL) -> Bool {
        components(a) == components(b)
    }

    /// True if `folder` is `item`, or sits somewhere below it.
    private func isInside(_ folder: URL, _ item: URL) -> Bool {
        // Moving a symlink moves the link, not the folder it points to.
        let isLink = (try? item.resourceValues(forKeys: [.isSymbolicLinkKey]))?.isSymbolicLink
        if isLink == true { return false }
        return components(folder).starts(with: components(item))
    }
}
