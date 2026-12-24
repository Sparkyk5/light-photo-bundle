import Foundation
import Security
import Darwin

struct PrivilegedResult {
    let launched: Bool
    let cancelled: Bool
    let message: String
}

/// Runs a shell script as the Mac administrator.
/// It first tries the native macOS password prompt (Authorization Services),
/// so the dialog shows the app name. If that is not available, it falls back
/// to osascript's "with administrator privileges".
enum PrivilegedRunner {

    static func runScript(at scriptPath: String, prompt: String, completion: @escaping (PrivilegedResult) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let result: PrivilegedResult
            if let native = runViaAuthorization(scriptPath: scriptPath) {
                result = native
            } else {
                result = runViaOsascript(scriptPath: scriptPath, prompt: prompt)
            }
            completion(result)
        }
    }

    // MARK: - Native prompt

    private static func runViaAuthorization(scriptPath: String) -> PrivilegedResult? {
        guard let symbol = resolveExecuteWithPrivileges() else { return nil }
        typealias FnType = @convention(c) (
            AuthorizationRef,
            UnsafePointer<CChar>,
            AuthorizationFlags,
            UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?,
            UnsafeMutablePointer<UnsafeMutablePointer<FILE>?>?
        ) -> OSStatus
        let fn = unsafeBitCast(symbol, to: FnType.self)

        var authRef: AuthorizationRef?
        guard AuthorizationCreate(nil, nil, [], &authRef) == errAuthorizationSuccess, let auth = authRef else {
            return nil
        }
        defer { AuthorizationFree(auth, []) }

        var item = kAuthorizationRightExecute.withCString { name in
            AuthorizationItem(name: name, valueLength: 0, value: nil, flags: 0)
        }
        let copyStatus: OSStatus = withUnsafeMutablePointer(to: &item) { itemPtr -> OSStatus in
            var rights = AuthorizationRights(count: 1, items: itemPtr)
            return AuthorizationCopyRights(
                auth,
                &rights,
                nil,
                [.interactionAllowed, .preAuthorize, .extendRights],
                nil
            )
        }
        if copyStatus == errAuthorizationCanceled {
            return PrivilegedResult(launched: false, cancelled: true, message: "Cancelled")
        }
        if copyStatus != errAuthorizationSuccess {
            return nil
        }

        // The API passes these strings as the tool's arguments (argv[1...]).
        let args = [scriptPath]
        let argv: [UnsafeMutablePointer<CChar>?] = args.map { strdup($0) } + [nil]
        defer {
            for pointer in argv {
                free(pointer)
            }
        }

        var pipeFile: UnsafeMutablePointer<FILE>?
        let execStatus: OSStatus = "/bin/sh".withCString { execCString in
            argv.withUnsafeBufferPointer { buffer in
                let mutableArgv = UnsafeMutablePointer(mutating: buffer.baseAddress!)
                return fn(auth, execCString, [], mutableArgv, &pipeFile)
            }
        }
        if execStatus == errAuthorizationCanceled {
            return PrivilegedResult(launched: false, cancelled: true, message: "Cancelled")
        }
        if execStatus != errAuthorizationSuccess {
            return nil
        }

        // Drain the output pipe. It closes when the script exits.
        if let pipe = pipeFile {
            let fd = fileno(pipe)
            var buffer = [UInt8](repeating: 0, count: 4096)
            while true {
                let count = buffer.withUnsafeMutableBufferPointer { read(fd, $0.baseAddress, $0.count) }
                if count < 0 {
                    if errno == EINTR { continue }
                    break
                }
                if count == 0 { break }
            }
            fclose(pipe)
        }
        return PrivilegedResult(launched: true, cancelled: false, message: "")
    }

    /// Looks up the (deprecated but still shipped) AuthorizationExecuteWithPrivileges.
    /// On newer macOS the symbol is only found through an explicit framework handle.
    private static func resolveExecuteWithPrivileges() -> UnsafeMutableRawPointer? {
        let name = "AuthorizationExecuteWithPrivileges"
        if let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), name) {
            return symbol
        }
        let frameworkPath = "/System/Library/Frameworks/Security.framework/Security"
        guard let handle = dlopen(frameworkPath, RTLD_LAZY) else { return nil }
        return dlsym(handle, name)
    }

    // MARK: - Fallback prompt (osascript)

    private static func runViaOsascript(scriptPath: String, prompt: String) -> PrivilegedResult {
        let safePrompt = prompt
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        let command = "/bin/sh '\(scriptPath)'"
        let appleScript = "do shell script \"\(command)\" with prompt \"\(safePrompt)\" with administrator privileges"

        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        task.arguments = ["-e", appleScript]
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = pipe
        do {
            try task.run()
        } catch {
            return PrivilegedResult(launched: false, cancelled: false, message: "The setup program could not start the installer helper.")
        }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        task.waitUntilExit()
        if task.terminationStatus == 0 {
            return PrivilegedResult(launched: true, cancelled: false, message: "")
        }
        let text = (String(data: data, encoding: .utf8) ?? "").lowercased()
        if text.contains("cancel") || text.contains("-128") {
            return PrivilegedResult(launched: false, cancelled: true, message: "Cancelled")
        }
        return PrivilegedResult(launched: false, cancelled: false, message: "Administrator access was not granted.")
    }
}
