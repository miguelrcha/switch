import AppKit

/// Menu bar icon + a simple menu listing the commands (Rectangle-style).
@MainActor
final class StatusMenu: NSObject {
    private let switcher: SwitcherController
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let menu = NSMenu()

    init(switcher: SwitcherController) {
        self.switcher = switcher
        super.init()
        item.button?.image = Self.menuBarIcon()
        item.button?.toolTip = "Switch"
        menu.autoenablesItems = false
        build()
        item.menu = menu
    }

    private func build() {
        menu.addItem(command("Alternar janelas", "⌘ ⇥", symbol: "rectangle.on.rectangle", action: #selector(openForward)))
        menu.addItem(command("Janela anterior", "⌘ ⇧ ⇥", symbol: "arrow.uturn.backward", action: #selector(openBackward)))
        menu.addItem(.separator())
        menu.addItem(command("Próxima / anterior", "⇥  ← →", symbol: "arrow.left.arrow.right", action: #selector(noop)))
        menu.addItem(command("Trocar para a janela", "soltar ⌘", symbol: "checkmark.rectangle", action: #selector(noop)))
        menu.addItem(command("Cancelar", "esc", symbol: "xmark.rectangle", action: #selector(noop)))
        menu.addItem(.separator())
        menu.addItem(command("Sobre o Switch", "", symbol: "info.circle", action: #selector(about)))
        let quit = NSMenuItem(title: "Sair do Switch", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        quit.image = NSImage(systemSymbolName: "xmark.square", accessibilityDescription: nil)
        menu.addItem(quit)
    }

    private func command(_ title: String, _ shortcut: String, symbol: String, action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
        item.attributedTitle = Self.row(title, shortcut)
        return item
    }

    /// "Title ........ shortcut" with the shortcut right-aligned and dimmed, like the system does.
    private static func row(_ title: String, _ shortcut: String) -> NSAttributedString {
        let style = NSMutableParagraphStyle()
        style.tabStops = [NSTextTab(textAlignment: .right, location: 250)]
        let font = NSFont.menuFont(ofSize: 0)
        let text = NSMutableAttributedString(string: title, attributes: [.font: font, .paragraphStyle: style])
        if !shortcut.isEmpty {
            text.append(NSAttributedString(string: "\t" + shortcut, attributes: [
                .font: font, .foregroundColor: NSColor.secondaryLabelColor, .paragraphStyle: style,
            ]))
        }
        return text
    }

    @objc private func openForward() { openSticky(reverse: false) }
    @objc private func openBackward() { openSticky(reverse: true) }
    @objc private func noop() {}

    private func openSticky(reverse: Bool) {
        // Let the menu finish closing first.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [switcher] in
            switcher.start(reverse: reverse, sticky: true)
        }
    }

    @objc private func about() {
        NSApp.activate()
        NSApp.orderFrontStandardAboutPanel(options: [
            .credits: NSAttributedString(string: "Alt+Tab no estilo Windows para o macOS.\nSegure ⌘ e aperte ⇥.",
                                         attributes: [.font: NSFont.systemFont(ofSize: 11)]),
        ])
    }

    /// The two-windows logo, drawn as a template so it follows the menu bar color.
    static func menuBarIcon() -> NSImage {
        let image = NSImage(size: NSSize(width: 20, height: 17), flipped: true) { _ in
            NSColor.black.setStroke()
            NSColor.black.setFill()
            // back window: outline + 3 dots
            let back = NSBezierPath(roundedRect: NSRect(x: 1.25, y: 1.25, width: 13.5, height: 9.5), xRadius: 2, yRadius: 2)
            back.lineWidth = 1.5
            back.stroke()
            for i in 0..<3 {
                NSBezierPath(ovalIn: NSRect(x: 3.2 + CGFloat(i) * 2.3, y: 3.0, width: 1.6, height: 1.6)).fill()
            }
            // front window: solid, with 3 dots cut out
            let front = NSBezierPath(roundedRect: NSRect(x: 5.5, y: 6.0, width: 13.5, height: 10), xRadius: 2, yRadius: 2)
            for i in 0..<3 {
                front.appendOval(in: NSRect(x: 7.3 + CGFloat(i) * 2.3, y: 7.7, width: 1.6, height: 1.6))
            }
            front.windingRule = .evenOdd
            front.fill()
            return true
        }
        image.isTemplate = true
        return image
    }
}
