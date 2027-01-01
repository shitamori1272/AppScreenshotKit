//
//  RegisterBezelsCommand.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/05/11.
//

import CryptoKit
import Foundation
import PackagePlugin

@main
struct RegisterBezelsCommand: BuildToolPlugin {
    func createBuildCommands(
        context: PackagePlugin.PluginContext,
        target: any PackagePlugin.Target
    ) async throws -> [PackagePlugin.Command] {
        let fileManager = FileManager.default
        let bezelsDirectoryURL = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appending(path: "com.shitamori1272.AppScreenshotKit/AppleDesignResource")
        let outputDirectoryURL = context.pluginWorkDirectoryURL.appending(path: "AppleDesignResource")

        if !fileManager.fileExists(atPath: bezelsDirectoryURL.path) {
            Diagnostics.warning(
                "No bezels found in \(bezelsDirectoryURL.path). Please run the command to download bezels first.\n \"swift run AppScreenshotKitCLI download-bezel-image\""
            )
        }

        // Inputs must exist, so watch the closest existing directory until the bezels are downloaded.
        var inputURL = bezelsDirectoryURL
        while !fileManager.fileExists(atPath: inputURL.path) {
            inputURL.deleteLastPathComponent()
        }

        // A directory input only notices changes to its direct children. The fingerprint changes the
        // command line, and so reruns the command, when anything deeper changes.
        return [
            .buildCommand(
                displayName: "Register Bezel images",
                executable: URL(fileURLWithPath: "/bin/sh"),
                arguments: [
                    "-c",
                    """
                    rm -rf "$2" && mkdir -p "$2" || exit 1
                    if [ -d "$1" ]; then ditto "$1" "$2"; else touch "$2/dummy.txt"; fi
                    """,
                    "sh",
                    bezelsDirectoryURL.path(percentEncoded: false),
                    outputDirectoryURL.path(percentEncoded: false),
                    fingerprint(of: bezelsDirectoryURL),
                ],
                environment: [:],
                inputFiles: [inputURL],
                outputFiles: [outputDirectoryURL]
            )
        ]
    }

    private func fingerprint(of directoryURL: URL) -> String {
        let keys: Set<URLResourceKey> = [.contentModificationDateKey, .fileSizeKey]
        let enumerator = FileManager.default.enumerator(
            at: directoryURL,
            includingPropertiesForKeys: Array(keys),
            options: [.skipsHiddenFiles]
        )
        var entries: [String] = []
        while let url = enumerator?.nextObject() as? URL {
            guard let values = try? url.resourceValues(forKeys: keys) else { continue }
            let modified = values.contentModificationDate?.timeIntervalSinceReferenceDate ?? 0
            entries.append("\(url.path)|\(values.fileSize ?? 0)|\(modified)")
        }
        return SHA256.hash(data: Data(entries.sorted().joined(separator: "\n").utf8))
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
