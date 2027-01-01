import AppScreenshotKit
import AppScreenshotKitTestTools
import Foundation
import SwiftUI
import Testing

@MainActor
struct DefaultFileNameTests {
    @Test func colorsAndOrientations() throws {
        #expect(
            try exportedPaths(ColorBatch.self) == [
                "en_US/iPhone_6_3_inch/iPhone 18 Pro-ColorBatch-Black-Landscape.png",
                "en_US/iPhone_6_3_inch/iPhone 18 Pro-ColorBatch-Black-Portrait.png",
                "en_US/iPhone_6_3_inch/iPhone 18 Pro-ColorBatch-Silver-Landscape.png",
                "en_US/iPhone_6_3_inch/iPhone 18 Pro-ColorBatch-Silver-Portrait.png",
            ]
        )
    }

    @Test func modelsInTheSameSizeClass() throws {
        #expect(
            try exportedPaths(ModelBatch.self) == [
                "en_US/iPad_11_inch/iPad Air 11 (M4)-ModelBatch-Blue-Portrait.png",
                "en_US/iPad_11_inch/iPad Pro (M5) 11-ModelBatch-Silver-Portrait.png",
                "en_US/iPhone_6_3_inch/iPhone 16-ModelBatch-Black-Portrait.png",
                "en_US/iPhone_6_3_inch/iPhone 17-ModelBatch-Black-Portrait.png",
                "en_US/iPhone_6_9_inch/ModelBatch.png",
            ]
        )
    }

    @Test func sizesOfTheSameDevice() throws {
        #expect(
            try exportedPaths(SizeBatch.self) == [
                "en_US/iPad_11_inch/iPad Pro (M5) 11-SizeBatch-Silver-Portrait-1668x2388.png",
                "en_US/iPad_11_inch/iPad Pro (M5) 11-SizeBatch-Silver-Portrait-1668x2420.png",
                "en_US/iPhone_6_3_inch/iPhone 18 Pro-SizeBatch-Black-Portrait-1179x2556.png",
                "en_US/iPhone_6_3_inch/iPhone 18 Pro-SizeBatch-Black-Portrait-1206x2622.png",
                "en_US/iPhone_6_3_inch/iPhone 18 Pro-SizeBatch-Silver-Portrait.png",
            ]
        )
    }

    @Test func tilesAndLocales() throws {
        let expected = ["en_US", "ja_JP"].flatMap { locale in
            ["Black", "Silver"].flatMap { color in
                (0..<2).map { "\(locale)/iPhone_6_3_inch/iPhone 18 Pro-TileBatch-\(color)-Portrait-\($0).png" }
            }
        }
        #expect(try exportedPaths(TileBatch.self) == expected)
    }

    @Test func configurationOrderDoesNotChangeTheFileOfAnImage() throws {
        let files = try exportedFiles(Forward.OrderBatch.self)
        #expect(files.count == 3)
        #expect(try exportedFiles(Reversed.OrderBatch.self) == files)
    }

    @Test func distinctPathsStayUnchanged() throws {
        #expect(
            try exportedPaths(DistinctBatch.self) == [
                "en_US/iPad_11_inch/DistinctBatch-0.png",
                "en_US/iPad_11_inch/DistinctBatch-1.png",
                "en_US/iPad_11_inch/iPad Air 11 (M4)-DistinctBatch-Blue-Portrait-0.png",
                "en_US/iPad_11_inch/iPad Air 11 (M4)-DistinctBatch-Blue-Portrait-1.png",
                "en_US/iPhone_5_4_inch/DistinctBatch-Night Sky-Portrait-0.png",
                "en_US/iPhone_5_4_inch/DistinctBatch-Night Sky-Portrait-1.png",
                "en_US/iPhone_6_3_inch/DistinctBatch-0.png",
                "en_US/iPhone_6_3_inch/DistinctBatch-1.png",
                "en_US/iPhone_7_6_inch/DistinctBatch-Night Sky-Portrait-0.png",
                "en_US/iPhone_7_6_inch/DistinctBatch-Night Sky-Portrait-1.png",
                "en_US/iPhone_7_6_inch/DistinctBatch-Night Sky-Portrait-PartiallyOpen-0.png",
                "en_US/iPhone_7_6_inch/DistinctBatch-Night Sky-Portrait-PartiallyOpen-1.png",
            ]
        )
    }

    @Test func identicalSettingsKeepOneUnchangedPath() throws {
        let files = try exportedFiles(RepeatedBatch.self, fileCount: 1)
        #expect(files.keys.sorted() == ["en_US/iPhone_6_3_inch/RepeatedBatch.png"])
    }

    @Test func customRuleIsUsedAsIs() throws {
        let files = try exportedFiles(ColorBatch.self) { environment in
            "custom/\(environment.device.color.rawValue)_\(environment.device.orientation.rawValue)"
        }
        #expect(
            files.keys.sorted() == [
                "custom/Black_Landscape.png",
                "custom/Black_Portrait.png",
                "custom/Silver_Landscape.png",
                "custom/Silver_Portrait.png",
            ]
        )
    }

    @Test func customRuleKeepsEveryTile() throws {
        let files = try exportedFiles(TileBatch.self) { environment in
            "custom/\(environment.locale.identifier)_\(environment.device.color.rawValue)"
        }
        #expect(
            files.keys.sorted() == [
                "custom/en_US_Black-0.png",
                "custom/en_US_Black-1.png",
                "custom/en_US_Silver-0.png",
                "custom/en_US_Silver-1.png",
                "custom/ja_JP_Black-0.png",
                "custom/ja_JP_Black-1.png",
                "custom/ja_JP_Silver-0.png",
                "custom/ja_JP_Silver-1.png",
            ]
        )
    }

    @Test func customRuleKeepsEveryTileOfDefaultAndNamedIPads() throws {
        let files = try exportedFiles(IPadTileBatch.self) { environment in
            "custom/\(Int(environment.screenshotSize.width))x\(Int(environment.screenshotSize.height))"
        }
        #expect(
            files.keys.sorted() == [
                "custom/1668x2388-0.png",
                "custom/1668x2388-1.png",
                "custom/1668x2420-0.png",
                "custom/1668x2420-1.png",
            ]
        )
    }

    @Test func customRuleThatTellsTilesApartIsUsedAsIs() throws {
        var callCount = 0
        let files = try exportedFiles(TileBatch.self) { _ in
            callCount += 1
            return "custom/\(callCount)"
        }
        #expect(files.keys.sorted() == (1...8).map { "custom/\($0).png" })
    }

    /// Exports the content and checks that every image was saved to its own file.
    private func exportedPaths<Content: AppScreenshot>(_ content: Content.Type) throws -> [String] {
        try exportedFiles(content).keys.sorted()
    }

    private func exportedFiles<Content: AppScreenshot>(
        _ content: Content.Type,
        fileCount: Int? = nil,
        fileNameRule: ((AppScreenshotEnvironment) -> String)? = nil
    ) throws -> [String: Data] {
        let fileManager = FileManager.default
        let directory = fileManager.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? fileManager.removeItem(at: directory) }
        let bezels = directory.appending(path: "Bezels")
        let screenshots = directory.appending(path: "Screenshots")
        try writePlaceholderBezels(to: bezels)

        let exporter = AppScreenshotExporter(option: .file(outputURL: screenshots, fileNameRule: fileNameRule))
        exporter.setAppleDesignResourceURL(bezels)
        let outputs = try exporter.export(content)

        var files: [String: Data] = [:]
        for path in try fileManager.subpathsOfDirectory(atPath: screenshots.path) where path.hasSuffix(".png") {
            files[path] = try Data(contentsOf: screenshots.appending(path: path))
        }
        let images = Set(outputs.map(\.imageData))
        #expect(files.count == fileCount ?? outputs.count)
        #expect(Set(files.values) == images)
        #if canImport(UIKit)
            // On macOS, every tile shows the whole canvas, so its images can be identical.
            #expect(images.count == files.count)
        #endif
        return files
    }

    /// The exporter looks bezels up by file name. These views never draw them, so empty files are enough.
    private func writePlaceholderBezels(to directory: URL) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let models: [DeviceModel] = [
            .iPhone18Pro, .iPhone17, .iPhone16, .iPhone16ProMax,
            .iPadPro11M5, .iPadAir11M4,
        ]
        let duoDisplays = ["Outer Closed", "Inner Open"]
        for color in DeviceColor.allCases {
            for orientation in DeviceOrientation.allCases {
                let names =
                    models.map { "\($0.rawValue) - \(color.rawValue) - \(orientation.rawValue).png" }
                    + duoDisplays.map { "iPhone Duo - \(color.rawValue) - \($0) \(orientation.rawValue).png" }
                for name in names {
                    try Data().write(to: directory.appending(path: name))
                }
            }
        }
    }
}

