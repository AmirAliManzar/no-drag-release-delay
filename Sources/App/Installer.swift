import Cocoa

/// Handles the one thing a drag-and-drop installer cannot do on the user's
/// behalf: putting the bundle where it belongs.
///
/// Launching straight from a disk image or the Downloads folder works, but the
/// accessibility grant is keyed to the bundle path, so a later move would ask
/// for it again. Offering the copy up front avoids that second prompt.
enum Installer {
    static var needsMove: Bool {
        let path = Bundle.main.bundleURL.standardizedFileURL.path
        if path.hasPrefix("/Applications/") { return false }
        if path.contains("/build/") { return false }
        return true
    }

    static func moveToApplications() {
        let source = Bundle.main.bundleURL
        let destination = URL(fileURLWithPath: "/Applications")
            .appendingPathComponent(source.lastPathComponent)

        do {
            try copy(from: source, to: destination)
            finish(at: destination)
        } catch {
            // A copy the package installers put there is owned by root, so
            // replacing it needs the same administrator prompt they used.
            guard copyWithPrivileges(from: source, to: destination) else {
                Log.shared.info("install failed: \(error.localizedDescription)")
                NSWorkspace.shared.activateFileViewerSelecting([source])
                return
            }
            finish(at: destination)
        }
    }

    private static func copy(from source: URL, to destination: URL) throws {
        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }
        try FileManager.default.copyItem(at: source, to: destination)
    }

    /// `osascript` asks for the password from the system, not from this app, so
    /// it works while the Setup window is the only thing on screen.
    private static func copyWithPrivileges(from source: URL, to destination: URL) -> Bool {
        let command = "rm -rf '\(destination.path)'; ditto '\(source.path)' '\(destination.path)'"

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", "do shell script \"\(command)\" with administrator privileges"]
        do {
            try process.run()
            process.waitUntilExit()
            return process.terminationStatus == 0
        } catch {
            return false
        }
    }

    private static func finish(at destination: URL) {
        Log.shared.info("installed to \(destination.path)")
        NSWorkspace.shared.open(destination)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { NSApp.terminate(nil) }
    }
}
