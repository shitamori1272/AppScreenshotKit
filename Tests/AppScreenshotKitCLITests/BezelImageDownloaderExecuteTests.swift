import Foundation
import Testing

@testable import AppScreenshotKitCLI

/// Runs `execute()` on real files, with the network and `hdiutil` replaced by mocks.
final class BezelImageDownloaderExecuteTests {
    private let firstURL = URL(string: "https://example.com/Bezel-First.dmg")!
    private let secondURL = URL(string: "https://example.com/Bezel-Second.dmg")!

    private let directory: URL
    private let output: URL
    private let session = URLSessionMock()
    private let dmgHandler = DMGHandlerMock()

    private var statusCodes: [URL: Int] = [:]
    private var contents = ["Bezel-First.dmg": "First/first.png", "Bezel-Second.dmg": "second.png"]

    init() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        self.directory = directory
        output = directory.appending(path: "output")

        session.dataHandler = { [unowned self] url in
            let response = HTTPURLResponse(
                url: url,
                statusCode: statusCodes[url] ?? 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (Data(), response)
        }
        dmgHandler.mountHandler = { [unowned self] dmgURL, handler in
            let name = dmgURL.lastPathComponent
            let pngDirectory = directory.appending(path: "\(name)/PNG")
            try write("new", to: pngDirectory.appending(path: contents[name]!))
            try handler([pngDirectory])
        }
    }

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    @Test func installsEveryBezel() async throws {
        try await execute()
        #expect(try installedFiles() == ["Bezel-First/First/first.png": "new", "Bezel-Second/second.png": "new"])
    }

    @Test func replacesDownloadedBezelsAndKeepsOthers() async throws {
        try install(["Bezel-First/removed.png", "Discontinued/old.png", "Discontinued/first.png"])

        try await execute()

        #expect(
            try installedFiles() == [
                "Bezel-First/First/first.png": "new",
                "Bezel-Second/second.png": "new",
                "Discontinued/old.png": "old",
            ]
        )
    }

    @Test(arguments: [403, 404, 410])
    func unavailableDownloadKeepsItsExistingBezels(statusCode: Int) async throws {
        try install(["Bezel-First/old.png", "Bezel-Second/old.png"])
        statusCodes[firstURL] = statusCode

        try await execute()

        #expect(try installedFiles() == ["Bezel-First/old.png": "old", "Bezel-Second/second.png": "new"])
    }

    @Test func missingRequiredDownloadKeepsExistingBezels() async throws {
        statusCodes[firstURL] = 404
        try await expectFailureKeepsExistingBezels(
            "Apple no longer offers these downloads:\n  https://example.com/Bezel-First.dmg",
            requiresEveryDownload: true
        )
    }

    @Test func selectsBezelsByName() throws {
        let iPadURL = URL(string: "https://example.com/Bezel-iPad-Pro-%28M5%29.dmg")!
        let urls = [firstURL, secondURL, iPadURL]

        #expect(try BezelImageDownloader.select([], from: urls) == urls)
        #expect(try BezelImageDownloader.select(["iPad-Pro-(M5)", "First"], from: urls) == [firstURL, iPadURL])
        let error = #expect(throws: CLIError.self) {
            try BezelImageDownloader.select(["First", "Third"], from: urls)
        }
        #expect(error?.message == "Unknown bezel: Third. Available bezels: First, Second, iPad-Pro-(M5)")
    }

    @Test func failsWhenEveryDownloadIsUnavailable() async throws {
        statusCodes = [firstURL: 403, secondURL: 403]
        try await expectFailureKeepsExistingBezels("Apple no longer offers any of the bezel downloads.")
    }

    @Test func serverErrorKeepsExistingBezels() async throws {
        statusCodes[secondURL] = 503
        try await expectFailureKeepsExistingBezels("Failed to download https://example.com/Bezel-Second.dmg: HTTP 503.")
        #expect(dmgHandler.mountCallCount == 1)
    }

    @Test func dmgWithoutPNGsKeepsExistingBezels() async throws {
        contents["Bezel-Second.dmg"] = "README.txt"
        try await expectFailureKeepsExistingBezels("No PNG bezels found in https://example.com/Bezel-Second.dmg.")
    }

    @Test func mountFailureKeepsExistingBezels() async throws {
        dmgHandler.mountHandler = { _, _ in throw CLIError(message: "mount failed") }
        try await expectFailureKeepsExistingBezels("mount failed")
    }

    private func expectFailureKeepsExistingBezels(
        _ message: String,
        requiresEveryDownload: Bool = false,
        sourceLocation: SourceLocation = #_sourceLocation
    ) async throws {
        try install(["Bezel-First/old.png", "Discontinued/old.png"])
        let error = await #expect(throws: (any Error).self, sourceLocation: sourceLocation) {
            try await self.execute(requiresEveryDownload: requiresEveryDownload)
        }
        #expect(error.map(String.init(describing:)) == message, sourceLocation: sourceLocation)
        #expect(
            try installedFiles() == ["Bezel-First/old.png": "old", "Discontinued/old.png": "old"],
            sourceLocation: sourceLocation
        )
    }

    private func execute(requiresEveryDownload: Bool = false) async throws {
        try await BezelImageDownloader(
            dmgURLs: [firstURL, secondURL],
            outputDirectoryURL: output,
            requiresEveryDownload: requiresEveryDownload,
            dmgHandler: { _ in dmgHandler },
            urlSession: session
        ).execute()
    }

    private func install(_ paths: [String]) throws {
        for path in paths {
            try write("old", to: output.appending(path: "AppleDesignResource/Bezels").appending(path: path))
        }
    }

    private func installedFiles() throws -> [String: String] {
        let bezels = output.appending(path: "AppleDesignResource/Bezels")
        var files: [String: String] = [:]
        for path in try FileManager.default.subpathsOfDirectory(atPath: bezels.path) where path.hasSuffix(".png") {
            files[path] = try String(contentsOf: bezels.appending(path: path), encoding: .utf8)
        }
        return files
    }

    private func write(_ contents: String, to url: URL) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try Data(contents.utf8).write(to: url)
    }
}
