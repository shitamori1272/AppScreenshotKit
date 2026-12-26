//  VirtualBezelView.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/04/25.
//

import SwiftUI

/// A device-agnostic view that simulates a bezel for screenshot rendering.
struct VirtualBezelView<Content: View>: View {
    let content: Content
    @Environment(\.deviceModel) var model: DeviceViewModel

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ScaleView {
            ZStack(alignment: .center) {
                ScreenContentView {
                    content
                }
                .clipShape(model.screenShape(insetBy: 0))
                .background {
                    if let hinge = model.hingeRect {
                        Capsule()
                            .fill(model.deviceColor)
                            .frame(width: hinge.width, height: hinge.height)
                            .position(x: hinge.midX, y: hinge.midY)
                    }
                }

                model.screenShape(insetBy: -model.bezelWidth / 2)
                    .stroke(lineWidth: model.bezelWidth)
                    .foregroundStyle(.black)
                    .frame(width: model.screenSize.width, height: model.screenSize.height)
                    .overlay {
                        if let dynamicIsland = model.dynamicIdsand {
                            let portrait = model.orientation == .portrait
                            let size = dynamicIsland.size
                            let centerInset = dynamicIsland.topPadding + size.height / 2
                            RoundedRectangle(cornerRadius: dynamicIsland.radius)
                                .fill(.black)
                                .frame(
                                    width: portrait ? size.width : size.height,
                                    height: portrait ? size.height : size.width
                                )
                                .position(
                                    x: portrait ? model.screenSize.width / 2 : centerInset,
                                    y: portrait ? centerInset : model.screenSize.height / 2
                                )
                        }
                        if let camera = model.cameraCutout {
                            Circle()
                                .fill(.black)
                                .frame(width: camera.width, height: camera.height)
                                .position(x: camera.midX, y: camera.midY)
                        }
                    }

                model.screenShape(insetBy: -model.deviceFrameWidth / 2 - model.bezelWidth)
                    .stroke(lineWidth: model.deviceFrameWidth)
                    .foregroundStyle(model.deviceColor)
                    .frame(width: model.screenSize.width, height: model.screenSize.height)
            }
            .frame(width: model.deviceViewSize.width, height: model.deviceViewSize.height)
        }
        .aspectRatio(model.deviceViewSize, contentMode: .fit)
    }
}

#Preview {
    VirtualBezelView {
        NavigationStack {
            VStack {
                Text("Helloworkd")
                    .font(.largeTitle)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.red)
            }
            .navigationTitle("Hellowold")
        }
    }
    .environment(
        \.deviceModel,
        AppScreenshotDevice(
            orientation: .portrait,
            color: .black,
            model: .iPhone17
        )
    )
    .frame(width: 600, height: 600)
}
