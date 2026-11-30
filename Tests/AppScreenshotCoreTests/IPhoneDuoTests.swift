import SwiftUI
import Testing

@testable import AppScreenshotCore

struct IPhoneDuoTests {
    @Test(arguments: [
        (
            AppScreenshotSize.iPhoneDuoOuter(), CGRect(x: 88, y: 80, width: 1398, height: 2034),
            CGSize(width: 1574, height: 2194), EdgeInsets(top: 0, leading: 0, bottom: 34, trailing: 84)
        ),
        (
            .iPhoneDuoOuter(orientation: .landscape), CGRect(x: 80, y: 88, width: 2034, height: 1398),
            CGSize(width: 2194, height: 1574), EdgeInsets(top: 0, leading: 84, bottom: 34, trailing: 0)
        ),
        (
            .iPhoneDuoInner(), CGRect(x: 120, y: 120, width: 2007, height: 2853),
            CGSize(width: 2247, height: 3093), EdgeInsets(top: 82, leading: 0, bottom: 34, trailing: 0)
        ),
        (
            .iPhoneDuoInner(orientation: .landscape), CGRect(x: 120, y: 120, width: 2853, height: 2007),
            CGSize(width: 3093, height: 2247), EdgeInsets(top: 0, leading: 0, bottom: 34, trailing: 84)
        ),
    ])
    func displayGeometry(size: AppScreenshotSize, screen: CGRect, image: CGSize, insets: EdgeInsets) {
        let device = size.device
        let outer = device.model == .iPhoneDuoOuter
        let portrait = device.orientation == .portrait
        #expect(size.size.size == screen.size)
        #expect(device.screenSize == CGSize(width: screen.width / 3, height: screen.height / 3))
        #expect(device.appldeBezelDefinition.screenRect == screen)
        #expect(device.appldeBezelDefinition.imageSize == image)
        #expect(device.safeAreaInsets == insets)
        #expect(device.horizontalSizeClass == (outer ? .compact : .regular))
        #expect(device.verticalSizeClass == (outer && !portrait ? .compact : .regular))
        #expect(device.dynamicIdsand == nil)
        let camera = CGRect(x: portrait ? 400 : 30, y: 30, width: 36, height: 36)
        #expect(device.cameraCutout == (outer ? camera : nil))
    }

    @Test(arguments: [DeviceModel.iPhoneDuoOuter, .iPhoneDuoInner], DeviceOrientation.allCases)
    func catalogAndAppleBezels(model: DeviceModel, orientation: DeviceOrientation) throws {
        let devices = AppScreenshotSize.all.map(\.device).filter { $0.model == model && $0.orientation == orientation }
        #expect(devices.count == 2)
        #expect(Set(devices.map(\.color)) == [.nightSky, .starWhite])
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let pose = model == .iPhoneDuoOuter ? "Outer Closed" : "Inner Open"
        for device in devices {
            let name = "iPhone Duo - \(device.color.rawValue) - \(pose) \(orientation.rawValue).png"
            let expected = Data(name.utf8)
            try expected.write(to: directory.appending(path: name))
            #expect(try BezelImageLoader().imageData(device, resourceBaseURL: directory) == expected)
        }
    }
}
