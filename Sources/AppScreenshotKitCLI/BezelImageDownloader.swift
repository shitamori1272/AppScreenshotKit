//
//  BezelImageDownloader.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/05/11.
//

import Foundation

struct BezelImageDownloader {

    let packageDomain = "com.shitamori1272.AppScreenshotKit"
    let fileManager: FileManagerProtocol
    let outputDirectoryURL: URL
    let tempDirectoryURL: URL
    let dmgHandler: DMGHandlerProtocol
    let urlSession: URLSessionProtocol
    let dmgURLs: [URL]
    /// Whether a download that Apple no longer offers is an error instead of a warning.
    let requiresEveryDownload: Bool

    init(
        dmgURLs: [URL],
        outputDirectoryURL: URL?,
        requiresEveryDownload: Bool = false,
        fileManager: FileManagerProtocol = FileManager.default,
        dmgHandler: ((URL) -> DMGHandlerProtocol) = { DMGHandler(mountPointURL: $0) },
        urlSession: URLSessionProtocol = URLSession.shared
    ) {
        self.fileManager = fileManager
        self.outputDirectoryURL =
            outputDirectoryURL
            ?? fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first?.appending(
                path: packageDomain
            )
            ?? URL(fileURLWithPath: fileManager.currentDirectoryPath)

        self.tempDirectoryURL = fileManager.temporaryDirectory.appendingPathComponent(
            "\(packageDomain)-\(UUID().uuidString)"
        )

        self.dmgHandler = dmgHandler(tempDirectoryURL.appendingPathComponent("BezelImageTmp"))
        self.urlSession = urlSession
        self.dmgURLs = dmgURLs
        self.requiresEveryDownload = requiresEveryDownload
    }

    /// Returns the downloads with the given names, such as "iPhone-18" for `Bezel-iPhone-18.dmg`, or all if empty.
    static func select(_ names: [String], from dmgURLs: [URL]) throws -> [URL] {
        guard !names.isEmpty else { return dmgURLs }

        func name(of dmgURL: URL) -> String {
            dmgURL.deletingPathExtension().lastPathComponent.replacing("Bezel-", with: "")
        }
        let availableNames = dmgURLs.map(name(of:))
        for name in names where !availableNames.contains(name) {
            throw CLIError(
                message: "Unknown bezel: \(name). Available bezels: \(availableNames.joined(separator: ", "))"
            )
        }
        return dmgURLs.filter { names.contains(name(of: $0)) }
    }

    func execute() async throws {
        try fileManager.createDirectory(at: tempDirectoryURL, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: tempDirectoryURL) }

        // Collect everything on the destination's volume first, so that a failure keeps the existing bezels.
        try fileManager.createDirectory(at: outputDirectoryURL, withIntermediateDirectories: true)
        let replacementDirectoryURL = try fileManager.url(
            for: .itemReplacementDirectory,
            in: .userDomainMask,
            appropriateFor: outputDirectoryURL,
            create: true
        )
        defer { try? fileManager.removeItem(at: replacementDirectoryURL) }
        let stagingURL = replacementDirectoryURL.appending(path: "Bezels")

        var unavailableURLs: [URL] = []
        for dmgURL in dmgURLs {
            print("Downloading \(dmgURL)...")
            let downloadedDMGURL: URL
            do {
                downloadedDMGURL = try await downloadDMG(url: dmgURL)
            } catch let error as HTTPError where error.isUnavailable {
                unavailableURLs.append(dmgURL)
                continue
            }
            defer { try? fileManager.removeItem(at: downloadedDMGURL) }

            let destinationURL = destinationDirectory(for: dmgURL, under: stagingURL)
            try fileManager.createDirectory(at: destinationURL, withIntermediateDirectories: true)

            try dmgHandler.mount(dmgURL: downloadedDMGURL) { contentURLs in
                for contentURL in contentURLs where contentURL.lastPathComponent == "PNG" {
                    try savePNGsFromResourceDirectory(
                        resourceDirectoryURL: contentURL,
                        destinationBaseURL: destinationURL
                    )
                }
            }
            guard !pngURLs(in: destinationURL).isEmpty else {
                throw CLIError(message: "No PNG bezels found in \(dmgURL).")
            }
        }

        guard unavailableURLs.count < dmgURLs.count else {
            throw CLIError(message: "Apple no longer offers any of the bezel downloads.")
        }
        if requiresEveryDownload, !unavailableURLs.isEmpty {
            throw CLIError(
                message: """
                    Apple no longer offers these downloads:
                    \(unavailableURLs.map { "  \($0)" }.joined(separator: "\n"))
                    """
            )
        }

