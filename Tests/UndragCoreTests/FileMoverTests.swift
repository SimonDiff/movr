import XCTest
@testable import UndragCore

final class FileMoverTests: XCTestCase {
    private var root: URL!
    private var inbox: URL!
    private var target: URL!

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        inbox = try makeFolder("inbox")
        target = try makeFolder("target")
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: root)
    }

    func testMovesFilesAndFolders() throws {
        let file = try makeFile("inbox/a.txt", "a")
        let folder = try makeFolder("inbox/photos")
        try makeFile("inbox/photos/b.txt", "b")

        let result = move([file, folder])

        XCTAssertEqual(result.moved.count, 2)
        XCTAssertTrue(result.failures.isEmpty)
        XCTAssertEqual(read("target/a.txt"), "a")
        XCTAssertEqual(read("target/photos/b.txt"), "b")
        XCTAssertFalse(exists("inbox/a.txt"))
        XCTAssertFalse(exists("inbox/photos"))
    }

    func testKeepBothNumbersTheMovedItem() throws {
        let file = try makeFile("inbox/a.txt", "new")
        try makeFile("target/a.txt", "old")
        try makeFile("target/a 2.txt", "older")

        _ = move([file], onConflict: .keepBoth)

        XCTAssertEqual(read("target/a.txt"), "old")
        XCTAssertEqual(read("target/a 2.txt"), "older")
        XCTAssertEqual(read("target/a 3.txt"), "new")
    }

    func testKeepBothDoesNotSplitFolderNamesAtDots() throws {
        let folder = try makeFolder("inbox/v1.2")
        _ = try makeFolder("target/v1.2")

        _ = move([folder], onConflict: .keepBoth)

        XCTAssertTrue(exists("target/v1.2 2"))
    }

    func testSkipLeavesBothFilesAloneAndContinues() throws {
        let clash = try makeFile("inbox/a.txt", "new")
        let other = try makeFile("inbox/b.txt", "b")
        try makeFile("target/a.txt", "old")

        _ = move([clash, other], onConflict: .skip)

        XCTAssertEqual(read("inbox/a.txt"), "new")
        XCTAssertEqual(read("target/a.txt"), "old")
        XCTAssertEqual(read("target/b.txt"), "b")
    }

    func testStopLeavesTheRestInPlace() throws {
        let clash = try makeFile("inbox/a.txt", "new")
        let other = try makeFile("inbox/b.txt", "b")
        try makeFile("target/a.txt", "old")

        _ = move([clash, other], onConflict: .stop)

        XCTAssertTrue(exists("inbox/a.txt"))
        XCTAssertTrue(exists("inbox/b.txt"))
    }

    func testMovingToTheSameFolderDoesNothing() throws {
        let file = try makeFile("target/a.txt", "a")

        let result = move([file], onConflict: .keepBoth)

        XCTAssertTrue(result.moved.isEmpty)
        XCTAssertTrue(result.failures.isEmpty)
        XCTAssertEqual(read("target/a.txt"), "a")
    }

    func testRefusesToMoveAFolderIntoItself() throws {
        let child = try makeFolder("inbox/child")

        let result = FileMover().move([inbox], to: child) { _ in .stop }

        XCTAssertEqual(result.failures.count, 1)
        XCTAssertTrue(exists("inbox/child"))
    }

    func testReportsAMissingFileAndMovesTheRest() throws {
        let missing = root.appendingPathComponent("inbox/gone.txt")
        let file = try makeFile("inbox/a.txt", "a")

        let result = move([missing, file])

        XCTAssertEqual(result.failures.count, 1)
        XCTAssertEqual(read("target/a.txt"), "a")
    }

    // MARK: - Helpers

    private func move(_ sources: [URL], onConflict choice: ConflictChoice = .stop) -> MoveResult {
        FileMover().move(sources, to: target) { _ in choice }
    }

    private func makeFolder(_ path: String) throws -> URL {
        let url = root.appendingPathComponent(path)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @discardableResult
    private func makeFile(_ path: String, _ text: String) throws -> URL {
        let url = root.appendingPathComponent(path)
        try text.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    private func read(_ path: String) -> String? {
        try? String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    private func exists(_ path: String) -> Bool {
        FileManager.default.fileExists(atPath: root.appendingPathComponent(path).path)
    }
}
