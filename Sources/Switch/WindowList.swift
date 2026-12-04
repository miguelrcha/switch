import AppKit
import ApplicationServices

/// Private but stable API (used by every window switcher) that maps an AX window to its CGWindowID.
@_silgen_name("_AXUIElementGetWindow")
private func _AXUIElementGetWindow(_ element: AXUIElement, _ windowID: UnsafeMutablePointer<CGWindowID>) -> AXError

struct WindowItem: Identifiable {
    let id: CGWindowID
    let pid: pid_t
    let appName: String
    let title: String
    let icon: NSImage?
    let size: CGSize
    let axWindow: AXUIElement

    var displayTitle: String { title.isEmpty ? appName : title }
}

enum WindowList {
    /// Visible standard windows on the current Space, front to back (≈ most recently used first).
    static func current() -> [WindowItem] {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let info = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else { return [] }

        let me = getpid()
        var axCache: [pid_t: [CGWindowID: AXUIElement]] = [:]
        var items: [WindowItem] = []

        for entry in info {
            guard (entry[kCGWindowLayer as String] as? Int) == 0,
                  let pid = entry[kCGWindowOwnerPID as String] as? pid_t, pid != me,
                  let id = entry[kCGWindowNumber as String] as? CGWindowID,
                  let boundsDict = entry[kCGWindowBounds as String] as? NSDictionary,
                  let bounds = CGRect(dictionaryRepresentation: boundsDict),
                  bounds.width >= 60, bounds.height >= 60
            else { continue }
            if let alpha = entry[kCGWindowAlpha as String] as? Double, alpha <= 0 { continue }
            guard let app = NSRunningApplication(processIdentifier: pid), app.activationPolicy == .regular else { continue }

            if axCache[pid] == nil { axCache[pid] = standardWindows(of: pid) }
            guard let axWindow = axCache[pid]?[id] else { continue }

            let title = (copy(axWindow, kAXTitleAttribute) as? String)
                ?? (entry[kCGWindowName as String] as? String) ?? ""
            items.append(WindowItem(
                id: id, pid: pid,
                appName: app.localizedName ?? "",
                title: title,
                icon: app.icon,
                size: bounds.size,
                axWindow: axWindow
            ))
        }
        return items
    }

    static func focus(_ item: WindowItem) {
        let appElement = AXUIElementCreateApplication(item.pid)
        AXUIElementSetAttributeValue(item.axWindow, kAXMainAttribute as CFString, kCFBooleanTrue)
        AXUIElementPerformAction(item.axWindow, kAXRaiseAction as CFString)
        AXUIElementSetAttributeValue(appElement, kAXFrontmostAttribute as CFString, kCFBooleanTrue)
        NSRunningApplication(processIdentifier: item.pid)?.activate()
        // Some apps re-raise their previous key window while activating; raise ours once more.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            AXUIElementPerformAction(item.axWindow, kAXRaiseAction as CFString)
        }
    }

    private static func standardWindows(of pid: pid_t) -> [CGWindowID: AXUIElement] {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.25)
        guard let windows = copy(app, kAXWindowsAttribute) as? [AXUIElement] else { return [:] }
        var result: [CGWindowID: AXUIElement] = [:]
        for window in windows {
            let subrole = copy(window, kAXSubroleAttribute) as? String
            guard subrole == nil || subrole == kAXStandardWindowSubrole || subrole == kAXDialogSubrole else { continue }
            var id: CGWindowID = 0
            if _AXUIElementGetWindow(window, &id) == .success { result[id] = window }
        }
        return result
    }

    private static func copy(_ element: AXUIElement, _ attribute: String) -> AnyObject? {
        var value: AnyObject?
        return AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success ? value : nil
    }
}
