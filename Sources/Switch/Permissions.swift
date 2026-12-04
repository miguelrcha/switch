import AppKit
import ApplicationServices

/// macOS never lets an app grant itself these; the onboarding window sends the user to the right place.
@MainActor
enum Permissions {
    static var accessibility: Bool { AXIsProcessTrusted() }
    static var screenRecording: Bool { CGPreflightScreenCaptureAccess() }

    private static var timer: Timer?

    /// Runs `onGranted` as soon as Accessibility is granted (now or later).
    static func whenAccessibilityGranted(_ onGranted: @escaping @MainActor () -> Void) {
        if accessibility { return onGranted() }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            MainActor.assumeIsolated {
                guard accessibility else { return }
                t.invalidate()
                onGranted()
            }
        }
    }

    static func requestAccessibility() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
    }

    static func requestScreenRecording() {
        // Registers Switch in the list (and shows the system prompt the first time).
        if CGRequestScreenCaptureAccess() { return }
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")
    }

    private static func open(_ url: String) {
        if let url = URL(string: url) { NSWorkspace.shared.open(url) }
    }
}
