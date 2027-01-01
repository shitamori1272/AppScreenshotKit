// On macOS, every tile shows the whole canvas, so the images are only checked on iOS.
#if canImport(UIKit)
    import AppScreenshotKit
    import AppScreenshotKitTestTools
    import ImageIO
    import SwiftUI
    import Testing

    /// Reads the saved files back to check their pixel size and content. No view here needs an Apple bezel.
    @MainActor
    @Suite
    final class ExportedImageTests {
        private let outputURL = FileManager.default.temporaryDirectory.appending(
            path: "ExportedImageTests-\(UUID().uuidString)"
        )

        deinit {
            try? FileManager.default.removeItem(at: outputURL)
        }

        @Test func imagesFillTheConfiguredSize() throws {
            let corners = Corners(topLeft: .red, topRight: .green, bottomLeft: .blue, bottomRight: .yellow)
            try expectExport(
                of: SingleImage.self,
                toSave: [
                    "en_US/iPhone_6_9_inch/SingleImage.png": Image(width: 1320, height: 2868, corners: corners),
                    "en_US/iPhone_6_3_inch/SingleImage.png": Image(width: 2622, height: 1206, corners: corners),
                    "en_US/iPad_13_inch/SingleImage.png": Image(width: 2048, height: 2732, corners: corners),
                    "en_US/iPad_11_inch/SingleImage.png": Image(width: 1668, height: 2388, corners: corners),
                    "en_US/iPad_13_inch/iPad Pro (M5) 13-SingleImage-Silver-Portrait.png":
                        Image(width: 2064, height: 2752, corners: corners),
                    "en_US/iPad_11_inch/iPad Pro (M5) 11-SingleImage-Silver-Landscape.png":
                        Image(width: 2420, height: 1668, corners: corners),
                ]
            )
        }

        @Test func tilesSplitTheCanvasFromLeftToRight() throws {
            let tiles = [
                Corners(topLeft: .red, topRight: .green, bottomLeft: .black, bottomRight: .black),
                Corners(topLeft: .blue, topRight: .yellow, bottomLeft: .black, bottomRight: .black),
                Corners(topLeft: .cyan, topRight: .magenta, bottomLeft: .black, bottomRight: .black),
            ]
            var expected: [String: Image] = [:]
            for (index, corners) in tiles.enumerated() {
                expected["en_US/iPhone_6_9_inch/TiledImage-\(index).png"] =
                    Image(width: 1320, height: 2868, corners: corners)
                expected["en_US/iPhone_6_3_inch/TiledImage-\(index).png"] =
                    Image(width: 2622, height: 1206, corners: corners)
                expected["en_US/iPad_13_inch/TiledImage-\(index).png"] =
                    Image(width: 2048, height: 2732, corners: corners)
                expected["en_US/iPad_13_inch/iPad Pro (M5) 13-TiledImage-Silver-Portrait-\(index).png"] =
                    Image(width: 2064, height: 2752, corners: corners)
            }
            try expectExport(of: TiledImage.self, toSave: expected)
        }

        // MARK: - Helpers

        private struct Image: Equatable {
            let width: Int
            let height: Int
            let corners: Corners
        }

        /// The colors of the outermost pixels, so an image that is shifted, flipped, or padded doesn't match.
        private struct Corners: Equatable {
            let topLeft: Marker
            let topRight: Marker
            let bottomLeft: Marker
            let bottomRight: Marker
        }

        private func expectExport<Content: AppScreenshot>(
            of content: Content.Type,
            toSave expected: [String: Image]
        ) throws {
            try AppScreenshotExporter(option: .file(outputURL: outputURL)).export(content)
            let paths = try FileManager.default.subpathsOfDirectory(atPath: outputURL.path)
                .filter { $0.hasSuffix(".png") }
            #expect(paths.sorted() == expected.keys.sorted())
            for path in paths {
                let image = try image(at: outputURL.appending(path: path))
                #expect(image == expected[path], "\(path)")
            }
        }

        private func image(at url: URL) throws -> Image {
            let source = try #require(CGImageSourceCreateWithURL(url as CFURL, nil))
            let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
            let (right, bottom) = (image.width - 1, image.height - 1)
            return Image(
                width: image.width,
                height: image.height,
                corners: Corners(
                    topLeft: try marker(in: image, x: 0, y: 0),
                    topRight: try marker(in: image, x: right, y: 0),
                    bottomLeft: try marker(in: image, x: 0, y: bottom),
                    bottomRight: try marker(in: image, x: right, y: bottom)
                )
            )
        }

        private func marker(in image: CGImage, x: Int, y: Int) throws -> Marker {
            let pixel = try #require(image.cropping(to: CGRect(x: x, y: y, width: 1, height: 1)))
            let context = try #require(
                CGContext(
                    data: nil,
                    width: 1,
                    height: 1,
                    bitsPerComponent: 8,
                    bytesPerRow: 4,
                    space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
                )
            )
            context.draw(pixel, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            let channels = try #require(context.data).assumingMemoryBound(to: UInt8.self)
            try #require(channels[3] == 255, "The pixel at (\(x), \(y)) is not opaque")
            // Color matching shifts the channels slightly, so only tell apart on and off.
            let bits = (0..<3).map { channels[$0] > 127 ? 1 : 0 }
            return try #require(Marker(rawValue: bits[0] << 2 | bits[1] << 1 | bits[2]))
        }
    }

    /// A color whose red, green, and blue channels are each fully on or off.
    private enum Marker: Int {
        case black = 0b000
        case blue = 0b001
        case green = 0b010
        case cyan = 0b011
        case red = 0b100
        case magenta = 0b101
        case yellow = 0b110
        case white = 0b111

        var color: Color {
            Color(
                red: rawValue & 0b100 == 0 ? 0 : 1,
                green: rawValue & 0b010 == 0 ? 0 : 1,
                blue: rawValue & 0b001 == 0 ? 0 : 1
            )
        }
    }

    @AppScreenshot(
        .iPhone69Inch(model: .iPhone18ProMax()),
        .iPhone63Inch(model: .iPhone18Pro(orientation: .landscape), size: .w2622h1206),
        .iPad130Inch(),
        .iPad110Inch(),
        .iPad130Inch(model: .iPadPro13M5(color: .silver)),
        .iPad110Inch(model: .iPadPro11M5(color: .silver, orientation: .landscape)),
        options: .locale([Locale(identifier: "en_US")])
    )
    private struct SingleImage: View {
        var body: some View {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Marker.red.color
                    Marker.green.color
                }
                HStack(spacing: 0) {
                    Marker.blue.color
                    Marker.yellow.color
                }
            }
        }
    }

    /// Each tile is two of the six columns wide.
    @AppScreenshot(
        .iPhone69Inch(model: .iPhone18ProMax()),
        .iPhone63Inch(model: .iPhone18Pro(orientation: .landscape), size: .w2622h1206),
        .iPad130Inch(),
        .iPad130Inch(model: .iPadPro13M5(color: .silver)),
        options: .tiles(3),
        .locale([Locale(identifier: "en_US")])
    )
    private struct TiledImage: View {
        var body: some View {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Marker.red.color
                    Marker.green.color
                    Marker.blue.color
                    Marker.yellow.color
                    Marker.cyan.color
                    Marker.magenta.color
                }
                Marker.black.color
            }
        }
    }
#endif
