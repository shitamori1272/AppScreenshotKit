//
//  AppleBezelResource.swift
//  AppScreenshotKit
//

import Foundation

/// Loads the Apple bezel for one screenshot environment the first time a `DeviceView` is rendered.
///
/// A view body cannot throw, so a failed lookup is kept here for the export to rethrow after rendering.
@MainActor
final class AppleBezelResource {
    private let device: AppScreenshotDevice
    private let baseURL: URL
    private var result: Result<Data, Error>?

    init(device: AppScreenshotDevice, baseURL: URL) {
        self.device = device
        self.baseURL = baseURL
    }

    /// The bezel image, or nil if it could not be loaded.
    func imageData() -> Data? {
        let result = self.result ?? Result { try BezelImageLoader().imageData(device, resourceBaseURL: baseURL) }
        self.result = result
        return try? result.get()
    }

    /// Throws if a rendered `DeviceView` needed a bezel that could not be loaded.
    func checkRequiredBezel() throws {
        _ = try result?.get()
    }
}
