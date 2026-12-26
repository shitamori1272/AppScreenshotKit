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
        model: IPad110InchModel = .iPadPro11M4()
    ) -> AppScreenshotSize {
        AppScreenshotSize(iPad: model.device, legacySize: IPad110InchModel.AppScreenshotSizeOption.w1668h2388)
    }

    public static func iPad110Inch(
        model: IPad110InchModel = .iPadPro11M4(),
        size: IPad110InchModel.AppScreenshotSizeOption
    ) -> AppScreenshotSize {
        AppScreenshotSize(device: model.device, size: size)
    }

    public struct IPad110InchModel {
        let device: AppScreenshotDevice

        private init(orientation: DeviceOrientation, color: DeviceColor, model: DeviceModel) {
            device = AppScreenshotDevice(orientation: orientation, color: color, model: model)
        }

        public enum IPadPro11Color {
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
            case w1668h2388
            case w2388h1668
            case w1640h2360
            case w2360h1640
            case w1668h2420
            case w2420h1668
            case w1512h2316
            case w2316h1512

            static let legacySizes: [Self] = [.w1668h2388, .w2388h1668, .w1640h2360, .w2360h1640]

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

        public static func iPadPro11M4(
            color: IPadPro11Color = .spaceGray,
            orientation: DeviceOrientation = .portrait
        ) -> IPad110InchModel {
            Self.init(orientation: orientation, color: color.deviceColor, model: .iPadPro11M4)
        }

        public static func iPadAir11M2(
            color: IPadAirColor = .stardust,
            orientation: DeviceOrientation = .portrait
        ) -> IPad110InchModel {
            Self.init(orientation: orientation, color: color.deviceColor, model: .iPadAir11M2)
        }
    }
}

extension AppScreenshotSize.IPad110InchModel.IPadPro11Color: DeviceColorConvertable {
    var deviceColor: DeviceColor {
        switch self {
        case .spaceGray: .spaceGray
        case .silver: .silver
        }
    }
}

extension AppScreenshotSize.IPad110InchModel.IPadAirColor: DeviceColorConvertable {
    var deviceColor: DeviceColor {
        switch self {
        case .stardust: .stardust
        case .spaceGray: .spaceGray
        case .blue: .blue
        case .purple: .purple
        }
    }
}

extension AppScreenshotSize.IPad110InchModel.IPadPro11Color: CaseIterable {}
extension AppScreenshotSize.IPad110InchModel.IPadAirColor: CaseIterable {}
extension AppScreenshotSize.IPad110InchModel.AppScreenshotSizeOption: CaseIterable {}

extension AppScreenshotSize {
    static var iPadPro11M4All: [AppScreenshotSize] {
        allCases(
            of: .iPadPro11M4,
            color: IPad110InchModel.IPadPro11Color.self,
            sizes: IPad110InchModel.AppScreenshotSizeOption.legacySizes
        )
    }
    static var iPadAir11M2All: [AppScreenshotSize] {
        allCases(
            of: .iPadAir11M2,
            color: IPad110InchModel.IPadAirColor.self,
            sizes: IPad110InchModel.AppScreenshotSizeOption.legacySizes
        )
    }
    static var iPad110InchAll: [AppScreenshotSize] {
        iPadPro11M4All + iPadAir11M2All
            + iPadCases(IPad110InchModel.iPadPro11M5, size: iPad110Inch(model:))
            + iPadCases(IPad110InchModel.iPadAir11M4, size: iPad110Inch(model:))
            + iPadCases(IPad110InchModel.iPadA16, size: iPad110Inch(model:))
            + iPadCases(IPad110InchModel.iPadMiniA20Pro, size: iPad110Inch(model:))
    }
}
