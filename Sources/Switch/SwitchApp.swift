import AppKit

@main
enum SwitchMain {
    @MainActor static var delegate: AppDelegate?

    @MainActor static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        self.delegate = delegate
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let switcher = SwitcherController()
    private lazy var hotkeys = HotkeyTap(switcher: switcher)
    private var statusMenu: StatusMenu?
    private let onboarding = Onboarding()

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusMenu = StatusMenu(switcher: switcher)
        Permissions.whenAccessibilityGranted { [weak self] in
            _ = self?.hotkeys.start()
        }
        if Onboarding.shouldShow { onboarding.show() }
    }

    func applicationWillTerminate(_ notification: Notification) {
        SystemSwitcher.setEnabled(true) // give ⌘⇥ back to macOS
    }
}
