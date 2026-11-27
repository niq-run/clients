import AppKit
import Foundation
import CoreText

/// App lifecycle. The important job: keep the process out of App Nap so the
/// long-lived SSE connection and its callbacks keep running even when the
/// window is not the frontmost one. A live client must not be suspended by the
/// system for being idle.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var activity: NSObjectProtocol?

    func applicationDidFinishLaunching(_ notification: Notification) {
        registerBundledFonts()
        activity = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiated, .idleSystemSleepDisabled, .latencyCritical],
            reason: "niq keeps the live event stream connected"
        )
        NSApp.activate(ignoringOtherApps: true)
    }

    /// Registers the bundled logo font. The WebUI ships a woff2 subset of
    /// Sometype Mono (n / i / p only); it is committed here as a TTF so CoreText
    /// can load it. Registration is process-scoped and failure is non-fatal —
    /// the wordmark then falls back to the system monospace.
    private func registerBundledFonts() {
        guard let url = Bundle.main.url(forResource: "SometypeMonoLogo", withExtension: "ttf") else {
            FileHandle.standardError.write(Data("[niq] logo font not in bundle\n".utf8))
            return
        }
        var error: Unmanaged<CFError>?
        let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
        if !registered {
            let message = (error?.takeRetainedValue()).map { "\($0)" } ?? "unknown"
            FileHandle.standardError.write(Data("[niq] logo font registration failed: \(message)\n".utf8))
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        activity = nil
    }
}
