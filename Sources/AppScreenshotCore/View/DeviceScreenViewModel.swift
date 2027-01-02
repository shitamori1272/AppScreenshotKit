//
//  DeviceScreenViewModel.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/05/05.
//

import Foundation
import SwiftUI

enum ScreenshotStatusBarPlacement: Equatable {
    case top
    case topTrailing
    case side(top: CGFloat)
    case hidden
}

/// ViewModel for the home indicator, in points of `screenSize`.
struct HomeIndicatorViewModel: Equatable {
    let size: CGSize
    let bottomPadding: CGFloat
}

/// Protocol for providing device screen information for rendering screenshots.
protocol DeviceScreenViewModel {
    var screenSize: CGSize { get }
    var statusBarPlacement: ScreenshotStatusBarPlacement { get }
    var homeIndicator: HomeIndicatorViewModel { get }
    var safeAreaInsets: EdgeInsets { get }
    var horizontalSizeClass: UserInterfaceSizeClass { get }
    var verticalSizeClass: UserInterfaceSizeClass { get }
}

/// Extension that can not be estimated from Bezel Image
extension AppScreenshotDevice: DeviceScreenViewModel {

    var statusBarPlacement: ScreenshotStatusBarPlacement {
        switch (model, orientation) {
        case (.iPhoneDuoOuter, .portrait): .side(top: 83)
        case (.iPhoneDuoOuter, .landscape): .hidden
        case (.iPhoneDuoInner, .portrait): .topTrailing
        case (.iPhoneDuoInner, .landscape): .side(top: 30)
        default: .top
        }
    }

    // Measured in iOS 27.3 simulators in native screen points.
    var homeIndicator: HomeIndicatorViewModel {
        let portrait = orientation == .portrait
        let width: CGFloat =
            switch model {
            case .iPhoneDuoOuter: portrait ? 167 : 174
            case .iPhoneDuoInner: portrait ? 239 : 245
            case .iPhone18ProMax, .iPhone17ProMax, .iPhone16ProMax: portrait ? 157 : 246
            case .iPhone16Plus: portrait ? 154 : 240
            case .iPhoneAir: portrait ? 150 : 234
            case .iPhone18Pro, .iPhone17Pro, .iPhone17, .iPhone16Pro: portrait ? 144 : 225
            case .iPhone16: portrait ? 140 : 219
            case .iPadPro11M5, .iPadAir11M4, .iPadA16, .iPadMiniA20Pro: portrait ? 273 : 315
            case .iPadPro13M5, .iPadAir13M4: portrait ? 315 : 345
            }
        let isPad = model.category == .iPad
        // `screenSize` differs from the native size on some models, so keep the indicator in proportion.
        let nativeWidth = appldeBezelDefinition.imageSize.width / (isPad ? 2 : 3)
        let scale = deviceViewSize.width / nativeWidth
        return HomeIndicatorViewModel(
            size: CGSize(width: width * scale, height: (isPad ? 5.5 : 5) * scale),
            bottomPadding: (isPad ? 7.5 : 8) * scale
        )
    }

    var screenSize: CGSize {
        switch model {
        case .iPhoneDuoOuter:
            return orientation == .portrait ? CGSize(width: 466, height: 678) : CGSize(width: 678, height: 466)
        case .iPhoneDuoInner:
            return orientation == .portrait ? CGSize(width: 669, height: 951) : CGSize(width: 951, height: 669)
        case .iPhone18ProMax, .iPhone17ProMax, .iPhone16ProMax:
            return switch orientation {
            case .portrait: CGSize(width: 440, height: 956)
            case .landscape: CGSize(width: 956, height: 440)
            }
        case .iPhoneAir, .iPhone16Plus:
            return switch orientation {
            case .portrait: CGSize(width: 430, height: 932)
            case .landscape: CGSize(width: 932, height: 430)
            }
        case .iPhone18Pro, .iPhone17Pro, .iPhone16Pro:
            return switch orientation {
            case .portrait: CGSize(width: 402, height: 874)
            case .landscape: CGSize(width: 874, height: 402)
            }
        case .iPhone17, .iPhone16:
            return switch orientation {
            case .portrait: CGSize(width: 390, height: 844)
            case .landscape: CGSize(width: 844, height: 390)
            }
        case .iPadPro11M5, .iPadPro13M5, .iPadAir11M4, .iPadAir13M4, .iPadA16, .iPadMiniA20Pro:
            let pixels = appldeBezelDefinition.screenRect.size
            return CGSize(width: pixels.width / 2, height: pixels.height / 2)
        }
    }
    var safeAreaInsets: EdgeInsets {
        switch model {
        case .iPhoneDuoOuter:
            return switch orientation {
            case .portrait: EdgeInsets(top: 0, leading: 0, bottom: 34, trailing: 84)
            case .landscape: EdgeInsets(top: 0, leading: 84, bottom: 34, trailing: 0)
            }
        case .iPhoneDuoInner:
            return switch orientation {
            case .portrait: EdgeInsets(top: 82, leading: 0, bottom: 34, trailing: 0)
            case .landscape: EdgeInsets(top: 0, leading: 0, bottom: 34, trailing: 84)
            }
        case .iPhone18Pro, .iPhone18ProMax:
            return switch orientation {
            case .portrait: EdgeInsets(top: 62, leading: 0, bottom: 34, trailing: 0)
            case .landscape: EdgeInsets(top: 0, leading: 62, bottom: 20, trailing: 62)
            }
        case .iPhone17ProMax, .iPhone16ProMax, .iPhone17Pro, .iPhone16Pro:
            return switch orientation {
            case .portrait: EdgeInsets(top: 62, leading: 0, bottom: 34, trailing: 0)
            case .landscape: EdgeInsets(top: 0, leading: 62, bottom: 21, trailing: 62)
            }
        case .iPhoneAir, .iPhone16Plus:
            return switch orientation {
            case .portrait: EdgeInsets(top: 59, leading: 0, bottom: 34, trailing: 0)
            case .landscape: EdgeInsets(top: 0, leading: 59, bottom: 21, trailing: 59)
            }
        case .iPhone17, .iPhone16:
            return switch orientation {
            case .portrait: EdgeInsets(top: 59, leading: 0, bottom: 34, trailing: 0)
            case .landscape: EdgeInsets(top: 0, leading: 59, bottom: 21, trailing: 59)
            }
        case .iPadPro11M5, .iPadPro13M5, .iPadAir11M4, .iPadAir13M4, .iPadA16, .iPadMiniA20Pro:
            return EdgeInsets(top: 32, leading: 0, bottom: 20, trailing: 0)
        }
    }

    var horizontalSizeClass: UserInterfaceSizeClass {
        if model == .iPhoneDuoInner { return .regular }
        switch model.category {
        case .iPad:
            // iPadは常にregular
            return .regular
        case .iPhone:
            switch orientation {
            case .portrait:
                return .compact
            case .landscape:
                // Plus/Max系はlandscapeでregular
                switch model {
                case .iPhone18ProMax, .iPhone17ProMax, .iPhoneAir, .iPhone16ProMax, .iPhone16Plus:
                    return .regular
                default:
                    return .compact
                }
            }
        }
    }

    var verticalSizeClass: UserInterfaceSizeClass {
        if model == .iPhoneDuoInner { return .regular }
        switch model.category {
        case .iPad:
            // iPadは常にregular
            return .regular
        case .iPhone:
            switch orientation {
            case .portrait:
                return .regular
            case .landscape:
                return .compact
            }
        }
    }
}
