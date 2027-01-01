//
//  AppleDesignResourceBezelDefinition.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/05/01.
//
// This struct defines bezel image and screen rect information for Apple device models and orientations.

import Foundation

/// Defines bezel image and screen rect information for Apple device models and orientations.
struct AppleDesignResourceBezelDefinition {
    let imageSize: CGSize
    let screenRect: CGRect

    /// Initializes bezel definition for a given device model and orientation.
    /// - Parameters:
    ///   - deviceModel: The device model (e.g., iPhone16ProMax).
    ///   - orientation: The device orientation (portrait or landscape).
    init(deviceModel: DeviceModel, orientation: DeviceOrientation) {
        switch deviceModel {
        case .iPhoneDuoOuter:
            switch orientation {
            case .portrait:
                imageSize = CGSize(width: 1574, height: 2194)
                screenRect = CGRect(x: 88, y: 80, width: 1398, height: 2034)
            case .landscape:
                imageSize = CGSize(width: 2194, height: 1574)
                screenRect = CGRect(x: 80, y: 88, width: 2034, height: 1398)
            }
        case .iPhoneDuoInner:
            switch orientation {
            case .portrait:
                imageSize = CGSize(width: 2247, height: 3093)
                screenRect = CGRect(x: 120, y: 120, width: 2007, height: 2853)
            case .landscape:
                imageSize = CGSize(width: 3093, height: 2247)
                screenRect = CGRect(x: 120, y: 120, width: 2853, height: 2007)
            }
        case .iPhone18ProMax, .iPhone17ProMax:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 1470, height: 3000)
                self.screenRect = CGRect(x: 75, y: 66, width: 1320, height: 2868)
            case .landscape:
                self.imageSize = CGSize(width: 3000, height: 1470)
                let screenY: CGFloat = deviceModel == .iPhone18ProMax ? 76 : 75
                self.screenRect = CGRect(x: 66, y: screenY, width: 2868, height: 1320)
            }
        case .iPhoneAir:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 1380, height: 2880)
                self.screenRect = CGRect(x: 60, y: 72, width: 1260, height: 2736)
            case .landscape:
                self.imageSize = CGSize(width: 2880, height: 1380)
                self.screenRect = CGRect(x: 72, y: 60, width: 2736, height: 1260)
            }
        case .iPhone18Pro, .iPhone17Pro:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 1350, height: 2760)
                self.screenRect = CGRect(x: 72, y: 69, width: 1206, height: 2622)
            case .landscape:
                self.imageSize = CGSize(width: 2760, height: 1350)
                self.screenRect = CGRect(x: 69, y: 72, width: 2622, height: 1206)
            }
        case .iPhone17:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 1350, height: 2760)
                self.screenRect = CGRect(x: 72, y: 69, width: 1206, height: 2622)
            case .landscape:
                self.imageSize = CGSize(width: 2760, height: 1350)
                self.screenRect = CGRect(x: 69, y: 72, width: 2622, height: 1206)
            }
        case .iPhone16ProMax:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 1470, height: 3000)
                self.screenRect = CGRect(x: 75, y: 66, width: 1320, height: 2868)
            case .landscape:
                self.imageSize = CGSize(width: 3000, height: 1470)
                self.screenRect = CGRect(x: 66, y: 75, width: 2868, height: 1320)
            }
        case .iPhone16Plus:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 1470, height: 2970)
                self.screenRect = CGRect(x: 90, y: 87, width: 1290, height: 2796)
            case .landscape:
                self.imageSize = CGSize(width: 2970, height: 1470)
                self.screenRect = CGRect(x: 87, y: 90, width: 2796, height: 1290)
            }
        case .iPhone16Pro:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 1350, height: 2760)
                self.screenRect = CGRect(x: 72, y: 69, width: 1206, height: 2622)
            case .landscape:
                self.imageSize = CGSize(width: 2760, height: 1350)
                self.screenRect = CGRect(x: 69, y: 72, width: 2622, height: 1206)
            }
        case .iPhone16:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 1359, height: 2736)
                self.screenRect = CGRect(x: 90, y: 90, width: 1179, height: 2556)
            case .landscape:
                self.imageSize = CGSize(width: 2736, height: 1359)
                self.screenRect = CGRect(x: 90, y: 90, width: 2556, height: 1179)
            }
        case .iPadPro11M5:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 1880, height: 2640)
                self.screenRect = CGRect(x: 106, y: 110, width: 1668, height: 2420)
            case .landscape:
                self.imageSize = CGSize(width: 2640, height: 1880)
                self.screenRect = CGRect(x: 110, y: 106, width: 2420, height: 1668)
            }
        case .iPadPro13M5:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 2300, height: 3000)
                self.screenRect = CGRect(x: 118, y: 124, width: 2064, height: 2752)
            case .landscape:
                self.imageSize = CGSize(width: 3000, height: 2300)
                self.screenRect = CGRect(x: 124, y: 118, width: 2752, height: 2064)
            }
        case .iPadAir11M4:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 1900, height: 2620)
                self.screenRect = CGRect(x: 130, y: 130, width: 1640, height: 2360)
            case .landscape:
                self.imageSize = CGSize(width: 2620, height: 1900)
                self.screenRect = CGRect(x: 130, y: 130, width: 2360, height: 1640)
            }
        case .iPadAir13M4:
            switch orientation {
            case .portrait:
                self.imageSize = CGSize(width: 2300, height: 2980)
                self.screenRect = CGRect(x: 126, y: 124, width: 2048, height: 2732)
            case .landscape:
                self.imageSize = CGSize(width: 2980, height: 2300)
                self.screenRect = CGRect(x: 124, y: 126, width: 2732, height: 2048)
            }
        case .iPadA16:
            switch orientation {
            case .portrait:
                imageSize = CGSize(width: 2040, height: 2760)
                screenRect = CGRect(x: 200, y: 200, width: 1640, height: 2360)
            case .landscape:
                imageSize = CGSize(width: 2760, height: 2040)
                screenRect = CGRect(x: 200, y: 200, width: 2360, height: 1640)
            }
        case .iPadMiniA20Pro:
            switch orientation {
            case .portrait:
                imageSize = CGSize(width: 1772, height: 2576)
                screenRect = CGRect(x: 130, y: 130, width: 1512, height: 2316)
            case .landscape:
                imageSize = CGSize(width: 2576, height: 1772)
                screenRect = CGRect(x: 130, y: 130, width: 2316, height: 1512)
            }
        }
    }
}
