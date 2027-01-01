import Foundation
import Testing

@testable import AppScreenshotKitCLI

/// Runs `execute()` on real files, with the network, `hdiutil`, and `unzip` replaced by mocks.
final class BezelImageDownloaderExecuteTests {
    private let rssURL = URL(string: "https://example.com/feed.rss")!
    private let sketchDMGURL = URL(string: "https://example.com/Sketch.dmg")!
    private let pngDMGURL = URL(string: "https://example.com/Bezel-New.dmg")!

    private let directory: URL
    private let output: URL
    private let session = URLSessionMock()
    private let dmgHandler = DMGHandlerMock()
    private let shell = ShellMock()

    private var statusCodes: [URL: Int] = [:]
    private var pngNames = ["New/new.png"]

    init() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        self.directory = directory
        output = directory.appending(path: "output")

        session.dataHandler = { [unowned self] url in
            let body = url == rssURL ? "<link>\(sketchDMGURL)</link>" : "dmg"
            let response = HTTPURLResponse(
                url: url,
                statusCode: statusCodes[url] ?? 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (Data(body.utf8), response)
        }
        dmgHandler.mountHandler = { [unowned self] dmgURL, handler in
            if dmgURL.lastPathComponent == sketchDMGURL.lastPathComponent {
                try handler([directory.appending(path: "Bezels.sketch")])
            } else {
                let pngDirectory = directory.appending(path: "dmg/PNG")
                try FileManager.default.createDirectory(at: pngDirectory, withIntermediateDirectories: true)
                for name in pngNames {
                    try write("new", to: pngDirectory.appending(path: name))
                }
                try handler([pngDirectory])
            }
        }
        shell.runHandler = { [unowned self] command in
            guard case .unzip(_, let unzipDirectory) = command else { return "" }
            let page = #"{"layers":[{"name":"Phone","layers":[{"name":"","image":{"_ref":"images/1.png"}}]}]}"#
            try write(page, to: unzipDirectory.appending(path: "pages/page.json"))
            try write("sketch", to: unzipDirectory.appending(path: "images/1.png"))
            return ""
        }
    }

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    @Test(arguments: [false, true])
    func installsEveryBezel(replacingExisting: Bool) async throws {
        if replacingExisting { try installOldBezel() }

        try await execute()

        #expect(try installedFiles() == ["Bezel-New/New/new.png": "new", "Sketch/Phone.png": "sketch"])
    }

    @Test func rssFailureKeepsExistingBezels() async throws {
        statusCodes[rssURL] = 500
        try await expectFailureKeepsExistingBezels("Failed to download https://example.com/feed.rss: HTTP 500.")
        #expect(dmgHandler.mountCallCount == 0)
    }

    @Test func httpErrorKeepsExistingBezels() async throws {
        statusCodes[pngDMGURL] = 404
        try await expectFailureKeepsExistingBezels("Failed to download https://example.com/Bezel-New.dmg: HTTP 404.")
        #expect(dmgHandler.mountCallCount == 1)
    }

    @Test func dmgWithoutPNGsKeepsExistingBezels() async throws {
        pngNames = ["README.txt"]
        try await expectFailureKeepsExistingBezels("No PNG bezels found in https://example.com/Bezel-New.dmg.")
    }

    @Test func mountFailureKeepsExistingBezels() async throws {
        dmgHandler.mountHandler = { _, _ in throw CLIError(message: "mount failed") }
        try await expectFailureKeepsExistingBezels("mount failed")
    }

    @Test func conversionFailureKeepsExistingBezels() async throws {
        shell.runHandler = { _ in throw CLIError(message: "unzip failed") }
        try await expectFailureKeepsExistingBezels("unzip failed")
    }

    private func expectFailureKeepsExistingBezels(
        _ message: String,
        sourceLocation: SourceLocation = #_sourceLocation
    ) async throws {
        try installOldBezel()
        let error = await #expect(throws: CLIError.self, sourceLocation: sourceLocation) { try await self.execute() }
        #expect(error?.message == message, sourceLocation: sourceLocation)
        #expect(try installedFiles() == ["Old/old.png": "old"], sourceLocation: sourceLocation)
    }

    private func execute() async throws {
        try await BezelImageDownloader(
            rssURL: rssURL,
            outputDirectoryURL: output,
            rssHandler: { RSSHandler(rssURL: $0, urlSession: session) },
            dmgHandler: { _ in dmgHandler },
            shell: { shell },
            urlSession: session,
            additionalDMGURLs: [pngDMGURL]
        ).execute()
    }

    private func installOldBezel() throws {
        try write("old", to: output.appending(path: "AppleDesignResource/Bezels/Old/old.png"))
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
