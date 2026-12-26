import SwiftUI

extension AppScreenshotSize {
    public enum IPhoneDuoColor: CaseIterable {
        case nightSky, starWhite

        fileprivate var deviceColor: DeviceColor {
            switch self {
            case .nightSky: .nightSky
            case .starWhite: .starWhite
            }
        }
    }

    /// The pose used to lay out screenshot content on the inner display.
    public enum IPhoneDuoInnerPose: CaseIterable, Sendable {
        case fullyOpen
        case partiallyOpen
    }

    /// The outer display of a closed iPhone Duo. The canvas follows the device orientation.
    public static func iPhoneDuoOuter(
        color: IPhoneDuoColor = .nightSky,
        orientation: DeviceOrientation = .portrait
    ) -> Self {
        iPhoneDuo(.iPhoneDuoOuter, color: color, orientation: orientation)
    }

    /// The inner display of iPhone Duo. Both poses use the flat inner-display artwork.
    public static func iPhoneDuoInner(
        color: IPhoneDuoColor = .nightSky,
        orientation: DeviceOrientation = .portrait,
        pose: IPhoneDuoInnerPose = .fullyOpen
    ) -> Self {
        iPhoneDuo(.iPhoneDuoInner, color: color, orientation: orientation, innerPose: pose)
    }

    private struct DuoScreenshotSize: SizeOption {
        let size: CGSize
    }

    private static func iPhoneDuo(
        _ model: DeviceModel,
        color: IPhoneDuoColor,
        orientation: DeviceOrientation,
        innerPose: IPhoneDuoInnerPose? = nil
    ) -> Self {
        let device = AppScreenshotDevice(
            orientation: orientation,
            color: color.deviceColor,
            model: model,
            duoInnerPose: innerPose
        )
        let points = device.screenSize
        return Self(
            device: device,
            size: DuoScreenshotSize(size: CGSize(width: points.width * 3, height: points.height * 3))
        )
    }

    static var iPhoneDuoAll: [Self] {
        DeviceOrientation.allCases.flatMap { orientation in
            IPhoneDuoColor.allCases.flatMap { color in
                [iPhoneDuoOuter(color: color, orientation: orientation)]
                    + IPhoneDuoInnerPose.allCases.map {
                        iPhoneDuoInner(color: color, orientation: orientation, pose: $0)
                    }
            }
        }
    }
}

extension DeviceModel {
    package var isIPhoneDuo: Bool {
        self == .iPhoneDuoOuter || self == .iPhoneDuoInner
    }
}

extension AppScreenshotDevice {
    /// The direction of the center fold in screen coordinates when the configured inner display is partially open.
    public var simulatedFoldAxis: Axis? {
        guard duoInnerPose == .partiallyOpen else { return nil }
        return orientation == .portrait ? .horizontal : .vertical
    }

    /// The edge for custom controls in the screenshot's layout direction, following the hardware side of the Duo.
    public func simulatedVerticalBarEdge(in layoutDirection: LayoutDirection) -> HorizontalEdge? {
        switch (model, orientation) {
        case (.iPhoneDuoOuter, .portrait), (.iPhoneDuoInner, .landscape):
            return layoutDirection == .leftToRight ? .trailing : .leading
        case (.iPhoneDuoOuter, .landscape):
            return layoutDirection == .leftToRight ? .leading : .trailing
        default:
            return nil
        }
    }
}
