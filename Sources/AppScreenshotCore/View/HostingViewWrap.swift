//
//  HostingViewWrap.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/05/10.
//

import SwiftUI

struct HostingViewWrap<Content: View>: View {
    @Environment(\.deviceModel) private var device
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        if device.model.isIPhoneDuo || device.model.usesNativeIPadCanvas {
            let insets = device.safeAreaInsets
            content
                .safeAreaInset(edge: .top, spacing: 0) { Color.clear.frame(height: insets.top) }
                .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: insets.bottom) }
                .safeAreaInset(edge: .leading, spacing: 0) { Color.clear.frame(width: insets.leading) }
                .safeAreaInset(edge: .trailing, spacing: 0) { Color.clear.frame(width: insets.trailing) }
                .ignoresSafeArea()
        } else {
            #if canImport(UIKit)
                HostedContent { content }
            #else
                content
            #endif
        }
    }
}

#if canImport(UIKit)
    /// A UIViewControllerRepresentable that wraps SwiftUI content for UIKit hosting.
    private struct HostedContent<Content: View>: UIViewControllerRepresentable {

        let content: Content

        init(@ViewBuilder content: () -> Content) {
            self.content = content()
        }

        func makeUIViewController(context: Context) -> UIViewController {
            let myViewController = UIHostingController(rootView: content)

            // Use safeAreaInsets from environment's deviceModel if available
            let deviceModel = context.environment.deviceModel
            let insets = deviceModel.safeAreaInsets
            myViewController.additionalSafeAreaInsets = UIEdgeInsets(
                top: insets.top,
                left: insets.leading,
                bottom: insets.bottom,
                right: insets.trailing
            )

            return myViewController
        }

        /// Updates the hosted view controller’s safe area insets when the device model changes.
        func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
            // Update safe area insets if device model changes
            let deviceModel = context.environment.deviceModel
            let insets = deviceModel.safeAreaInsets
            uiViewController.additionalSafeAreaInsets = UIEdgeInsets(
                top: insets.top,
                left: insets.leading,
                bottom: insets.bottom,
                right: insets.trailing
            )
        }
    }
#endif
