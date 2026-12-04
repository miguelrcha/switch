<p align="center">
  <img src="docs/icon.png" width="128" alt="Switch icon">
</p>

<h1 align="center">Switch</h1>

<p align="center">
  Windows-style Alt+Tab for macOS: hold <b>⌘</b>, press <b>⇥</b> and see every open window with a live thumbnail.
</p>

---

The built-in ⌘⇥ on macOS switches between **apps**. Switch switches between **windows**, the way Windows does: a panel appears in the middle of the screen with a preview of each window, and you just let go of ⌘ to jump to the one you picked.

It's a small menu bar app with nothing to configure.

## Shortcuts

| Shortcut | What it does |
| --- | --- |
| **⌘ ⇥** | Open the switcher / move to the next window |
| **⌘ ⇧ ⇥** | Move to the previous window |
| **← →** | Navigate between windows |
| **Release ⌘** | Switch to the selected window |
| **Esc** | Cancel |

You can also click a thumbnail. A quick ⌘⇥ tap jumps straight to your last window without showing the panel.

## Install

1. Download **Switch.zip** from [Releases](../../releases/latest) and move **Switch.app** to your **Applications** folder.
2. Open it. The app isn't notarized by Apple, so the first time right-click it → **Open** (or run `xattr -dr com.apple.quarantine /Applications/Switch.app`).
3. Follow the welcome screen and grant the permissions:

<p align="center">
  <img src="docs/onboarding.png" width="420" alt="Welcome screen">
</p>

| Permission | Why |
| --- | --- |
| **Accessibility** | Required: catches ⌘⇥ and brings the chosen window to the front |
| **Screen Recording** | Optional: draws the thumbnails (without it you get the app icon instead) |

While Switch is running it turns off the native macOS ⌘⇥. Quitting from the menu gives the system shortcut back.

Requires **macOS 14 (Sonoma)** or later. Runs on Apple Silicon and Intel. The app's interface is in Portuguese.

## Performance

Switch sits idle at about **0% CPU and ~22 MB of memory**. The app is around **1 MB**.

## Build from source

No Xcode project needed: it's a Swift Package.

```sh
git clone https://github.com/miguelrcha/switch.git
cd switch
./instalar.sh     # builds, installs to /Applications/Switch.app and opens it
./release.sh      # builds dist/Switch.zip (universal) for a release
```

To work on it in Xcode, open `Package.swift`.

## How it works

| File | Role |
| --- | --- |
| `HotkeyTap.swift` | Global event tap that catches ⌘⇥, arrows, Esc and the ⌘ release |
| `WindowList.swift` | Lists windows (CGWindowList + Accessibility) and focuses the chosen one |
| `Thumbnails.swift` | Captures thumbnails with ScreenCaptureKit |
| `SwitcherController.swift` / `SwitcherView.swift` | The floating SwiftUI panel |
| `StatusMenu.swift` | Menu bar icon and menu |
| `Onboarding.swift` | Welcome screen with the permissions |

## Limitations

- Only shows windows on the current Space; minimized windows are left out.
- Uses private macOS APIs (`_AXUIElementGetWindow` and `CGSSetSymbolicHotKeyEnabled`), so it can't ship on the App Store.

## License

[MIT](LICENSE) © 2026 Miguel Rocha
