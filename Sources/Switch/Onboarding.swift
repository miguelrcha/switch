import AppKit
import SwiftUI

/// Simple post-install window: what needs to be set up, then "Let's start".
@MainActor
final class Onboarding {
    static let doneKey = "onboardingDone"
    private var window: NSWindow?
    private lazy var closeObserver = CloseObserver { [weak self] in self?.tearDown() }

    static var shouldShow: Bool {
        !UserDefaults.standard.bool(forKey: doneKey) || !Permissions.accessibility
    }

    func show() {
        if let window { return focus(window) }
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 10),
                              styleMask: [.titled, .closable, .fullSizeContentView],
                              backing: .buffered, defer: false)
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.appearance = NSAppearance(named: .darkAqua)
        window.backgroundColor = NSColor(Color.onboardingBackground)
        window.isReleasedWhenClosed = false
        window.delegate = closeObserver
        window.contentView = NSHostingView(rootView: OnboardingView { [weak self] in self?.finish() })
        window.setContentSize(window.contentView!.fittingSize)
        window.center()
        self.window = window
        focus(window)
    }

    private func focus(_ window: NSWindow) {
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    private func finish() {
        UserDefaults.standard.set(true, forKey: Self.doneKey)
        window?.close()
    }

    /// Drop the window and its SwiftUI view so the permission polling stops.
    private func tearDown() {
        window?.contentView = nil
        window = nil
    }
}

private final class CloseObserver: NSObject, NSWindowDelegate {
    let onClose: () -> Void
    init(_ onClose: @escaping () -> Void) { self.onClose = onClose }
    func windowWillClose(_ notification: Notification) { onClose() }
}

@MainActor
final class PermissionState: ObservableObject {
    @Published var accessibility = Permissions.accessibility
    @Published var screenRecording = Permissions.screenRecording
    private var timer: Timer?

    init() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                if self.accessibility != Permissions.accessibility { self.accessibility = Permissions.accessibility }
                if self.screenRecording != Permissions.screenRecording { self.screenRecording = Permissions.screenRecording }
            }
        }
    }

    deinit { timer?.invalidate() }
}

struct OnboardingView: View {
    @StateObject private var state = PermissionState()
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 84, height: 84)
                .padding(.bottom, 14)

            Text("Bem-vindo ao Switch")
                .font(.system(size: 22, weight: .bold))
            Text("Alt+Tab no estilo Windows. Segure ⌘ e aperte ⇥ para ver suas janelas e trocar entre elas.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
                .padding(.horizontal, 20)

            VStack(spacing: 0) {
                PermissionRow(symbol: "hand.raised.fill",
                              title: "Acessibilidade",
                              detail: "Necessária para o atalho ⌘⇥ funcionar.",
                              granted: state.accessibility,
                              action: Permissions.requestAccessibility)
                Divider().padding(.leading, 52)
                PermissionRow(symbol: "rectangle.on.rectangle",
                              title: "Gravação de tela",
                              detail: "Mostra as miniaturas das janelas.",
                              granted: state.screenRecording,
                              action: Permissions.requestScreenRecording)
            }
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.onboardingCard))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Color.white.opacity(0.06)))
            .padding(.top, 24)

            Text("Ative o Switch nos Ajustes do Sistema e volte aqui.")
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)
                .padding(.top, 10)

            Button(action: onStart) {
                Text("Let's start")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .foregroundStyle(.white)
                    .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(Color.accentBlue))
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.defaultAction)
            .padding(.top, 22)
        }
        .padding(.horizontal, 32)
        .padding(.top, 40)
        .padding(.bottom, 28)
        .frame(width: 480)
        .background(Color.onboardingBackground)
        .environment(\.colorScheme, .dark)
    }
}

extension Color {
    static let accentBlue = Color(red: 0.13, green: 0.45, blue: 0.95)
    /// Flat dark gray, no material/translucency.
    static let onboardingBackground = Color(white: 0.11)
    static let onboardingCard = Color(white: 0.155)
}

private struct PermissionRow: View {
    let symbol: String
    let title: String
    let detail: String
    let granted: Bool
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 15))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(Color(white: 0.28)))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13, weight: .semibold))
                Text(detail).font(.system(size: 11)).foregroundStyle(.secondary)
            }
            Spacer()
            if granted {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(.green)
            } else {
                Button("Abrir Ajustes", action: action)
                    .controlSize(.small)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
    }
}
