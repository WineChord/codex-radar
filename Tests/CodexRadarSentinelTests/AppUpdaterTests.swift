import XCTest
@testable import CodexRadarSentinel

final class AppUpdaterTests: XCTestCase {
    func testInstallerRestoresOriginalOnVerificationOrLaunchFailure() throws {
        for failure in ["none", "staging", "installed", "launch"] {
            let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            defer { try? FileManager.default.removeItem(at: root) }
            let work = root.appendingPathComponent("download")
            let source = work.appendingPathComponent("new.app")
            let target = root.appendingPathComponent("Old App.app")
            for bundle in [source, target] {
                try FileManager.default.createDirectory(at: bundle, withIntermediateDirectories: true)
                try bundle.lastPathComponent.write(to: bundle.appendingPathComponent("version"), atomically: true, encoding: .utf8)
            }

            let script = """
            verify() {
              case "$4" in
                */staged.app) test "$failure" != staging ;;
                *) test "$failure" != installed ;;
              esac
            }
            launch() {
              cat "$1/version" > opened
              test "$failure" != launch || test "$(cat opened)" = "Old App.app"
            }
            """ + "\n" + AppUpdater.installerScript
                .replacingOccurrences(of: "/usr/bin/codesign", with: "verify")
                .replacingOccurrences(of: "/usr/bin/open", with: "launch")
                .replacingOccurrences(of: "/usr/bin/defaults", with: ":")
                .replacingOccurrences(of: "/bin/kill", with: "false")
            let process = Process()
            process.currentDirectoryURL = root
            process.executableURL = URL(fileURLWithPath: "/bin/bash")
            process.environment = ["failure": failure, "PATH": "/usr/bin:/bin"]
            process.arguments = ["-c", script, "installer", "0", source.path, target.path,
                                 work.appendingPathComponent("install.log").path, "1", "test", "version", "time"]
            try process.run()
            process.waitUntilExit()
            let expected = failure == "none" ? source.lastPathComponent : target.lastPathComponent
            XCTAssertEqual(process.terminationStatus == 0, failure == "none", failure)
            XCTAssertEqual(try String(contentsOf: target.appendingPathComponent("version"), encoding: .utf8), expected, failure)
            XCTAssertEqual(try String(contentsOf: root.appendingPathComponent("opened"), encoding: .utf8), expected, failure)
        }
    }
}
