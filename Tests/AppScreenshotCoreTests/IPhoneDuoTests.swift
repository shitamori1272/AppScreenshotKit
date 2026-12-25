import ImageIO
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
        if model == .iPhoneDuoInner {
            #expect(devices.count == 4)
            #expect(Set(devices.compactMap(\.duoInnerPose)) == [.fullyOpen, .partiallyOpen])
        } else {
            #expect(devices.count == 2)
            #expect(devices.allSatisfy { $0.duoInnerPose == nil })
        }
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

    @Test(arguments: DeviceOrientation.allCases)
    func simulatedFold(orientation: DeviceOrientation) {
        let folded = AppScreenshotSize.iPhoneDuoInner(orientation: orientation, pose: .partiallyOpen).device
        #expect(folded.simulatedFoldAxis == (orientation == .portrait ? .horizontal : .vertical))
        #expect(AppScreenshotSize.iPhoneDuoInner(orientation: orientation).device.simulatedFoldAxis == nil)
        #expect(AppScreenshotSize.iPhoneDuoOuter(orientation: orientation).device.simulatedFoldAxis == nil)
    }

    @Test(arguments: [
        (AppScreenshotSize.iPhoneDuoOuter(), HorizontalEdge.trailing, ScreenshotStatusBarPlacement.side(top: 83)),
        (.iPhoneDuoOuter(orientation: .landscape), .leading, .hidden),
        (.iPhoneDuoInner(orientation: .landscape), .trailing, .side(top: 30)),
        (.iPhoneDuoInner(orientation: .landscape, pose: .partiallyOpen), .trailing, .side(top: 30)),
    ])
    func sideBars(size: AppScreenshotSize, edge: HorizontalEdge, status: ScreenshotStatusBarPlacement) {
        #expect(size.device.simulatedVerticalBarEdge(in: .leftToRight) == edge)
        #expect(size.device.simulatedVerticalBarEdge(in: .rightToLeft) == (edge == .leading ? .trailing : .leading))
        #expect(size.device.statusBarPlacement == status)
    }

    @Test(arguments: [
        (AppScreenshotSize.iPhoneDuoInner(), ScreenshotStatusBarPlacement.topTrailing),
        (.iPhoneDuoInner(pose: .partiallyOpen), .topTrailing),
        (.iPhone69Inch(), .top),
    ])
    func horizontalBars(size: AppScreenshotSize, status: ScreenshotStatusBarPlacement) {
        #expect(size.device.statusBarPlacement == status)
        #expect(size.device.simulatedVerticalBarEdge(in: .leftToRight) == nil)
    }

    @Test(arguments: [
        (AppScreenshotSize.iPhoneDuoOuter(), CGFloat(167)),
        (.iPhoneDuoOuter(orientation: .landscape), 174),
        (.iPhoneDuoInner(), 239),
        (.iPhoneDuoInner(orientation: .landscape), 245),
        (.iPhoneDuoInner(pose: .partiallyOpen), 239),
        (.iPhoneDuoInner(orientation: .landscape, pose: .partiallyOpen), 245),
    ])
    func homeIndicatorWidth(size: AppScreenshotSize, width: CGFloat) {
        #expect(size.device.homeIndicatorWidth == width)
    }

    @MainActor
    @Test func homeIndicatorIsOptInAndComposesWithStatusBar() throws {
        let device = AppScreenshotSize.iPhoneDuoOuter().device
        let view = DeviceView { Color.white }
        let baseline = try pixels(view, on: device)
        let shown = try pixels(view.homeIndicatorShown(), on: device)
        #expect(shown != baseline)
        #expect(try pixels(view.homeIndicatorShown().homeIndicatorShown(false), on: device) == baseline)

        let both = try pixels(view.statusBarShown().homeIndicatorShown(), on: device)
        #expect(both != shown)
        #expect(try pixels(view.homeIndicatorShown().statusBarShown(), on: device) == both)
        #expect(try pixels(view.statusBarShown(), on: device) != both)
    }

    @MainActor
    @Test func homeIndicatorLeavesOtherDevicesUnchanged() throws {
        let device = AppScreenshotSize.iPhone69Inch().device
        let view = DeviceView { Color.white }
        #expect(device.homeIndicatorWidth == nil)
        let baseline = try pixels(view, on: device)
        #expect(try pixels(view.homeIndicatorShown(), on: device) == baseline)
    }

    @MainActor
    @Test func outerBezelKeepsHardwareOnTheSameSideInRTL() throws {
        let device = AppScreenshotSize.iPhoneDuoOuter().device
        let view = DeviceView { Color.white }.statusBarShown()
        let leftToRight = try pixels(view, on: device, direction: .leftToRight)
        let rightToLeft = try pixels(view, on: device, direction: .rightToLeft)
        #expect(!leftToRight.isEmpty)
        #expect(leftToRight == rightToLeft)
    }

    @MainActor
    private func pixels(
        _ view: DeviceView<Color>,
        on device: AppScreenshotDevice,
        direction: LayoutDirection = .leftToRight
    ) throws -> Data {
        let screen =
            view
            .environment(\.deviceModel, device)
            .environment(\.layoutDirection, direction)
            .environment(\.colorScheme, .light)
            .frame(width: 262, height: 366)
        let png = try PNGDataConverter().convert(screen)
        let source = try #require(CGImageSourceCreateWithData(png as CFData, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        return try #require(image.dataProvider?.data) as Data
    }
}
