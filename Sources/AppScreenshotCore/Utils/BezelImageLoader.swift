//
//  BezelImageLoader.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/04/25.
//

import Foundation

struct BezelImageLoader {

    func imageData(_ device: AppScreenshotDevice, resourceBaseURL: URL) throws -> Data {
        let imageFileNameCandidates = imageFileNameCandidates(device)
        let fileURLs =
            FileManager.default.enumerator(
                at: resourceBaseURL,
                includingPropertiesForKeys: nil
            )?
            .allObjects as? [URL] ?? []
        guard
            let imageURL = fileURLs.first(where: { url in
                imageFileNameCandidates.contains(url.lastPathComponent)
            })
        else {
            throw AppScreenshotKitError(
                message: """
                    DeviceView requires the Apple device frame "\(imageFileNameCandidates[0])", \
                    but it was not found in \(resourceBaseURL.path(percentEncoded: false)). \
                    Run "swift run AppScreenshotKitCLI download-bezel-image" to download the frames.
                    """
            )
        }

        return try Data(contentsOf: imageURL)
    }

    private func imageFileNameCandidates(_ device: AppScreenshotDevice) -> [String] {
        switch device.model {
        case .iPhoneDuoOuter, .iPhoneDuoInner:
            let pose = device.model == .iPhoneDuoOuter ? "Outer Closed" : "Inner Open"
            return ["iPhone Duo - \(device.color.rawValue) - \(pose) \(device.orientation.rawValue).png"]
        default: break
        }
        return ["\(device.model.rawValue) - \(device.color.rawValue) - \(device.orientation.rawValue).png"]
    }
}
