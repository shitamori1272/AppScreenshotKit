import AppScreenshotKit
import ImageIO
import SwiftUI
import Testing
import UniformTypeIdentifiers

@testable import AppScreenshotCore
@testable import AppScreenshotKitTestTools

@MainActor
@Suite
final class BezelRequirementTests {

    private let bezelURL: URL
    private let outputURL: URL
    private let exporter: AppScreenshotExporter

    init() throws {
        let rootURL = FileManager.default.temporaryDirectory.appending(
            path: "BezelRequirementTests-\(UUID().uuidString)"
        )
        bezelURL = rootURL.appending(path: "Custom Bezels")
        outputURL = rootURL.appending(path: "Output")
        try FileManager.default.createDirectory(at: bezelURL, withIntermediateDirectories: true)
        exporter = AppScreenshotExporter(option: .file(outputURL: outputURL))
        exporter.setAppleDesignResourceURL(bezelURL)
    }

    deinit {
        try? FileManager.default.removeItem(at: bezelURL.deletingLastPathComponent())
    }

    // MARK: - Without DeviceView

    @Test func unframedExportSucceedsWithEmptyDirectory() throws {
        let outputs = try exporter.export(Unframed.self)
        #expect(outputs.count == 1)
        #expect(try centerColor(of: outputs[0]) == .green)
        #expect(writtenFiles().count == 1)
    }

    @Test func unframedExportSucceedsWithoutDirectory() throws {
        try FileManager.default.removeItem(at: bezelURL)
        #expect(try exporter.export(Unframed.self).count == 1)
    }

    /// No finish of this model is called "Pink", so the bundled assets never contain the frame.
    @Test func unframedExportIgnoresMissingBundledFrame() throws {
        let exporter = AppScreenshotExporter(option: .file(outputURL: outputURL))
        #expect(try exporter.export(UnframedUnknownFinish.self).count == 1)
    }

    // MARK: - With DeviceView

    @Test func framedExportUsesAppleBezel() throws {
        try writeBezel(Framed.blackFileName)
        let outputs = try exporter.export(Framed.self)
        #expect(outputs.count == 1)
        #expect(try centerColor(of: outputs[0]) == .magenta)
    }

    @Test func framedExportNamesMissingFrameAndCustomDirectory() {
        expectMissingFrame(Framed.blackFileName, in: bezelURL) { try exporter.export(Framed.self) }
    }

    @Test func framedExportFailsWithoutDirectory() throws {
        try FileManager.default.removeItem(at: bezelURL)
        expectMissingFrame(Framed.blackFileName, in: bezelURL) { try exporter.export(Framed.self) }
    }

    @Test func framedExportNamesMissingFrameAndBundledDirectory() throws {
        let exporter = AppScreenshotExporter(option: .file(outputURL: outputURL))
        expectMissingFrame(
            "iPhone 16 Pro Max - Pink - Portrait.png",
            in: exporter.appleDesignResourceBezelURL
        ) { try exporter.export(FramedUnknownFinish.self) }
    }

    @Test func tiledExportFindsFrameOnAnyTile() {
        expectMissingFrame(Framed.blackFileName, in: bezelURL) { try exporter.export(FramedOnLastTile.self) }
    }

    // MARK: - Nested and conditional DeviceView

    @Test func nestedDeviceViewRequiresFrame() throws {
        expectMissingFrame(Framed.blackFileName, in: bezelURL) { try exporter.export(Nested.self) }
        try writeBezel(Framed.blackFileName)
        #expect(try centerColor(of: exporter.export(Nested.self)[0]) == .magenta)
    }

    @Test func hostedDeviceViewRequiresFrame() throws {
        expectMissingFrame(Framed.blackFileName, in: bezelURL) { try exporter.export(Hosted.self) }
        try writeBezel(Framed.blackFileName)
        #expect(try centerColor(of: exporter.export(Hosted.self)[0]) == .magenta)
    }

    /// Only the portrait branch contains a DeviceView, so the landscape frame is never required.
    @Test func conditionalDeviceViewRequiresOnlyRenderedFrames() throws {
        expectMissingFrame(Framed.blackFileName, in: bezelURL) { try exporter.export(Conditional.self) }
        try writeBezel(Framed.blackFileName)
        let outputs = try exporter.export(Conditional.self)
        #expect(try outputs.map { try centerColor(of: $0) } == [.green, .magenta])
    }

    // MARK: - Mixed batch

    @Test func mixedBatchFailsWithoutWritingFiles() throws {
        try writeBezel(Framed.blackFileName)
        expectMissingFrame("iPhone 16 Pro Max - White Titanium - Portrait.png", in: bezelURL) {
            try exporter.export(MixedFinishes.self)
        }
        #expect(writtenFiles().isEmpty)
    }

    // MARK: - Virtual bezels

    @Test func virtualBezelNeedsNoAssets() throws {
        let outputs = try Framed.export()
        #expect(outputs.count == 1)
        #expect(try centerColor(of: outputs[0]) == .green)
    }

    // MARK: - Helpers