/// Draws the settings of the screenshot so that different settings give different images.
private struct SettingsView: View {
    @Environment(\.appScreenshotEnvironment) private var environment

    var body: some View {
        let device = environment.device
        HStack(spacing: 0) {
            ForEach(0..<environment.tileCount, id: \.self) { tile in
                VStack {
                    Text(environment.locale.identifier)
                    Text(device.model.rawValue)
                    Text(device.color.rawValue)
                    Text(device.orientation.rawValue)
                    Text(device.duoInnerPose == .partiallyOpen ? "Partially open" : "Flat")
                    Text(verbatim: "\(tile)")
                }
                .font(.system(size: 40))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(.white)
        .foregroundStyle(.black)
    }
}

@AppScreenshot(
    .iPhone63Inch(model: .iPhone18Pro(color: .black)),
    .iPhone63Inch(model: .iPhone18Pro(color: .silver)),
    .iPhone63Inch(model: .iPhone18Pro(color: .black, orientation: .landscape), size: .w2622h1206),
    .iPhone63Inch(model: .iPhone18Pro(color: .silver, orientation: .landscape), size: .w2622h1206),
    options: .locale([Locale(identifier: "en_US")])
)
private struct ColorBatch: View {
    var body: some View { SettingsView() }
}

@AppScreenshot(
    .iPhone63Inch(model: .iPhone17(color: .black)),
    .iPhone63Inch(model: .iPhone16(color: .black)),
    .iPhone69Inch(model: .iPhone16ProMax()),
    .iPad110Inch(model: .iPadPro11M5(color: .silver)),
    .iPad110Inch(model: .iPadAir11M4(color: .blue)),
    options: .locale([Locale(identifier: "en_US")])
)
private struct ModelBatch: View {
    var body: some View { SettingsView() }
}

@AppScreenshot(
    .iPhone63Inch(model: .iPhone18Pro(color: .black), size: .w1206h2622),
    .iPhone63Inch(model: .iPhone18Pro(color: .black), size: .w1179h2556),
    .iPhone63Inch(model: .iPhone18Pro(color: .silver), size: .w1206h2622),
    .iPad110Inch(model: .iPadPro11M5(color: .silver), size: .w1668h2420),
    .iPad110Inch(model: .iPadPro11M5(color: .silver), size: .w1668h2388),
    options: .locale([Locale(identifier: "en_US")])
)
private struct SizeBatch: View {
    var body: some View { SettingsView() }
}

@AppScreenshot(
    .iPhone63Inch(model: .iPhone18Pro(color: .black)),
    .iPhone63Inch(model: .iPhone18Pro(color: .silver)),
    options: .tiles(2),
    .locale([Locale(identifier: "en_US"), Locale(identifier: "ja_JP")])
)
private struct TileBatch: View {
    var body: some View { SettingsView() }
}

@AppScreenshot(
    .iPad110Inch(),
    .iPad110Inch(model: .iPadPro11M5()),
    options: .tiles(2),
    .locale([Locale(identifier: "en_US")])
)
private struct IPadTileBatch: View {
    var body: some View { SettingsView() }
}

@AppScreenshot(
    .iPhone63Inch(model: .iPhone18Pro(color: .black)),
    .iPad110Inch(),
    .iPad110Inch(model: .iPadAir11M4(color: .blue)),
    .iPhoneDuoOuter(),
    .iPhoneDuoInner(),
    .iPhoneDuoInner(pose: .partiallyOpen),
    options: .tiles(2),
    .locale([Locale(identifier: "en_US")])
)
private struct DistinctBatch: View {
    var body: some View { SettingsView() }
}

@AppScreenshot(
    .iPhone63Inch(model: .iPhone18Pro(color: .black)),
    .iPhone63Inch(model: .iPhone18Pro(color: .black)),
    options: .locale([Locale(identifier: "en_US")])
)
private struct RepeatedBatch: View {
    var body: some View { SettingsView() }
}

private enum Forward {
    @AppScreenshot(
        .iPhone63Inch(model: .iPhone18Pro(color: .black)),
        .iPhone63Inch(model: .iPhone18Pro(color: .black), size: .w1179h2556),
        .iPhone63Inch(model: .iPhone18Pro(color: .silver)),
        options: .locale([Locale(identifier: "en_US")])
    )
    struct OrderBatch: View {
        var body: some View { SettingsView() }
    }
}

private enum Reversed {
    @AppScreenshot(
        .iPhone63Inch(model: .iPhone18Pro(color: .silver)),
        .iPhone63Inch(model: .iPhone18Pro(color: .black), size: .w1179h2556),
        .iPhone63Inch(model: .iPhone18Pro(color: .black)),
        options: .locale([Locale(identifier: "en_US")])
    )
    struct OrderBatch: View {
        var body: some View { SettingsView() }
    }
}
