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
        model: IPad130InchModel = .iPadPro13M4()
    ) -> AppScreenshotSize {
        AppScreenshotSize(iPad: model.device, legacySize: IPad130InchModel.AppScreenshotSizeOption.w2048h2732)
    }

    public static func iPad130Inch(
        model: IPad130InchModel = .iPadPro13M4(),
        size: IPad130InchModel.AppScreenshotSizeOption
    ) -> AppScreenshotSize {
        AppScreenshotSize(device: model.device, size: size)
    }

    public struct IPad130InchModel {
        let device: AppScreenshotDevice

        private init(orientation: DeviceOrientation, color: DeviceColor, model: DeviceModel) {
            device = AppScreenshotDevice(orientation: orientation, color: color, model: model)
        }

        public enum IPadPro13Color {
            case spaceGray
            case silver
        }

        public enum IPadAirColor {
            case stardust
            case spaceGray
            case blue
            case purple
        }

        public enum AppScreenshotSizeOption: SizeOption {
            case w2048h2732
            case w2732h2048
            case w2064h2752
            case w2752h2064

            static let legacySizes: [Self] = [.w2048h2732, .w2732h2048]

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

        public static func iPadPro13M4(
            color: IPadPro13Color = .spaceGray,
            orientation: DeviceOrientation = .portrait
        ) -> IPad130InchModel {
            Self.init(orientation: orientation, color: color.deviceColor, model: .iPadPro13M4)
        }

        public static func iPadAir13M2(
            color: IPadAirColor = .stardust,
            orientation: DeviceOrientation = .portrait
        ) -> IPad130InchModel {
            Self.init(orientation: orientation, color: color.deviceColor, model: .iPadAir13M2)
        }
    }
}

extension AppScreenshotSize.IPad130InchModel.IPadPro13Color: DeviceColorConvertable {
    var deviceColor: DeviceColor {
        switch self {
        case .spaceGray: .spaceGray
        case .silver: .silver
        }
    }
}

extension AppScreenshotSize.IPad130InchModel.IPadAirColor: DeviceColorConvertable {
    var deviceColor: DeviceColor {
        switch self {
        case .stardust: .stardust
        case .spaceGray: .spaceGray
        case .blue: .blue
        case .purple: .purple
        }
    }
}

extension AppScreenshotSize.IPad130InchModel.IPadPro13Color: CaseIterable {}
extension AppScreenshotSize.IPad130InchModel.IPadAirColor: CaseIterable {}
extension AppScreenshotSize.IPad130InchModel.AppScreenshotSizeOption: CaseIterable {}

extension AppScreenshotSize {

    static var iPadPro13M4All: [AppScreenshotSize] {
        allCases(
            of: .iPadPro13M4,
            color: IPad130InchModel.IPadPro13Color.self,
            sizes: IPad130InchModel.AppScreenshotSizeOption.legacySizes
        )
    }
    static var iPadAir13M2All: [AppScreenshotSize] {
        allCases(
            of: .iPadAir13M2,
            color: IPad130InchModel.IPadAirColor.self,
            sizes: IPad130InchModel.AppScreenshotSizeOption.legacySizes
        )
    }

    static var iPad130InchAll: [AppScreenshotSize] {
        iPadPro13M4All + iPadAir13M2All
            + iPadCases(IPad130InchModel.iPadPro13M5, size: iPad130Inch(model:))
            + iPadCases(IPad130InchModel.iPadAir13M4, size: iPad130Inch(model:))
    }
}
