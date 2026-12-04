import AppKit

/// Global ⌘⇥ via a CGEvent tap (requires Accessibility). While the switcher is open it
/// swallows the keys it uses and switches when ⌘ is released.
/// The native ⌘⇥ app switcher is turned off while Switch runs and restored on quit.
@MainActor
final class HotkeyTap {
    private let switcher: SwitcherController
    private var tap: CFMachPort?

    private enum Key {
        static let tab: Int64 = 48, escape: Int64 = 53, returnKey: Int64 = 36, enter: Int64 = 76
        static let left: Int64 = 123, right: Int64 = 124, down: Int64 = 125, up: Int64 = 126
    }

    init(switcher: SwitcherController) { self.switcher = switcher }

    func start() -> Bool {
        if tap != nil { return true }
        SystemSwitcher.setEnabled(false)
        let mask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.flagsChanged.rawValue)
        let callback: CGEventTapCallBack = { _, type, event, refcon in
            guard let refcon else { return Unmanaged.passUnretained(event) }
            let me = Unmanaged<HotkeyTap>.fromOpaque(refcon).takeUnretainedValue()
            return MainActor.assumeIsolated { me.handle(type, event) }
        }
        guard let tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                                          options: .defaultTap, eventsOfInterest: CGEventMask(mask),
                                          callback: callback,
                                          userInfo: Unmanaged.passUnretained(self).toOpaque())
        else { return false }
        self.tap = tap
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        return true
    }

    private func handle(_ type: CGEventType, _ event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return Unmanaged.passUnretained(event)
        }

        let flags = event.flags
        let command = flags.contains(.maskCommand)

        if type == .flagsChanged {
            if switcher.isActive, !switcher.isSticky, !command { switcher.commit() }
            return Unmanaged.passUnretained(event)
        }

        guard type == .keyDown else { return Unmanaged.passUnretained(event) }
        let key = event.getIntegerValueField(.keyboardEventKeycode)

        if key == Key.tab, command || switcher.isSticky,
           !flags.contains(.maskAlternate), !flags.contains(.maskControl) {
            let reverse = flags.contains(.maskShift)
            if switcher.isActive { switcher.step(reverse ? -1 : 1) } else { switcher.start(reverse: reverse) }
            return nil
        }

        guard switcher.isActive else { return Unmanaged.passUnretained(event) }
        switch key {
        case Key.escape: switcher.cancel()
        case Key.left, Key.up: switcher.step(-1)
        case Key.right, Key.down: switcher.step(1)
        case Key.returnKey, Key.enter: switcher.commit()
        default: break
        }
        return nil // swallow everything else while the switcher is open
    }
}

/// Private SkyLight calls (also used by other switchers) to turn the Dock's ⌘⇥ / ⌘⇧⇥ off and on.
enum SystemSwitcher {
    @_silgen_name("CGSSetSymbolicHotKeyEnabled")
    private static func CGSSetSymbolicHotKeyEnabled(_ hotKey: Int32, _ enabled: Bool) -> Int32

    static func setEnabled(_ enabled: Bool) {
        _ = CGSSetSymbolicHotKeyEnabled(1, enabled) // ⌘⇥
        _ = CGSSetSymbolicHotKeyEnabled(2, enabled) // ⌘⇧⇥
    }
}
