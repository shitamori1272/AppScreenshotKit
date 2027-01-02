//
//  DeviceView.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/04/25.
//

import Foundation
import SwiftUI

/// A view that renders content within a device bezel (frame).
///
/// This view provides a convenient way to display your app's content within a realistic
/// device frame, making your App Store screenshots more visually appealing and contextual.
/// It supports both virtual bezels and Apple's official device frames.
public struct DeviceView<Content: View>: View {

    @Environment(\.renderingStrategy) var renderingStrategy
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.deviceModel) private var device
    let content: Content
    private var showsStatusBar = false
    private var showsHomeIndicator = false

    /// Creates a new device view with the specified content.
    ///
    /// - Parameter content: A closure that returns the content to display within the device frame.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        let bezelDirection = device.model.isIPhoneDuo ? LayoutDirection.leftToRight : layoutDirection
        let screen = content.environment(\.layoutDirection, layoutDirection)
        Group {
            switch renderingStrategy {
            case .virtual:
                VirtualBezelView { screen }
            case .appleResource(let resource):
                // If the bezel is missing, the export throws instead of returning this rendering.
                if let imageData = resource.imageData() {
                    Bezel(bezelImageData: imageData) { screen }
                }
            }
        }
        .environment(\.layoutDirection, bezelDirection)
        .environment(\.statusBarShown, showsStatusBar)
        .environment(\.homeIndicatorShown, showsHomeIndicator)
    }

    /// Configures the view to display a status bar in the device frame.
    ///
    /// - Returns: A modified view with the status bar displayed.
    public func statusBarShown() -> Self {
        var copy = self
        copy.showsStatusBar = true
        return copy
    }

    /// Shows or hides the home indicator at the bottom of the screen.
    /// The indicator is hidden by default.
    /// Its translucent color depends on the content behind it, not on the color scheme.
    public func homeIndicatorShown(_ shown: Bool = true) -> Self {
        var copy = self
        copy.showsHomeIndicator = shown
        return copy
    }
}

/// Defines the rendering strategy for device bezels.
///
/// - virtual: Uses a programmatically generated device frame.
/// - appleResource: Uses Apple's official device frames loaded from the provided resource.
enum RenderingStrategy {
    case virtual
    case appleResource(AppleBezelResource)
}
