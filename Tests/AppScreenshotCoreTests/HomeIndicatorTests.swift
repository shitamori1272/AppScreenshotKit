import ImageIO
import SwiftUI
import Testing

@testable import AppScreenshotCore

struct HomeIndicatorTests {
    /// One device for each model and orientation.
    static let devices: [AppScreenshotDevice] = {
        var seen = Set<String>()
        return AppScreenshotSize.all.map(\.device).filter {
            seen.insert("\($0.model) \($0.orientation)").inserted
        }
    }()

    /// Sizes in native screen points, measured in simulators.
    @Test(arguments: [
        (DeviceModel.iPhone18ProMax, CGSize(width: 440, height: 956), CGFloat(157), CGFloat(246)),
        (.iPhone18Pro, CGSize(width: 402, height: 874), 144, 225),
        (.iPhone17ProMax, CGSize(width: 440, height: 956), 157, 246),
        (.iPhone17Pro, CGSize(width: 402, height: 874), 144, 225),
        (.iPhone17, CGSize(width: 402, height: 874), 144, 225),
        (.iPhoneAir, CGSize(width: 420, height: 912), 150, 234),
        (.iPhone16ProMax, CGSize(width: 440, height: 956), 157, 246),
        (.iPhone16Plus, CGSize(width: 430, height: 932), 154, 240),
        (.iPhone16Pro, CGSize(width: 402, height: 874), 144, 225),
        (.iPhone16, CGSize(width: 393, height: 852), 140, 219),
        (.iPadPro11M5, CGSize(width: 834, height: 1210), 273, 315),
        (.iPadPro13M5, CGSize(width: 1032, height: 1376), 315, 345),
        (.iPadAir11M4, CGSize(width: 820, height: 1180), 273, 315),
        (.iPadAir13M4, CGSize(width: 1024, height: 1366), 315, 345),
        (.iPadA16, CGSize(width: 820, height: 1180), 273, 315),
        (.iPadMiniA20Pro, CGSize(width: 756, height: 1158), 273, 315),
    ])
    func keepsNativeProportions(model: DeviceModel, native: CGSize, portrait: CGFloat, landscape: CGFloat) throws {
        let isPad = model.category == .iPad
        for orientation in DeviceOrientation.allCases {
            let device = try #require(Self.devices.first { $0.model == model && $0.orientation == orientation })
            let screen = orientation == .portrait ? native : CGSize(width: native.height, height: native.width)
            let indicator = device.homeIndicator
            let width = orientation == .portrait ? portrait : landscape
            #expect(abs(indicator.size.width / device.screenSize.width - width / screen.width) < 0.001)
            #expect(abs(indicator.size.height / device.screenSize.height - (isPad ? 5.5 : 5) / screen.height) < 0.001)
            #expect(abs(indicator.bottomPadding / device.screenSize.height - (isPad ? 7.5 : 8) / screen.height) < 0.001)
        }
    }

    @MainActor
    @Test(arguments: devices)
    func drawsOnlyAtTheBottomWhenShown(device: AppScreenshotDevice) throws {
        let view = ScreenContentView { Color.white }
        let hidden = try render(view, on: device, shown: false)
        let shown = try render(view, on: device, shown: true)
        #expect(hidden.width == shown.width && hidden.height == shown.height)

        // The render scale depends on the host display.
        let scale = CGFloat(hidden.width) / device.screenSize.width
        let changed = try changedRect(hidden, shown).applying(CGAffineTransform(scaleX: 1 / scale, y: 1 / scale))
        let indicator = device.homeIndicator
        let expected = CGRect(
            x: (device.screenSize.width - indicator.size.width) / 2,
            y: device.screenSize.height - indicator.bottomPadding - indicator.size.height,
            width: indicator.size.width,
            height: indicator.size.height
        )
        // Antialiasing can touch one extra pixel on each side.
        #expect(abs(changed.minX - expected.minX) <= 1)
        #expect(abs(changed.maxX - expected.maxX) <= 1)
        #expect(abs(changed.minY - expected.minY) <= 1)
        #expect(abs(changed.maxY - expected.maxY) <= 1)
    }

