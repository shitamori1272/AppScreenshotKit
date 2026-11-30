import Foundation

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

    /// The outer display of a closed iPhone Duo. The canvas follows the device orientation.
    public static func iPhoneDuoOuter(
        color: IPhoneDuoColor = .nightSky,
        orientation: DeviceOrientation = .portrait
    ) -> Self {
        iPhoneDuo(.iPhoneDuoOuter, color: color, orientation: orientation)
    }

    /// The inner display of a fully open iPhone Duo. The canvas follows the device orientation.
    public static func iPhoneDuoInner(
        color: IPhoneDuoColor = .nightSky,
        orientation: DeviceOrientation = .portrait
    ) -> Self {
        iPhoneDuo(.iPhoneDuoInner, color: color, orientation: orientation)
    }

    private struct DuoScreenshotSize: SizeOption {
        let size: CGSize
    }

    private static func iPhoneDuo(_ model: DeviceModel, color: IPhoneDuoColor, orientation: DeviceOrientation) -> Self {
        let device = AppScreenshotDevice(orientation: orientation, color: color.deviceColor, model: model)
        let points = device.screenSize
        return Self(
            device: device,
            size: DuoScreenshotSize(size: CGSize(width: points.width * 3, height: points.height * 3))
        )
    }

    static var iPhoneDuoAll: [Self] {
        DeviceOrientation.allCases.flatMap { orientation in
            IPhoneDuoColor.allCases.flatMap { color in
                [
                    iPhoneDuoOuter(color: color, orientation: orientation),
                    iPhoneDuoInner(color: color, orientation: orientation),
                ]
            }
        }
    }
}
