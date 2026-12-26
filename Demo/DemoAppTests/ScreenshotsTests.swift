//
//  ScreenshotsTests.swift
//  DemoAppTests
//
//  Verifies Material and iPhone Duo exports through a hosted UIApplication.
//

import AppScreenshotKit
import AppScreenshotKitTestTools
import Foundation
import SwiftUI
import Testing
import UIKit

@testable import DemoApp

@AppScreenshot(.iPhone69Inch())
struct MaterialDemo: View {
    var body: some View {
        MaterialDemoView()
    }
}

@MainActor
@Test func exportMaterialScreenshot() throws {
    let exporter = AppScreenshotExporter(
        option: .file(
            outputURL: URL(fileURLWithPath: NSTemporaryDirectory())
                .appendingPathComponent("AppScreenshotKitMaterialDemo"),
            imageFormat: .jpeg(compressionQuality: 0.6)
        )
    )

    let outputs = try exporter.export(MaterialDemo.self)
    #expect(outputs.count == 1)
    #expect(!outputs[0].imageData.isEmpty)
}

@AppScreenshot(
    .iPhoneDuoOuter(),
    .iPhoneDuoOuter(orientation: .landscape),
    .iPhoneDuoOuter(color: .starWhite),
    .iPhoneDuoInner(color: .starWhite),
    .iPhoneDuoInner(color: .starWhite, pose: .partiallyOpen),
    .iPhoneDuoInner(color: .starWhite, orientation: .landscape),
    .iPhoneDuoInner(color: .starWhite, orientation: .landscape, pose: .partiallyOpen),
    options: .locale([Locale(identifier: "en_US")])
)
struct DuoDemo: View {
    var body: some View {
        DeviceView { FocusTimer() }
            .homeIndicatorShown()
            .statusBarShown()
            .environment(\.colorScheme, .light)
    }

    private struct FocusTimer: View {
        @Environment(\.verticalSizeClass) private var verticalSizeClass
        @Environment(\.appScreenshotEnvironment) private var screenshot

        private let ink = Color(red: 0.04, green: 0.29, blue: 0.26)
        private let mint = Color(red: 0.83, green: 0.96, blue: 0.89)

        var body: some View {
            Group {
                if let fold = screenshot.device.simulatedFoldAxis {
                    let layout =
                        fold == .horizontal
                        ? AnyLayout(VStackLayout(spacing: 0))
                        : AnyLayout(HStackLayout(spacing: 0))
                    layout {
                        timer
                            .padding(64)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(mint.gradient)
                        session
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(.white)
                    }
                    .ignoresSafeArea()
                } else {
                    let layout =
                        verticalSizeClass == .compact
                        ? AnyLayout(HStackLayout(spacing: 32))
                        : AnyLayout(VStackLayout(spacing: 36))
                    layout {
                        timer
                        session
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(mint.gradient)
                }
            }
            .foregroundStyle(ink)
            .fontDesign(.rounded)
        }

        private var timer: some View {
            Circle()
                .stroke(ink.opacity(0.1), lineWidth: 16)
                .overlay {
                    Circle()
                        .trim(from: 0, to: 0.7)
                        .stroke(ink.gradient, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                .overlay {
                    VStack {
                        Image(systemName: "leaf.fill").font(.title)
                        Text("17:30")
                            .font(.system(size: 76, weight: .medium, design: .rounded))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                    .padding(32)
                }
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: 336, maxHeight: 336)
        }

        private var session: some View {
            VStack(spacing: 8) {
                Text("Deep work").font(.largeTitle.bold())
                Text("Session 2 of 4").font(.headline).foregroundStyle(.secondary)
                HStack(spacing: 36) {
                    Image(systemName: "arrow.counterclockwise")
                    Image(systemName: "pause.circle.fill").font(.system(size: 72))
                    Image(systemName: "forward.end.fill")
                }
                .font(.title2)
                .padding(.top, 12)
            }
        }
    }
}

@MainActor
@Test func exportDuoDisplays() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    let exporter = AppScreenshotExporter(option: .file(outputURL: directory))
    let outputs = try exporter.export(DuoDemo.self)
    let expected = [
        ("iPhone_5_4_inch/DuoDemo-Night Sky-Portrait.png", 1398, 2034),
        ("iPhone_5_4_inch/DuoDemo-Night Sky-Landscape.png", 2034, 1398),
        ("iPhone_5_4_inch/DuoDemo-Star White-Portrait.png", 1398, 2034),
        ("iPhone_7_6_inch/DuoDemo-Star White-Portrait.png", 2007, 2853),
        ("iPhone_7_6_inch/DuoDemo-Star White-Portrait-PartiallyOpen.png", 2007, 2853),
        ("iPhone_7_6_inch/DuoDemo-Star White-Landscape.png", 2853, 2007),
        ("iPhone_7_6_inch/DuoDemo-Star White-Landscape-PartiallyOpen.png", 2853, 2007),
    ]
    #expect(outputs.count == expected.count)
    var centers: [String: Data] = [:]
    for (name, width, height) in expected {
        let url = directory.appending(path: "en_US/" + name)
        let data = try Data(contentsOf: url)
        Attachment.record(data, named: name.replacing("/", with: "-"))
        let image = try #require(UIImage(data: data)?.cgImage)
        #expect(image.width == width)
        #expect(image.height == height)
        try checkScreenEdges(image, name: name)

        if name.hasPrefix("iPhone_7_6_inch/") {
            let region = CGRect(x: width / 3, y: height / 3, width: width / 3, height: height / 3)
            let center = try #require(image.cropping(to: region))
            centers[name] = UIImage(cgImage: center).pngData()
        }
    }
    for orientation in ["Portrait", "Landscape"] {
        let base = "iPhone_7_6_inch/DuoDemo-Star White-\(orientation)"
        let open = try #require(centers[base + ".png"])
        let folded = try #require(centers[base + "-PartiallyOpen.png"])
        #expect(open != folded, "The \(orientation) timer should move away from the fold.")
    }
}

private func checkScreenEdges(_ image: CGImage, name: String) throws {
    let w = image.width
    let h = image.height
    let context = try #require(
        CGContext(
            data: nil,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: w,
            space: nil,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.alphaOnly.rawValue)
        )
    )
    context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    let alpha = try #require(context.makeImage()?.dataProvider?.data) as Data
    let lines = [
        (0..<w).map { alpha[h / 2 * w + $0] },
        (0..<h).map { alpha[$0 * w + w / 2] },
        (0..<h).map { alpha[$0 * w + $0 * w / h] },
        (0..<h).map { alpha[$0 * w + w - 1 - $0 * w / h] },
    ]
    for line in lines {
        let start = try #require(line.firstIndex(of: 255))
        let end = try #require(line.lastIndex(of: 255))
        #expect(line.first == 0 && line.last == 0, "The outside of \(name) should be transparent.")
        #expect(line[start...end].allSatisfy { $0 == 255 }, "Background visible inside \(name)")
    }
}