    private func expectMissingFrame(
        _ fileName: String,
        in directory: URL,
        sourceLocation: SourceLocation = #_sourceLocation,
        export: () throws -> [AppScreenshotOutput]
    ) {
        do {
            let outputs = try export()
            Issue.record("Exported \(outputs.count) screenshots without \(fileName)", sourceLocation: sourceLocation)
        } catch {
            let message = error.localizedDescription
            #expect(message.contains("DeviceView"), sourceLocation: sourceLocation)
            #expect(message.contains(fileName), sourceLocation: sourceLocation)
            #expect(message.contains(directory.path(percentEncoded: false)), sourceLocation: sourceLocation)
        }
    }

    private func writtenFiles() -> [String] {
        let paths = FileManager.default.subpaths(atPath: outputURL.path(percentEncoded: false)) ?? []
        return paths.filter { $0.hasSuffix(".png") }
    }

    /// Writes an opaque magenta stand-in, which hides the screen so its use is visible in the output.
    private func writeBezel(_ fileName: String) throws {
        let context = try #require(Self.context(width: 147, height: 300))
        context.setFillColor(red: 1, green: 0, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 147, height: 300))
        let image = try #require(context.makeImage())
        let url = bezelURL.appending(path: fileName)
        let type = UTType.png.identifier as CFString
        let destination = try #require(CGImageDestinationCreateWithURL(url as CFURL, type, 1, nil))
        CGImageDestinationAddImage(destination, image, nil)
        try #require(CGImageDestinationFinalize(destination))
    }

    private enum SampledColor {
        case green
        case magenta
        case other
    }

    private func centerColor(of output: AppScreenshotOutput) throws -> SampledColor {
        let source = try #require(CGImageSourceCreateWithData(output.imageData as CFData, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        let center = try #require(
            image.cropping(to: CGRect(x: image.width / 2, y: image.height / 2, width: 1, height: 1))
        )
        let context = try #require(Self.context(width: 1, height: 1))
        context.draw(center, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        let pixel = try #require(context.data).assumingMemoryBound(to: UInt8.self)
        // Color matching shifts the channels slightly, so compare them with each other.
        let (red, green, blue) = (Int(pixel[0]), Int(pixel[1]), Int(pixel[2]))
        if green > red + 100, green > blue + 100 { return .green }
        if red > green + 100, blue > green + 100 { return .magenta }
        return .other
    }

    private static func context(width: Int, height: Int) -> CGContext? {
        CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
    }
}

private let screenColor = Color(red: 0, green: 1, blue: 0)

private let unknownFinish = AppScreenshotSize(
    device: AppScreenshotDevice(orientation: .portrait, color: .pink, model: .iPhone16ProMax),
    size: AppScreenshotSize.IPhone69InchModel.AppScreenshotSizeOption.w1320h2868
)

@AppScreenshot(.iPhone69Inch())
private struct Unframed: View {
    var body: some View { screenColor }
}

@AppScreenshot(unknownFinish)
private struct UnframedUnknownFinish: View {
    var body: some View { screenColor }
}

@AppScreenshot(.iPhone69Inch())
private struct Framed: View {
    static let blackFileName = "iPhone 16 Pro Max - Black Titanium - Portrait.png"

    var body: some View { DeviceView { screenColor } }
}

@AppScreenshot(unknownFinish)
private struct FramedUnknownFinish: View {
    var body: some View { DeviceView { screenColor } }
}

@AppScreenshot(.iPhone69Inch(), options: .tiles(2))
private struct FramedOnLastTile: View {
    var body: some View {
        HStack(spacing: 0) {
            screenColor
            DeviceView { screenColor }
        }
    }
}

@AppScreenshot(
    .iPhone69Inch(model: .iPhone16ProMax(color: .blackTitanium)),
    .iPhone69Inch(model: .iPhone16ProMax(color: .whiteTitanium))
)
private struct MixedFinishes: View {
    var body: some View { DeviceView { screenColor } }
}

/// The DeviceView sits behind a custom view, type erasure, and a container that builds its content during layout.
@AppScreenshot(.iPhone69Inch())
private struct Nested: View {
    var body: some View {
        GeometryReader { proxy in
            Card().frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private struct Card: View {
        var body: some View {
            ZStack {
                Color.white
                AnyView(DeviceView { screenColor })
            }
        }
    }
}

@AppScreenshot(
    .iPhone69Inch(model: .iPhone16ProMax(orientation: .landscape), size: .w2868h1320),
    .iPhone69Inch()
)
private struct Conditional: View {
    @Environment(\.appScreenshotEnvironment) private var screenshot

    var body: some View {
        if screenshot.device.orientation == .portrait {
            DeviceView { screenColor }
        } else {
            screenColor
        }
    }
}

/// The DeviceView is in a separate hosting controller, as when an app embeds SwiftUI in UIKit or AppKit.
@AppScreenshot(.iPhone69Inch())
private struct Hosted: View {
    var body: some View { HostingController() }

    #if canImport(UIKit)
        private struct HostingController: UIViewControllerRepresentable {
            func makeUIViewController(context: Context) -> UIViewController {
                UIHostingController(rootView: DeviceView { screenColor })
            }

            func updateUIViewController(_ controller: UIViewController, context: Context) {}
        }
    #elseif canImport(AppKit)
        private struct HostingController: NSViewControllerRepresentable {
            func makeNSViewController(context: Context) -> NSViewController {
                NSHostingController(rootView: DeviceView { screenColor })
            }

            func updateNSViewController(_ controller: NSViewController, context: Context) {}
        }
    #endif
}
