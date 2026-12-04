import AppKit
import ScreenCaptureKit

/// Captures window thumbnails with ScreenCaptureKit (needs Screen Recording permission).
enum Thumbnails {
    static func capture(ids: [CGWindowID], maxHeight: CGFloat,
                        each: @escaping @MainActor (CGWindowID, NSImage) -> Void) async {
        guard CGPreflightScreenCaptureAccess(),
              let content = try? await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true)
        else { return }

        let wanted = Set(ids)
        let windows = content.windows.filter { wanted.contains($0.windowID) }
        let pixelHeight = maxHeight * 2 // retina

        await withTaskGroup(of: Void.self) { group in
            for window in windows {
                group.addTask {
                    let frame = window.frame
                    guard frame.height > 0 else { return }
                    let scale = min(1, pixelHeight / frame.height)
                    let config = SCStreamConfiguration()
                    config.width = max(1, Int(frame.width * scale))
                    config.height = max(1, Int(frame.height * scale))
                    config.showsCursor = false
                    config.ignoreShadowsSingleWindow = true
                    let filter = SCContentFilter(desktopIndependentWindow: window)
                    guard let cg = try? await SCScreenshotManager.captureImage(contentFilter: filter, configuration: config)
                    else { return }
                    let image = NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
                    let id = window.windowID
                    await MainActor.run { each(id, image) }
                }
            }
        }
    }
}
