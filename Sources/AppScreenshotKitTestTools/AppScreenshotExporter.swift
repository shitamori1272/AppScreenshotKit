import AppScreenshotKit
import Foundation
import SwiftUI

#if canImport(XCTest)
    import XCTest
#endif

/// Exports screenshots using AppScreenshotKit and saves them to disk or attaches them to XCTest.
///
/// This class provides methods to export screenshots for given content types, supporting both file output and XCTest attachments.
public class AppScreenshotExporter {
    let option: ExportOption
    var appleDesignResourceBezelURL = (Bundle.module.resourceURL ?? Bundle.module.bundleURL)
        .appending(path: "AppleDesignResource/Bezels")

    /// Initializes the exporter with the given export option.
    ///
    /// - Parameter option: The export option specifying output destination and file naming rules.
    public init(
        option: ExportOption
    ) {
        self.option = option
    }

    /// Sets the URL for Apple Design Resource bezels.
    ///
    /// - Parameter url: The URL to the Apple Design Resource bezels directory.
    public func setAppleDesignResourceURL(_ url: URL) {
        appleDesignResourceBezelURL = url
    }

    /// Exports screenshots for the specified content type.
    ///
    /// - Parameter content: The AppScreenshot content type to export.
    /// - Returns: An array of AppScreenshotOutput representing the exported screenshots.
    /// - Throws: An error if a `DeviceView` needs an Apple frame that is missing, or errors from file writing.
    @discardableResult
    @MainActor public func export<Content: AppScreenshot>(
        _ content: Content.Type = Content.self
    ) throws -> [AppScreenshotOutput] {
        let outputs = try Content.export(
            resourceBaseURL: appleDesignResourceBezelURL,
            imageFormat: option.imageFormat
        )

        let contentName = String(describing: Content.self)

        switch option.option {
        case .file(let parent, let fileNameRule, _):
            let fileNames =
                if let fileNameRule {
                    customFileNames(for: outputs, rule: fileNameRule)
                } else {
                    defaultFileNames(for: outputs, contentName: contentName)
                }
            for (output, fileName) in zip(outputs, fileNames) {
                let fileURL = parent.appendingPathComponent(
                    fileName + "." + output.imageFormat.fileExtension
                )
                try FileManager.default.createDirectory(
                    at: fileURL.deletingLastPathComponent(),
                    withIntermediateDirectories: true
                )
                try output.imageData.write(to: fileURL)
            }
        #if canImport(XCTest)
            case .attachment(let testCase, let fileNameRule, _):
                for output in outputs {
                    let environment = output.environment
                    let fileName: String
                    if let fileNameRule {
                        fileName = fileNameRule(environment)
                    } else {
                        let screenshotName = screenshotName(for: output, contentName: contentName)
                        fileName =
                            "\(environment.locale.identifier)-\(environment.device.model.rawValue)-\(screenshotName)"
                    }
                    let attachment = XCTAttachment(
                        uniformTypeIdentifier: output.imageFormat.uniformTypeIdentifier,
                        name: fileName,
                        payload: output.imageData
                    )
                    attachment.lifetime = .keepAlways
                    testCase.add(attachment)
                }
        #endif
        }
        return outputs
    }
}

extension AppScreenshotDevice {
    fileprivate var namesIPadModel: Bool { model.category == .iPad && !isDefaultIPad }
}

extension AppScreenshotExporter {
    /// The settings spelled out in a default file name.
    private enum FileNameDetail {
        case standard
        case device
        case deviceAndSize
    }

    /// Returns the file name from a custom rule for each output, without the file extension.
    ///
    /// The rule isn't told which tile it names, so tiles that would share a name get their index as a suffix.
    /// A rule that already tells the tiles apart, such as one that counts its calls, is used as is.
    private func customFileNames(
        for outputs: [AppScreenshotOutput],
        rule: (AppScreenshotEnvironment) -> String
    ) -> [String] {
        var fileNames = outputs.map { rule($0.environment) }
        // The tiles of one screenshot are consecutive, so this groups them by the position of the first tile.
        for indices in Dictionary(grouping: outputs.indices, by: { $0 - outputs[$0].count }).values
        where Set(indices.map { fileNames[$0] }).count < indices.count {
            for index in indices {
                fileNames[index] += "-\(outputs[index].count)"
            }
        }
        return fileNames
    }

