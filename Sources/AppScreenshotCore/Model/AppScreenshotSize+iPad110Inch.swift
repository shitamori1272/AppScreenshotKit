//
//  AppScreenshotSize+iPad110Inch.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/04/27.
//

import Foundation

extension AppScreenshotSize {
    // iPad 11.0インチ
    public static func iPad110Inch(
        model: IPad110InchModel
    ) -> AppScreenshotSize {
        AppScreenshotSize(iPad: model.device)
    }

    public static func iPad110Inch(
        model: IPad110InchModel,
        size: IPad110InchModel.AppScreenshotSizeOption
    ) -> AppScreenshotSize {
        AppScreenshotSize(device: model.device, size: size)
    }

    /// Uses iPad Pro (M5). The canvas and file name differ from `.iPadPro11M5()` because
    /// they are kept from the earlier default model, so existing exports don't change size or path.
    public static func iPad110Inch(
        size: IPad110InchModel.AppScreenshotSizeOption = .w1668h2388
    ) -> AppScreenshotSize {
        var device = IPad110InchModel.iPadPro11M5().device
        device.isDefaultIPad = true
        return AppScreenshotSize(device: device, size: size)
    }

    public struct IPad110InchModel {
        let device: AppScreenshotDevice

        private init(orientation: DeviceOrientation, color: DeviceColor, model: DeviceModel) {
            device = AppScreenshotDevice(orientation: orientation, color: color, model: model)
        }

        public enum AppScreenshotSizeOption: SizeOption {
            case w1668h2388
            case w2388h1668
            case w1640h2360
            case w2360h1640
            case w1668h2420
            case w2420h1668
            case w1512h2316
            case w2316h1512

            var size: CGSize {
                switch self {
                case .w1668h2388: CGSize(width: 1668, height: 2388)
                case .w2388h1668: CGSize(width: 2388, height: 1668)
                case .w1640h2360: CGSize(width: 1640, height: 2360)
                case .w2360h1640: CGSize(width: 2360, height: 1640)
                case .w1668h2420: CGSize(width: 1668, height: 2420)
                case .w2420h1668: CGSize(width: 2420, height: 1668)
                case .w1512h2316: CGSize(width: 1512, height: 2316)
                case .w2316h1512: CGSize(width: 2316, height: 1512)
                }
            }
        }

        public static func iPadPro11M5(
            color: IPadProM5Color = .spaceBlack,
            orientation: DeviceOrientation = .portrait
        ) -> IPad110InchModel {
            Self(orientation: orientation, color: color.deviceColor, model: .iPadPro11M5)
        }

        public static func iPadAir11M4(
            color: IPadAirM4Color = .starlight,
            orientation: DeviceOrientation = .portrait
        ) -> IPad110InchModel {
            Self(orientation: orientation, color: color.deviceColor, model: .iPadAir11M4)
        }

        public static func iPadA16(
            color: IPadA16Color = .silver,
            orientation: DeviceOrientation = .portrait
        ) -> IPad110InchModel {
            Self(orientation: orientation, color: color.deviceColor, model: .iPadA16)
        }

        public static func iPadMiniA20Pro(
            color: IPadMiniA20ProColor = .midnight,
            orientation: DeviceOrientation = .portrait
        ) -> IPad110InchModel {
            Self(orientation: orientation, color: color.deviceColor, model: .iPadMiniA20Pro)
        }
    }
}

extension AppScreenshotSize.IPad110InchModel.AppScreenshotSizeOption: CaseIterable {}

extension AppScreenshotSize {
    static var iPad110InchAll: [AppScreenshotSize] {
        iPadCases(IPad110InchModel.iPadPro11M5, size: iPad110Inch(model:))
            + iPadCases(IPad110InchModel.iPadAir11M4, size: iPad110Inch(model:))
            + iPadCases(IPad110InchModel.iPadA16, size: iPad110Inch(model:))
            + iPadCases(IPad110InchModel.iPadMiniA20Pro, size: iPad110Inch(model:))
    }
}
