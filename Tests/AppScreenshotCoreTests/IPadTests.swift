import Foundation
import SwiftUI
import Testing

@testable import AppScreenshotCore

struct IPadTests {
    @Test(arguments: DeviceOrientation.allCases)
    func nativeScreenAndBezel(orientation: DeviceOrientation) {
        let cases: [(AppScreenshotSize, DeviceModel, CGRect, CGSize)] = [
            (
                .iPad110Inch(model: .iPadPro11M5(orientation: orientation)), .iPadPro11M5,
                CGRect(x: 106, y: 110, width: 1668, height: 2420), CGSize(width: 1880, height: 2640)
            ),
            (
                .iPad130Inch(model: .iPadPro13M5(orientation: orientation)), .iPadPro13M5,
                CGRect(x: 118, y: 124, width: 2064, height: 2752), CGSize(width: 2300, height: 3000)
            ),
            (
                .iPad110Inch(model: .iPadAir11M4(orientation: orientation)), .iPadAir11M4,
                CGRect(x: 130, y: 130, width: 1640, height: 2360), CGSize(width: 1900, height: 2620)
            ),
            (
                .iPad130Inch(model: .iPadAir13M4(orientation: orientation)), .iPadAir13M4,
                CGRect(x: 126, y: 124, width: 2048, height: 2732), CGSize(width: 2300, height: 2980)
            ),
            (
                .iPad110Inch(model: .iPadA16(orientation: orientation)), .iPadA16,
                CGRect(x: 200, y: 200, width: 1640, height: 2360), CGSize(width: 2040, height: 2760)
            ),
            (
                .iPad110Inch(model: .iPadMiniA20Pro(orientation: orientation)), .iPadMiniA20Pro,
                CGRect(x: 130, y: 130, width: 1512, height: 2316), CGSize(width: 1772, height: 2576)
            ),
        ]
        for (size, model, portrait, image) in cases {
            let device = size.device
            let screen =
                orientation == .portrait
                ? portrait
                : CGRect(x: portrait.minY, y: portrait.minX, width: portrait.height, height: portrait.width)
            let bezel = orientation == .portrait ? image : CGSize(width: image.height, height: image.width)
            #expect(device.model == model)
            #expect(device.model.category == .iPad)
            #expect(device.orientation == orientation)
            #expect(size.size.size == screen.size)
            #expect(device.appldeBezelDefinition.screenRect == screen)
            #expect(device.appldeBezelDefinition.imageSize == bezel)
            #expect(device.screenSize == CGSize(width: screen.width / 2, height: screen.height / 2))
            #expect(device.deviceViewSize == CGSize(width: bezel.width / 2, height: bezel.height / 2))
            #expect(device.safeAreaInsets == EdgeInsets(top: 32, leading: 0, bottom: 20, trailing: 0))
            #expect(device.horizontalSizeClass == .regular)
            #expect(device.verticalSizeClass == .regular)
        }
    }

    @Test func catalogResolvesEveryBezelOnce() throws {
        let finishes: [(String, [String])] = [
            ("iPad Pro (M5) 11\"", ["Space Black", "Silver"]),
            ("iPad Pro (M5) 13\"", ["Space Black", "Silver"]),
            ("iPad Air 11\" (M4)", ["Starlight", "Purple", "Space Gray", "Blue"]),
            ("iPad Air 13\" (M4)", ["Starlight", "Purple", "Space Gray", "Blue"]),
            ("iPad (A16)", ["Silver", "Yellow", "Blue", "Pink"]),
            ("iPad mini (A20 Pro)", ["Midnight", "Starlight"]),
        ]
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        var expected = Set<Data>()
        for (model, colors) in finishes {
            for color in colors {
                for direction in ["Portrait", "Landscape"] {
                    let name = "\(model) - \(color) - \(direction).png"
                    let data = Data(name.utf8)
                    try data.write(to: directory.appending(path: name))
                    expected.insert(data)
                }
            }
        }

        let sizes = AppScreenshotSize.all.filter { $0.device.model.usesNativeIPadCanvas }
        let data = try sizes.map { try BezelImageLoader().imageData($0.device, resourceBaseURL: directory) }
        #expect(data.count == expected.count)
        #expect(Set(data) == expected)
    }

    @Test func existingDefaultsAndExplicitSizes() {
        let eleven = AppScreenshotSize.iPad110Inch()
        let thirteen = AppScreenshotSize.iPad130Inch()
        #expect(eleven.device.model == .iPadPro11M4)
        #expect(eleven.size.size == CGSize(width: 1668, height: 2388))
        #expect(thirteen.device.model == .iPadPro13M4)
        #expect(thirteen.size.size == CGSize(width: 2048, height: 2732))
        #expect(AppScreenshotSize.iPadPro11M4All.count == 16)
        #expect(AppScreenshotSize.iPadAir11M2All.count == 32)
        #expect(AppScreenshotSize.iPadPro13M4All.count == 8)
        #expect(AppScreenshotSize.iPadAir13M2All.count == 16)
        let override = AppScreenshotSize.iPad110Inch(model: .iPadMiniA20Pro(), size: .w1668h2420)
        #expect(override.size.size == CGSize(width: 1668, height: 2420))
        #expect(override.device.screenSize == CGSize(width: 756, height: 1158))
    }

    @MainActor
    @Test(arguments: DeviceOrientation.allCases)
    func virtualBezelFitsCanvas(orientation: DeviceOrientation) throws {
        let device = AppScreenshotSize.iPad130Inch(model: .iPadPro13M5(orientation: orientation)).device
        let renderer = ImageRenderer(content: DeviceView { Color.green }.environment(\.deviceModel, device))
        renderer.proposedSize = ProposedViewSize(width: 1500, height: 1500)
        let image = try #require(renderer.cgImage)
        #expect(image.width == (orientation == .portrait ? 1150 : 1500))
        #expect(image.height == (orientation == .portrait ? 1500 : 1150))
    }
}
