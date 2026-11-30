//
//  ScreenContentView.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/04/25.
//

import SwiftUI

/// A view that renders the main screen content for a device, including status bar handling.
struct ScreenContentView<Content: View>: View {

    let content: Content
    @Environment(\.deviceModel) var model: DeviceViewModel
    @Environment(\.statusBarShown) var statusBarShown

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        HostingViewWrap {
            content
                .overlay(alignment: .top) {
                    if statusBarShown, model.statusBarPlacement == .top {
                        HStack(spacing: 0) {
                            Text("09:41")
                                .font(.system(size: 17, weight: .semibold))
                                .padding(.leading)
                                .padding(.leading)
                                .padding(.trailing, 6)

                            if let dynamicIdsand = model.dynamicIdsand {
                                Spacer()
                                    .frame(minWidth: dynamicIdsand.size.width)
                            } else {
                                Spacer()
                            }

                            HStack(spacing: 7) {

                                Image(systemName: "cellularbars")
                                    .font(.system(size: 17))
                                    .padding(.leading, 6)

                                Image(systemName: "wifi")
                                    .font(.system(size: 17))

                                Image(systemName: "battery.100percent")
                                    .font(.system(size: 17))
                                    .padding(.trailing)
                            }
                            .padding(.trailing)
                        }
                        .foregroundStyle(.primary)
                        .frame(height: model.safeAreaInsets.top)
                        .ignoresSafeArea()
                    }
                }
        }
        .frame(width: model.screenSize.width, height: model.screenSize.height)
        #if canImport(UIKit)
            .background(Color(uiColor: .systemBackground))
        #elseif canImport(AppKit)
            .background(Color(NSColor.windowBackgroundColor))
        #endif
        .overlay(alignment: .topLeading) {
            if statusBarShown, case .side(let centerX, let top) = model.statusBarPlacement {
                DuoSideStatusBar()
                    .position(x: centerX, y: top + 33)
            }
        }
        .clipShape(model.screenShape(insetBy: 0))
    }
}

private struct DuoSideStatusBar: View {
    var body: some View {
        VStack(spacing: 6) {
            Text(verbatim: "09:41")
                .font(.system(size: 16, weight: .semibold))
                .frame(height: 20)
            ZStack {
                Circle()
                    .inset(by: 1.5)
                    .trim(from: 0, to: 2.0 / 3)
                    .stroke(style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(150))
                ForEach(0..<4) { index in
                    let angle = Angle.degrees(57 + Double(index) * 22)
                    Circle()
                        .fill(.secondary)
                        .frame(width: 4, height: 4)
                        .offset(x: 18.5 * cos(angle.radians), y: 18.5 * sin(angle.radians))
                }
                Image(systemName: "wifi")
                    .font(.system(size: 15, weight: .bold))
            }
            .frame(width: 40, height: 40)
        }
        .foregroundStyle(.primary)
        .fixedSize()
    }
}
