//
//  Shell.swift
//  AppScreenshotKit
//
//  Created by Shuhei Shitamori on 2025/05/10.
//

import Foundation

protocol ShellProtocol {
    @discardableResult
    func run(_ command: Shell.Command) throws -> String
}

struct Shell: ShellProtocol {
    enum Command {
        case unzip(sketchURL: URL, unzipDirectory: URL)
        case detachDmg(mountPointURL: URL)
        case attachDmg(dmgURL: URL, mountPointURL: URL)

        var arguments: [String] {
            switch self {
            case .unzip(let sketchURL, let unzipDirectory):
                [
                    "unzip",
                    sketchURL.path,
                    "-d",
                    unzipDirectory.path,
                ]
            case .detachDmg(let mountPointURL):
                [
                    "hdiutil",
                    "detach",
                    mountPointURL.path,
                    "-force",
                ]
            case .attachDmg(let dmgURL, let mountPointURL):
                [
                    "hdiutil",
                    "attach",
                    dmgURL.path,
                    "-nobrowse",
                    "-readonly",
                    "-mountpoint",
                    mountPointURL.path,
                ]
            }
        }

        var input: String? {
            switch self {
            case .unzip, .detachDmg: nil
            case .attachDmg: "yes\n"
            }
        }
    }

    @discardableResult
    func run(_ command: Command) throws -> String {
        #if os(macOS)
            let input = command.input

            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
            process.arguments = command.arguments

            let outputPipe = Pipe()
            process.standardOutput = outputPipe
            process.standardError = outputPipe

            if let input {
                let inputPipe = Pipe()
                process.standardInput = inputPipe
                inputPipe.fileHandleForWriting.write(input.data(using: .utf8)!)
                inputPipe.fileHandleForWriting.closeFile()
            }

            print("Running command: \(command.arguments.joined(separator: " "))")
            try process.run()
            let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()

            let output = String(decoding: outputData, as: UTF8.self)
            guard process.terminationStatus == 0 else {
                throw CLIError(message: "Command failed with \(process.terminationStatus):\n\(output)")
            }
            return output
        #else
            throw CLIError.unsupportedPlatform
        #endif
    }
}
