import Foundation
import Testing

@testable import AppScreenshotKitCLI

struct ShellTests {
    #if os(macOS)
        @Test
        func test_unzip_preserves_spaces_and_parentheses() throws {
            let fileManager = FileManager.default
            let directory = fileManager.temporaryDirectory.appending(path: UUID().uuidString)
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
            defer { try? fileManager.removeItem(at: directory) }

            let page = directory.appending(path: "page.json")
            let contents = Data("{}".utf8)
            try contents.write(to: page)
            let sketch = directory.appending(path: "iPad Pro (M5).sketch")
            let zip = try Process.run(URL(fileURLWithPath: "/usr/bin/zip"), arguments: ["-qj", sketch.path, page.path])
            zip.waitUntilExit()
            try #require(zip.terminationStatus == 0)

            let output = directory.appending(path: "Extracted pages (M5)")
            try Shell().run(.unzip(sketchURL: sketch, unzipDirectory: output))
            #expect(try Data(contentsOf: output.appending(path: "page.json")) == contents)
        }
    #endif

    @Test
    func test_unzip_command_arguments() {
        let sketchURL = URL(fileURLWithPath: "/tmp/test.sketch")
        let unzipDir = URL(fileURLWithPath: "/tmp/unzip")
        let command = Shell.Command.unzip(sketchURL: sketchURL, unzipDirectory: unzipDir)
        #expect(command.arguments[0] == "unzip")
        #expect(command.arguments.contains("-d"))
        #expect(command.arguments.contains(unzipDir.path))
    }

    @Test
    func test_detachDmg_command_arguments() {
        let mountPointURL = URL(fileURLWithPath: "/tmp/mountpoint")
        let command = Shell.Command.detachDmg(mountPointURL: mountPointURL)
        #expect(command.arguments[0] == "hdiutil")
        #expect(command.arguments[1] == "detach")
        #expect(command.arguments[2] == mountPointURL.path)
        #expect(command.arguments[3] == "-force")
        #expect(command.input == nil)
    }

    @Test
    func test_attachDmg_command_arguments() {
        let dmgURL = URL(fileURLWithPath: "/tmp/Bezel-iPad-Pro-(M5).dmg")
        let mountPointURL = URL(fileURLWithPath: "/tmp/iPad Pro")
        let command = Shell.Command.attachDmg(dmgURL: dmgURL, mountPointURL: mountPointURL)
        #expect(command.arguments[0] == "hdiutil")
        #expect(command.arguments[1] == "attach")
        #expect(command.arguments[2] == dmgURL.path)
        #expect(command.arguments.contains("-nobrowse"))
        #expect(command.arguments.contains("-readonly"))
        #expect(command.arguments.contains("-mountpoint"))
        #expect(command.arguments.contains(mountPointURL.path))
        #expect(!command.arguments.contains("-quiet"))
        #expect(command.input == "yes\n")
    }
}
