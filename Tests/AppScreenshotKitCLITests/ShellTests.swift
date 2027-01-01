import Foundation
import Testing

@testable import AppScreenshotKitCLI

struct ShellTests {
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