        try keepExistingBezels(in: stagingURL)
        try installBezels(from: stagingURL)

        if !unavailableURLs.isEmpty {
            print(
                """
                warning: Apple no longer offers these downloads. Frames you already had were kept; \
                otherwise, exports that need them will fail:
                \(unavailableURLs.map { "  \($0)" }.joined(separator: "\n"))
                """
            )
        }
    }

    /// Adds the installed frames that were not downloaded this time, because Apple may have withdrawn them for good.
    private func keepExistingBezels(in stagingURL: URL) throws {
        let downloadedNames = Set(pngURLs(in: stagingURL).map(\.lastPathComponent))
        guard fileManager.fileExists(atPath: bezelsURL.path) else { return }

        for folderName in try fileManager.contentsOfDirectory(atPath: bezelsURL.path) {
            let destinationURL = stagingURL.appending(path: folderName)
            if fileManager.fileExists(atPath: destinationURL.path) { continue }
            try fileManager.copyItem(at: bezelsURL.appending(path: folderName), to: destinationURL)
            // The loader searches by file name, so an old copy could hide the downloaded one.
            for pngURL in pngURLs(in: destinationURL) where downloadedNames.contains(pngURL.lastPathComponent) {
                try fileManager.removeItem(at: pngURL)
            }
        }
    }

    private func pngURLs(in directoryURL: URL) -> [URL] {
        let enumerator = fileManager.enumerator(at: directoryURL, includingPropertiesForKeys: nil, options: [])
        let fileURLs = enumerator?.allObjects as? [URL] ?? []
        return fileURLs.filter { $0.pathExtension.lowercased() == "png" }
    }

    private func installBezels(from stagingURL: URL) throws {
        if fileManager.fileExists(atPath: bezelsURL.path) {
            _ = try fileManager.replaceItemAt(bezelsURL, withItemAt: stagingURL, backupItemName: nil, options: [])
        } else {
            try fileManager.createDirectory(
                at: bezelsURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try fileManager.moveItem(at: stagingURL, to: bezelsURL)
        }
        print("Installed bezels in \(bezelsURL.path)")
    }

    private var bezelsURL: URL {
        outputDirectoryURL.appending(path: "AppleDesignResource/Bezels")
    }

    private func destinationDirectory(for dmgURL: URL, under root: URL) -> URL {
        let folderName = dmgURL.deletingPathExtension().lastPathComponent
        return root.appending(path: folderName)
    }

    func savePNGsFromResourceDirectory(resourceDirectoryURL: URL, destinationBaseURL: URL) throws {
        let enumerator = fileManager.enumerator(
            at: resourceDirectoryURL,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        )

        let baseURL = resourceDirectoryURL.standardizedFileURL

        while let fileURL = enumerator?.nextObject() as? URL {
            let standardizedFileURL = fileURL.standardizedFileURL
            let resourceValues = try fileURL.resourceValues(forKeys: [.isDirectoryKey])
            let isDirectory = resourceValues.isDirectory ?? false

            let relativePath = standardizedFileURL.path.replacingOccurrences(of: baseURL.path, with: "")
            if relativePath.isEmpty {
                continue
            }

            if relativePath.isEmpty {
                continue
            }

            let destinationURL = destinationBaseURL.appending(
                path: relativePath,
                directoryHint: isDirectory ? .isDirectory : .notDirectory
            )

            if isDirectory {
                if !fileManager.fileExists(atPath: destinationURL.path) {
                    try fileManager.createDirectory(
                        at: destinationURL,
                        withIntermediateDirectories: true
                    )
                }
            } else if fileURL.pathExtension.lowercased() == "png" {
                let parentDirectory = destinationURL.deletingLastPathComponent()
                if !fileManager.fileExists(atPath: parentDirectory.path) {
                    try fileManager.createDirectory(
                        at: parentDirectory,
                        withIntermediateDirectories: true
                    )
                }
                if fileManager.fileExists(atPath: destinationURL.path) {
                    try fileManager.removeItem(at: destinationURL)
                }
                try fileManager.copyItem(at: fileURL, to: destinationURL)
            }
        }
    }

    func downloadDMG(url: URL) async throws -> URL {
        let dmgPath = tempDirectoryURL.appendingPathComponent(url.lastPathComponent)
        let data = try await urlSession.successfulData(from: url)
        try data.write(to: dmgPath)
        return dmgPath
    }
}
