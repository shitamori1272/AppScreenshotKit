//
//  ScreenshotsTests.swift
//  DemoAppTests
//
//  Verifies Material, iPhone Duo, and iPad exports through a hosted UIApplication.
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

@AppScreenshot(.iPhone69Inch())
struct FramedDemo: View {
    var body: some View {
        DeviceView { MaterialDemoView() }
    }
}

@MainActor
@Test func onlyFramedScreenshotsRequireBezels() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    let bezels = directory.appending(path: "Bezels")
    try FileManager.default.createDirectory(at: bezels, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    let exporter = AppScreenshotExporter(option: .file(outputURL: directory.appending(path: "Output")))
    exporter.setAppleDesignResourceURL(bezels)

    #expect(try exporter.export(MaterialDemo.self).count == 1)
    do {
        try exporter.export(FramedDemo.self)
        Issue.record("The export should fail without its Apple bezel.")
    } catch {
        let message = error.localizedDescription
        #expect(message.contains("iPhone 16 Pro Max - Black Titanium - Portrait.png"))
        #expect(message.contains(bezels.path(percentEncoded: false)))
    }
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

@AppScreenshot(
    .iPad110Inch(model: .iPadPro11M5(color: .spaceBlack)),
    .iPad110Inch(model: .iPadPro11M5(color: .spaceBlack, orientation: .landscape)),
    .iPad130Inch(model: .iPadPro13M5(color: .silver)),
    .iPad130Inch(model: .iPadPro13M5(color: .silver, orientation: .landscape)),
    .iPad110Inch(model: .iPadAir11M4(color: .purple)),
    .iPad110Inch(model: .iPadAir11M4(color: .purple, orientation: .landscape)),
    .iPad130Inch(model: .iPadAir13M4(color: .blue)),
    .iPad130Inch(model: .iPadAir13M4(color: .blue, orientation: .landscape)),
    .iPad110Inch(model: .iPadA16(color: .yellow)),
    .iPad110Inch(model: .iPadA16(color: .yellow, orientation: .landscape)),
    .iPad110Inch(model: .iPadMiniA20Pro(color: .midnight)),
    .iPad110Inch(model: .iPadMiniA20Pro(color: .midnight, orientation: .landscape)),
    options: .locale([Locale(identifier: "en_US")])
)
struct IPadDemo: View {
    var body: some View {
        DeviceView { ReadingWeek() }
            .environment(\.colorScheme, .light)
    }

    private struct ReadingWeek: View {
        var body: some View {
            VStack(alignment: .leading, spacing: 32) {
                Label("Reading journal", systemImage: "book.closed.fill")
                    .font(.title2.bold())
                Spacer()
                Text("This week").font(.system(size: 56, weight: .bold, design: .rounded))
                Text("4 h 35 min").font(.title.monospacedDigit())
                HStack(alignment: .bottom, spacing: 16) {
                    ForEach([32, 54, 26, 80, 21, 37, 25], id: \.self) { value in
                        Capsule().fill(value == 80 ? Color.orange : Color.teal)
                            .frame(maxWidth: .infinity)
                            .frame(height: CGFloat(value) * 3)
                    }
                }
                .padding(32)
                .background(.white, in: RoundedRectangle(cornerRadius: 36))
                Spacer()
                Label("7 days in a row", systemImage: "flame.fill").font(.title2.bold())
            }
            .padding(56)
            .foregroundStyle(Color(red: 0.05, green: 0.23, blue: 0.25))
            .background(Color(red: 0.90, green: 0.96, blue: 0.94))
        }
    }
}

@MainActor
@Test func exportIPadDisplays() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    let exporter = AppScreenshotExporter(option: .file(outputURL: directory))
    let outputs = try exporter.export(IPadDemo.self)
    let expected = [
        ("iPad_11_inch/iPad Pro (M5) 11-IPadDemo-Space Black", 1668, 2420),
        ("iPad_13_inch/iPad Pro (M5) 13-IPadDemo-Silver", 2064, 2752),
        ("iPad_11_inch/iPad Air 11 (M4)-IPadDemo-Purple", 1640, 2360),
        ("iPad_13_inch/iPad Air 13 (M4)-IPadDemo-Blue", 2048, 2732),
        ("iPad_11_inch/iPad (A16)-IPadDemo-Yellow", 1640, 2360),
        ("iPad_11_inch/iPad mini (A20 Pro)-IPadDemo-Midnight", 1512, 2316),
    ]
    #expect(outputs.count == expected.count * 2)
    for (base, width, height) in expected {
        for orientation in ["Portrait", "Landscape"] {
            let name = "\(base)-\(orientation).png"
            let data = try Data(contentsOf: directory.appending(path: "en_US/" + name))
            Attachment.record(data, named: name.replacing("/", with: "-"))
            let image = try #require(UIImage(data: data)?.cgImage)
            #expect(image.width == (orientation == "Portrait" ? width : height))
            #expect(image.height == (orientation == "Portrait" ? height : width))
            try checkScreenEdges(image, name: name)
        }
    }
}

@AppScreenshot(
    .iPhone63Inch(model: .iPhone18Pro(color: .black)),
    .iPhone63Inch(model: .iPhone18Pro(color: .silver)),
    .iPhone63Inch(model: .iPhone18Pro(color: .black, orientation: .landscape), size: .w2622h1206),
    .iPhone63Inch(model: .iPhone18Pro(color: .silver, orientation: .landscape), size: .w2622h1206),
    options: .locale([Locale(identifier: "en_US")])
)
struct ReleaseBatch: View {
    var body: some View {
        DeviceView { Color.orange }
    }
}

@MainActor
@Test func exportEveryFinishAndOrientation() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    let exporter = AppScreenshotExporter(option: .file(outputURL: directory))
    let outputs = try exporter.export(ReleaseBatch.self)
    let names = ["Black-Portrait", "Silver-Portrait", "Black-Landscape", "Silver-Landscape"]
    #expect(Set(outputs.map(\.imageData)).count == names.count)
    for (output, name) in zip(outputs, names) {
        let path = "en_US/iPhone_6_3_inch/iPhone 18 Pro-ReleaseBatch-\(name).png"
        #expect(try Data(contentsOf: directory.appending(path: path)) == output.imageData)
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