    /// Returns the default file name for each output, without the file extension.
    ///
    /// Outputs that would share a standard name are told apart by model, color, and orientation,
    /// then by pixel size if they still match. Every output in such a group gets the longer name,
    /// so names don't depend on the order of the configuration.
    /// Outputs with identical settings keep sharing one name.
    private func defaultFileNames(for outputs: [AppScreenshotOutput], contentName: String) -> [String] {
        func fileName(at index: Int, detail: FileNameDetail) -> String {
            defaultFileName(for: outputs[index], contentName: contentName, detail: detail)
        }

        var fileNames = outputs.indices.map { fileName(at: $0, detail: .standard) }
        for detail in [FileNameDetail.device, .deviceAndSize] {
            for indices in Dictionary(grouping: outputs.indices, by: { fileNames[$0] }).values {
                let distinctNames = Set(indices.map { fileName(at: $0, detail: .deviceAndSize) })
                guard distinctNames.count > 1 else { continue }
                for index in indices {
                    fileNames[index] = fileName(at: index, detail: detail)
                }
            }
        }
        return fileNames
    }

    private func defaultFileName(
        for output: AppScreenshotOutput,
        contentName: String,
        detail: FileNameDetail
    ) -> String {
        let environment = output.environment
        let model = environment.device.model
        var screenshotName = screenshotName(for: output, contentName: contentName, detail: detail)
        if detail != .standard || environment.device.namesIPadModel {
            let modelName = model.rawValue.replacingOccurrences(of: "\"", with: "")
            screenshotName = "\(modelName)-\(screenshotName)"
        }
        return [
            environment.locale.identifier,
            "\(model.category.rawValue)_\(model.displayInch)_inch",
            screenshotName,
        ].joined(separator: "/")
    }

    private func screenshotName(
        for output: AppScreenshotOutput,
        contentName: String,
        detail: FileNameDetail = .standard
    ) -> String {
        let environment = output.environment
        let device = environment.device
        var name = contentName
        if detail != .standard || device.model.isIPhoneDuo || device.namesIPadModel {
            name += "-\(device.color.rawValue)-\(device.orientation.rawValue)"
            if device.duoInnerPose == .partiallyOpen {
                name += "-PartiallyOpen"
            }
        }
        if detail == .deviceAndSize {
            let size = environment.screenshotSize
            name += "-\(Int(size.width))x\(Int(size.height))"
        }
        if environment.tileCount > 1 {
            name += "-\(output.count)"
        }
        return name
    }
}

extension AppScreenshotExporter {
    enum _ExportOption {
        case file(
            _ parentDirectoryURL: URL,
            fileNameRule: ((AppScreenshotEnvironment) -> String)?,
            imageFormat: AppScreenshotImageFormat
        )
        #if canImport(XCTest)
            case attachment(
                xcTestCase: XCTestCase,
                fileNameRule: ((AppScreenshotEnvironment) -> String)?,
                imageFormat: AppScreenshotImageFormat
            )
        #endif

    }

    /// Export options for AppScreenshotExporter.
    ///
    /// Use the static methods to create options for file output or XCTest attachment.
    public struct ExportOption {
        let option: _ExportOption

        /// Creates an export option for file output.
        ///
        /// - Parameter outputURL: The parent directory URL for output files.
        /// - Parameter fileNameRule: Optional closure to customize file names.
        ///   Tiles that would share a name get a `-0`, `-1`, … suffix.
        /// - Parameter imageFormat: The image format to render.
        /// - Returns: An ExportOption configured for file output.
        public static func file(
            outputURL: URL,
            fileNameRule: ((AppScreenshotEnvironment) -> String)? = nil,
            imageFormat: AppScreenshotImageFormat = .png
        ) -> ExportOption {
            .init(option: .file(outputURL, fileNameRule: fileNameRule, imageFormat: imageFormat))
        }

        #if canImport(XCTest)
            /// Creates an export option for XCTest attachment.
            ///
            /// - Parameter testCase: The XCTestCase to attach screenshots to.
            /// - Parameter fileNameRule: Optional closure to customize attachment names.
            /// - Parameter imageFormat: The image format to render.
            /// - Returns: An ExportOption configured for XCTest attachment.
            public static func attachment(
                testCase: XCTestCase,
                fileNameRule: ((AppScreenshotEnvironment) -> String)? = nil,
                imageFormat: AppScreenshotImageFormat = .png
            ) -> ExportOption {
                .init(
                    option: .attachment(
                        xcTestCase: testCase,
                        fileNameRule: fileNameRule,
                        imageFormat: imageFormat
                    )
                )
            }
        #endif
    }
}

extension AppScreenshotExporter.ExportOption {
    var imageFormat: AppScreenshotImageFormat {
        switch option {
        case .file(_, _, let imageFormat):
            return imageFormat
        #if canImport(XCTest)
            case .attachment(_, _, let imageFormat):
                return imageFormat
        #endif
        }
    }
}
