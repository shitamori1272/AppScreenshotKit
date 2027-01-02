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
    @Environment(\.homeIndicatorShown) private var homeIndicatorShown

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
        .overlay(alignment: .topTrailing) {
            if statusBarShown {
                let clock = Text(verbatim: "9:41")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .frame(height: 20)
                let inset = 48 - DuoSignalRing.diameter / 2
                Group {
                    switch model.statusBarPlacement {
                    case .topTrailing:
                        HStack(spacing: 16) {
                            clock
                            DuoSignalRing()
                        }
                        .padding(.top, inset)
                    case .side(let top):
                        VStack(spacing: 6.5) {
                            clock
                            DuoSignalRing()
                        }
                        .padding(.top, top)
                    case .top, .hidden:
                        EmptyView()
                    }
                }
                .foregroundStyle(.primary)
                .fixedSize()
                .padding(.trailing, inset)
            }
        }
        .overlay(alignment: .bottom) {
            if homeIndicatorShown {
                // The system picks the color from the content behind the indicator, not from the color scheme.
                // This fill approximates it on light, gray, and dark content, as measured in iOS 27.3 simulators.
                // iPhone Air shares it even though its simulator draws a flatter, higher-contrast indicator in portrait.
                Capsule()
                    .fill(Color(white: 0.23).opacity(0.78))
                    .frame(width: model.homeIndicator.size.width, height: model.homeIndicator.size.height)
                    .padding(.bottom, model.homeIndicator.bottomPadding)
            }
        }
    }
}

private struct DuoSignalRing: View {
    static let diameter: CGFloat = 41

    var body: some View {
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
                    .offset(x: 19 * cos(angle.radians), y: 19 * sin(angle.radians))
            }
            Image(systemName: "wifi")
                .font(.system(size: 15, weight: .bold))
        }
        .frame(width: Self.diameter, height: Self.diameter)
    }
}
