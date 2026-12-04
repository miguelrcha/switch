import AppKit
import SwiftUI

@MainActor
final class SwitcherModel: ObservableObject {
    @Published var items: [WindowItem] = []
    @Published var selected = 0
    @Published var thumbnails: [CGWindowID: NSImage] = [:]
    @Published var thumbHeight: CGFloat = 160
    @Published var maxWidth: CGFloat = 1200
    var onPick: (Int) -> Void = { _ in }
}

/// Windows-style Alt+Tab: ⌘⇥ opens, each ⇥ advances, releasing ⌘ switches.
@MainActor
final class SwitcherController {
    let model = SwitcherModel()
    private(set) var isActive = false
    /// Opened from the menu: no ⌘ is held, so it waits for Enter / click / Esc.
    private(set) var isSticky = false

    private var panel: NSPanel?
    private var hosting: NSHostingView<SwitcherView>?
    private var showWork: DispatchWorkItem?
    private var generation = 0
    private var thumbCache: [CGWindowID: NSImage] = [:]

    init() {
        model.onPick = { [weak self] index in
            self?.model.selected = index
            self?.commit()
        }
    }

    func start(reverse: Bool, sticky: Bool = false) {
        let items = WindowList.current()
        guard !items.isEmpty else { return }
        generation += 1
        isActive = true
        isSticky = sticky

        let screen = Self.activeScreen()
        let count = items.count
        model.thumbHeight = min(count <= 6 ? 230 : count <= 12 ? 175 : 135, screen.visibleFrame.height * 0.27)
        model.maxWidth = screen.visibleFrame.width * 0.9 - 40
        model.items = items
        model.thumbnails = thumbCache.filter { id, _ in items.contains { $0.id == id } }
        model.selected = count == 1 ? 0 : (reverse ? count - 1 : 1)

        // A quick ⌘⇥ tap switches without flashing the panel, like Windows.
        let work = DispatchWorkItem { [weak self] in self?.showPanel() }
        showWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + (sticky ? 0 : 0.12), execute: work)

        let gen = generation
        let height = model.thumbHeight
        Task { @MainActor in
            await Thumbnails.capture(ids: items.map(\.id), maxHeight: height) { [weak self] id, image in
                guard let self else { return }
                self.thumbCache[id] = image
                if self.generation == gen { self.model.thumbnails[id] = image }
            }
        }
    }

    func step(_ delta: Int) {
        guard isActive, !model.items.isEmpty else { return }
        let n = model.items.count
        model.selected = ((model.selected + delta) % n + n) % n
        showPanel()
    }

    func commit() {
        guard isActive else { return }
        let item = model.items.indices.contains(model.selected) ? model.items[model.selected] : nil
        finish()
        if let item { WindowList.focus(item) }
    }

    func cancel() {
        guard isActive else { return }
        finish()
    }

    private func finish() {
        isActive = false
        isSticky = false
        showWork?.cancel()
        showWork = nil
        panel?.orderOut(nil)
    }

    private func showPanel() {
        guard isActive else { return }
        showWork?.cancel()
        let panel = self.panel ?? makePanel()
        guard let hosting else { return }
        let size = hosting.fittingSize
        let frame = Self.activeScreen().visibleFrame
        panel.setFrame(NSRect(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2,
                              width: size.width, height: size.height), display: true)
        panel.orderFrontRegardless()
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                            backing: .buffered, defer: false)
        panel.level = .popUpMenu
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        let hosting = NSHostingView(rootView: SwitcherView(model: model))
        panel.contentView = hosting
        self.hosting = hosting
        self.panel = panel
        return panel
    }

    private static func activeScreen() -> NSScreen {
        let mouse = NSEvent.mouseLocation
        return NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main ?? NSScreen.screens[0]
    }
}
