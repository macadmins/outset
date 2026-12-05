//
//  ShellTests.swift
//  OutsetTests
//

import Testing
import Foundation

@Suite("shellArguments")
struct ShellArgumentsTests {

    @Test("Command without args is passed through unchanged")
    func noArgs() {
        #expect(shellArguments(command: "/bin/echo hi") == ["-c", "/bin/echo hi"])
    }

    @Test("Args are passed as positional parameters, not interpolated")
    func argsArePositional() {
        let result = shellArguments(command: "/usr/sbin/installer -target / -pkg", args: ["/tmp/a.pkg"])
        #expect(result == ["-c", "/usr/sbin/installer -target / -pkg \"$@\"", "sh", "/tmp/a.pkg"])
    }

    // Regression: a console user such as O'Donnell previously produced
    // `sh -c "script 'O'Donnell'"`, which failed with an unmatched quote error.
    @Test("Args containing shell metacharacters reach the command verbatim",
          arguments: ["O'Donnell", "it's 'quoted'", "with space", "$HOME", "`id`", "a\"b", "semi;colon"])
    func argsReachCommandVerbatim(arg: String) {
        let (output, error, status) = runShellCommand("/usr/bin/printf '%s'", args: [arg])
        #expect(status == 0, "stderr: \(error)")
        #expect(output == arg)
    }

    @Test("Multiple args keep their boundaries")
    func multipleArgs() {
        let (output, _, status) = runShellCommand("/usr/bin/printf '[%s]'", args: ["O'Donnell", "two words"])
        #expect(status == 0)
        #expect(output == "[O'Donnell][two words]")
    }
}

@Suite("shellQuoted")
struct ShellQuotedTests {

    @Test("Wraps in single quotes and escapes embedded single quotes")
    func quoting() {
        #expect("/a/b.sh".shellQuoted == "'/a/b.sh'")
        #expect("/a/it's.sh".shellQuoted == "'/a/it'\\''s.sh'")
    }

    // Script paths are used as the command itself, so they must survive /bin/sh
    // word splitting. Mirrors how ItemProcessing invokes scripts.
    @Test("Scripts with unusual file names run and receive the console user",
          arguments: ["plain.sh", "with space.sh", "it's.sh", "$dollar.sh", "semi;colon.sh"])
    func scriptPathsRun(fileName: String) throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("outset-shell-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let script = dir.appendingPathComponent(fileName).path
        try "#!/bin/sh\nprintf '%s' \"$1\"\n".write(toFile: script, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: script)

        let (output, error, status) = runShellCommand(script.shellQuoted, args: ["O'Donnell"])
        #expect(status == 0, "stderr: \(error)")
        #expect(output == "O'Donnell")
    }
}