    @MainActor
    @Test(arguments: devices)
    func isHiddenByDefault(device: AppScreenshotDevice) throws {
        let view = DeviceView { Color.white }
        // Without a frame, the view collapses to 10x10 points, too small to resolve the indicator.
        let size = device.deviceViewSize
        func pixels(_ view: DeviceView<Color>) throws -> Data {
            try bytes(render(view.frame(width: size.width, height: size.height), on: device))
        }
        let baseline = try pixels(view)
        #expect(try pixels(view.homeIndicatorShown()) != baseline)
        #expect(try pixels(view.homeIndicatorShown().homeIndicatorShown(false)) == baseline)
    }

    /// Gray levels of the indicator's center over a gray background, measured in iOS 27.3 simulators.
    @MainActor
    @Test(arguments: [(0, 46), (64, 70), (128, 72), (192, 94), (255, 102)], ColorScheme.allCases)
    func followsTheContentBehindIt(levels: (background: Int, indicator: Int), colorScheme: ColorScheme) throws {
        let view = ScreenContentView { Color(.sRGB, white: Double(levels.background) / 255).ignoresSafeArea() }
        for size: AppScreenshotSize in [.iPhoneDuoOuter(), .iPad130Inch(model: .iPadPro13M5())] {
            let device = size.device
            let image = try render(view, on: device, shown: true, colorScheme: colorScheme)
            let indicator = device.homeIndicator
            let fromBottom = (indicator.bottomPadding + indicator.size.height / 2) / device.screenSize.height
            let level = try grayLevel(of: image, x: 0.5, y: 1 - fromBottom)
            #expect(abs(level - levels.indicator) <= 12)
        }
    }

    @MainActor
    @Test(arguments: devices)
    func looksTheSameInLightAndDark(device: AppScreenshotDevice) throws {
        let view = ScreenContentView { Color.white.ignoresSafeArea() }
        let light = try render(view, on: device, shown: true, colorScheme: .light)
        let dark = try render(view, on: device, shown: true, colorScheme: .dark)
        #expect(try bytes(light) == bytes(dark))
    }

    @MainActor
    private func render(
        _ view: some View,
        on device: AppScreenshotDevice,
        shown: Bool = false,
        colorScheme: ColorScheme = .light
    ) throws -> CGImage {
        let png = try PNGDataConverter().convert(
            view
                .environment(\.deviceModel, device)
                .environment(\.homeIndicatorShown, shown)
                .environment(\.colorScheme, colorScheme)
        )
        let source = try #require(CGImageSourceCreateWithData(png as CFData, nil))
        return try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
    }

    private func bytes(_ image: CGImage) throws -> Data {
        try #require(image.dataProvider?.data) as Data
    }

    /// The sRGB gray level, from 0 to 255, at a position given as a fraction of the image size.
    private func grayLevel(of image: CGImage, x: CGFloat, y: CGFloat) throws -> Int {
        let column = (CGFloat(image.width) * x).rounded(.down)
        let row = (CGFloat(image.height) * y).rounded(.down)
        let pixel = try #require(image.cropping(to: CGRect(x: column, y: row, width: 1, height: 1)))
        let sRGB = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(
            CGContext(
                data: nil,
                width: 1,
                height: 1,
                bitsPerComponent: 8,
                bytesPerRow: 4,
                space: sRGB,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
        )
        context.draw(pixel, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return Int(try #require(context.data).load(as: UInt8.self))
    }

    /// The bounding box of the pixels that differ between two images.
    private func changedRect(_ lhs: CGImage, _ rhs: CGImage) throws -> CGRect {
        let (left, right) = (try bytes(lhs), try bytes(rhs))
        let bytesPerPixel = lhs.bitsPerPixel / 8
        var rect = CGRect.null
        for y in 0..<lhs.height {
            let row = y * lhs.bytesPerRow
            let range = row..<(row + lhs.width * bytesPerPixel)
            guard left[range] != right[range] else { continue }
            for offset in range where left[offset] != right[offset] {
                let x = (offset - row) / bytesPerPixel
                rect = rect.union(CGRect(x: x, y: y, width: 1, height: 1))
            }
        }
        return rect
    }
}
