import Foundation
import SwiftUI
import Testing

@testable import AppScreenshotCore

struct IPhone18ProTests {
    @Test(arguments: [
        (
            AppScreenshotSize.iPhone63Inch(model: .iPhone18Pro()), DeviceModel.iPhone18Pro, DeviceColor.black,
            CGRect(x: 72, y: 69, width: 1206, height: 2622), CGSize(width: 1350, height: 2760)
        ),
        (
            .iPhone63Inch(model: .iPhone18Pro(color: .burgundy, orientation: .landscape), size: .w2622h1206),
            .iPhone18Pro, .burgundy, CGRect(x: 69, y: 72, width: 2622, height: 1206), CGSize(width: 2760, height: 1350)
        ),
        (
            .iPhone69Inch(model: .iPhone18ProMax()), .iPhone18ProMax, .black,
            CGRect(x: 75, y: 66, width: 1320, height: 2868), CGSize(width: 1470, height: 3000)
        ),
        (
            .iPhone69Inch(model: .iPhone18ProMax(color: .glacier, orientation: .landscape), size: .w2868h1320),
            .iPhone18ProMax, .glacier, CGRect(x: 66, y: 76, width: 2868, height: 1320),
            CGSize(width: 3000, height: 1470)
        ),
    ])
    func nativeScreenAndBezel(
        size: AppScreenshotSize,
        model: DeviceModel,
        color: DeviceColor,
        screen: CGRect,
        image: CGSize
    ) {
        let device = size.device
        #expect(device.model == model)
        #expect(device.color == color)
        #expect(device.orientation == (screen.width < screen.height ? .portrait : .landscape))
        #expect(size.size.size == screen.size)
        #expect(device.screenSize == CGSize(width: screen.width / 3, height: screen.height / 3))
        #expect(device.appldeBezelDefinition.screenRect == screen)
        #expect(device.appldeBezelDefinition.imageSize == image)
        #expect(device.dynamicIdsand?.size == CGSize(width: 94, height: 36))
        let expectedInsets =
            device.orientation == .portrait
            ? EdgeInsets(top: 62, leading: 0, bottom: 34, trailing: 0)
            : EdgeInsets(top: 0, leading: 62, bottom: 20, trailing: 62)
        #expect(device.safeAreaInsets == expectedInsets)
        let regularWidth = model == .iPhone18ProMax && device.orientation == .landscape
        #expect(device.horizontalSizeClass == (regularWidth ? .regular : .compact))
    }

    @Test(arguments: [DeviceModel.iPhone18Pro, .iPhone18ProMax], DeviceOrientation.allCases)
    func catalogIncludesEveryFinish(model: DeviceModel, orientation: DeviceOrientation) {
        let devices = AppScreenshotSize.all.map(\.device).filter { $0.model == model && $0.orientation == orientation }
        #expect(Set(devices.map(\.color)) == [.black, .silver, .glacier, .burgundy])
    }
}
