//
//  AppScreenshotSize+iPad130Inch.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/04/27.
//

import Foundation

extension AppScreenshotSize {
    // iPad 13.0インチ
    public static func iPad130Inch(
        model: IPad130InchModel
    ) -> AppScreenshotSize {
        AppScreenshotSize(iPad: model.device)
    }

    public static func iPad130Inch(
        model: IPad130InchModel,
        size: IPad130InchModel.AppScreenshotSizeOption
    ) -> AppScreenshotSize {
        AppScreenshotSize(device: model.device, size: size)
    }

    /// Uses iPad Pro (M5). The canvas and file name differ from `.iPadPro13M5()` because
    /// they are kept from the earlier default model, so existing exports don't change size or path.
    public static func iPad130Inch(
        size: IPad130InchModel.AppScreenshotSizeOption = .w2048h2732
    ) -> AppScreenshotSize {
        var device = IPad130InchModel.iPadPro13M5().device
        device.isDefaultIPad = true
        return AppScreenshotSize(device: device, size: size)
    }

    public struct IPad130InchModel {
        let device: AppScreenshotDevice

        private init(orientation: DeviceOrientation, color: DeviceColor, model: DeviceModel) {
            device = AppScreenshotDevice(orientation: orientation, color: color, model: model)
        }

        public enum AppScreenshotSizeOption: SizeOption {
            case w2048h2732
            case w2732h2048
            case w2064h2752
            case w2752h2064

            var size: CGSize {
                switch self {
                case .w2048h2732: CGSize(width: 2048, height: 2732)
                case .w2732h2048: CGSize(width: 2732, height: 2048)
                case .w2064h2752: CGSize(width: 2064, height: 2752)
                case .w2752h2064: CGSize(width: 2752, height: 2064)
                }
            }
        }

        public static func iPadPro13M5(
            color: IPadProM5Color = .spaceBlack,
            orientation: DeviceOrientation = .portrait
        ) -> IPad130InchModel {
            Self(orientation: orientation, color: color.deviceColor, model: .iPadPro13M5)
        }

        public static func iPadAir13M4(
            color: IPadAirM4Color = .starlight,
            orientation: DeviceOrientation = .portrait
        ) -> IPad130InchModel {
            Self(orientation: orientation, color: color.deviceColor, model: .iPadAir13M4)
        }
    }
}

extension AppScreenshotSize.IPad130InchModel.AppScreenshotSizeOption: CaseIterable {}

extension AppScreenshotSize {
    static var iPad130InchAll: [AppScreenshotSize] {
        iPadCases(IPad130InchModel.iPadPro13M5, size: iPad130Inch(model:))
            + iPadCases(IPad130InchModel.iPadAir13M4, size: iPad130Inch(model:))
    }
}
