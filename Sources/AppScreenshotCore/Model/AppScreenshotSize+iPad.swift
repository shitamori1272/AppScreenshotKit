import Foundation

extension AppScreenshotSize {
    public enum IPadProM5Color: CaseIterable {
        case spaceBlack, silver

        var deviceColor: DeviceColor {
            switch self {
            case .spaceBlack: .spaceBlack
            case .silver: .silver
            }
        }
    }

    public enum IPadAirM4Color: CaseIterable {
        case starlight, purple, spaceGray, blue

        var deviceColor: DeviceColor {
            switch self {
            case .starlight: .starlight
            case .purple: .purple
            case .spaceGray: .spaceGray
            case .blue: .blue
            }
        }
    }

    public enum IPadA16Color: CaseIterable {
        case silver, yellow, blue, pink

        var deviceColor: DeviceColor {
            switch self {
            case .silver: .silver
            case .yellow: .yellow
            case .blue: .blue
            case .pink: .pink
            }
        }
    }

    public enum IPadMiniA20ProColor: CaseIterable {
        case midnight, starlight

        var deviceColor: DeviceColor {
            switch self {
            case .midnight: .midnight
            case .starlight: .starlight
            }
        }
    }

    private struct NativeIPadSize: SizeOption {
        let size: CGSize
    }

    init(iPad device: AppScreenshotDevice, legacySize: SizeOption) {
        guard device.model.usesNativeIPadCanvas else {
            self.init(device: device, size: legacySize)
            return
        }
        self.init(device: device, size: NativeIPadSize(size: device.appldeBezelDefinition.screenRect.size))
    }

    static func iPadCases<Color: CaseIterable, Model>(
        _ makeModel: (Color, DeviceOrientation) -> Model,
        size: (Model) -> Self
    ) -> [Self] {
        DeviceOrientation.allCases.flatMap { orientation in
            Color.allCases.map { size(makeModel($0, orientation)) }
        }
    }
}
