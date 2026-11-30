//
//  ScreenshotsTests.swift
//  DemoAppTests
//
//  Verifies Material rendering through a hosted UIApplication.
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
    .iPhoneDuoInner(color: .starWhite, orientation: .landscape),
    .iPhoneDuoInner(color: .starWhite, orientation: .landscape, pose: .partiallyOpen),
    options: .locale([Locale(identifier: "en_US")])
)
struct DuoDemo: View {
    var body: some View { DeviceView { Color.teal }.statusBarShown() }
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
        ("iPhone_7_6_inch/DuoDemo-Star White-Landscape.png", 2853, 2007),
        ("iPhone_7_6_inch/DuoDemo-Star White-Landscape-PartiallyOpen.png", 2853, 2007),
    ]
    #expect(outputs.count == expected.count)
    for (name, width, height) in expected {
        let data = try Data(contentsOf: directory.appending(path: "en_US/" + name))
        let image = try #require(UIImage(data: data)?.cgImage)
        #expect(image.width == width)
        #expect(image.height == height)
    }
}
