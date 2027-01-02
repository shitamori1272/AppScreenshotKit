// main.swift
import Foundation

@main
struct AppScreenshotKitCLI {

    static func main() async throws {
        let command = try ArgumentsParser.parse(CommandLine.arguments)
        switch command.subcommand {
        case .downloadBezelImage:
            // Listed at https://developer.apple.com/design/resources/#product-bezels
            let dmgURLs = [
                URL(string: "https://devimages-cdn.apple.com/design/resources/download/Bezel-iPhone-16.dmg")!,
                URL(string: "https://devimages-cdn.apple.com/design/resources/download/Bezel-iPhone-17.dmg")!,
                URL(string: "https://devimages-cdn.apple.com/design/resources/download/Bezel-iPhone-18.dmg")!,
                URL(string: "https://devimages-cdn.apple.com/design/resources/download/Bezel-iPhone-Duo.dmg")!,
                URL(string: "https://devimages-cdn.apple.com/design/resources/download/Bezel-iPad-Pro-%28M5%29.dmg")!,
                URL(string: "https://devimages-cdn.apple.com/design/resources/download/Bezel-iPad-Air-%28M4%29.dmg")!,
                URL(
                    string:
                        "https://devimages-cdn.apple.com/design/resources/download/Bezel-iPad-mini-%28A20-Pro%29.dmg"
                )!,
                URL(string: "https://devimages-cdn.apple.com/design/resources/download/Bezel-iPad-%28A16%29.dmg")!,
            ]
            let outputDirectoryPath = command.outputURL

            let bezelImageDownloader = BezelImageDownloader(
                dmgURLs: try BezelImageDownloader.select(command.bezelNames, from: dmgURLs),
                outputDirectoryURL: outputDirectoryPath,
                requiresEveryDownload: !command.bezelNames.isEmpty
            )

            try await bezelImageDownloader.execute()
        }
    }
}
