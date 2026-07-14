import Darwin
import Foundation

private let usage = "usage: capsomnia-pmset on|off|display-sleep\n"

guard CommandLine.arguments.count == 2 else {
    FileHandle.standardError.write(Data(usage.utf8))
    exit(64)
}

// Fork behavior: "on"/"off" also pin the display-sleep timers so the display
// never sleeps while work is protected, and returns to a 1-minute timeout on
// battery / 10 minutes on AC otherwise. Modes stay fixed so the sudoers rule
// is unchanged.
let pmsetInvocations: [[String]]
switch CommandLine.arguments[1] {
case "on":
    pmsetInvocations = [
        ["-a", "disablesleep", "1"],
        ["-b", "displaysleep", "0"],
        ["-c", "displaysleep", "0"]
    ]
case "off":
    pmsetInvocations = [
        ["-a", "disablesleep", "0"],
        ["-b", "displaysleep", "1"],
        ["-c", "displaysleep", "10"]
    ]
case "display-sleep":
    pmsetInvocations = [["displaysleepnow"]]
default:
    FileHandle.standardError.write(Data(usage.utf8))
    exit(64)
}

for pmsetArguments in pmsetInvocations {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
    process.arguments = pmsetArguments

    do {
        try process.run()
        process.waitUntilExit()
        if process.terminationStatus != 0 {
            exit(process.terminationStatus)
        }
    } catch {
        let message = "capsomnia-pmset: could not run /usr/bin/pmset: \(error)\n"
        FileHandle.standardError.write(Data(message.utf8))
        exit(70)
    }
}

exit(0)
