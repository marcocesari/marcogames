# Context for Claude

Project-level notes about MarcoGames that are non-obvious from the code alone. README.md describes *what* the project is; SETUP.md walks through initial Xcode setup. This file captures *why* certain things are the way they are and what to watch out for when making changes.

## Games are loaded from GitHub Pages, not bundled

`ContentView.swift` declares a `Game.library` array of `(id, title, subtitle, url)` entries. Tapping a row pushes `GamePlayerView`, which hosts `GameWebView(url:)` — a `WKWebView` that loads that URL. The two games today:

- `https://marcocesari.github.io/new_super_mario_bros_2d_all_stars/` (p5.js, source = `marcocesari/new_super_mario_bros_2d_all_stars`, Pages on `main /`)
- `https://marcocesari.github.io/super_vexo/` (Three.js, source = `marcocesari/super_vexo`, Pages on `main /docs` — see "Adding a new game" below)

To update a game, push to its repo — no iOS rebuild, no App Store re-submission.

This repo used to bundle the game under `ios/MarcoGames/MarcoGames/WebAssets/` with an ugly stack of file:// workarounds (`_loadSoundNative` Web Audio shim, `allowFileAccessFromFileURLs` preferences, deferred sound loading). That's all gone. If you ever need to look at the workarounds (e.g. to ship an offline build), check git history before Apr 2026.

Practical consequences:

- **The app needs internet to start.** There's no offline fallback. If that's a problem, reintroduce bundle-local loading (see git history) or add a cache layer.
- **GitHub Pages deploys take ~30s–2min** after push. Iterate locally in a browser first, then push.
- **The iOS app and a plain browser load the exact same URL.** The only runtime difference is `window.__p5NativeHost = true`, injected by `WKUserScript` in `GameWebView.swift` at `atDocumentStart`. All native-specific branches in the game code are gated on that flag.
- **The gamepad/native bridge contract is shared across all games** — see `super_vexo/BRIDGE.md` for the protocol. Any new game just needs to honor that contract; no changes here.

## Native-aware patches live in Marco's game repo

The game source at `marcocesari/new_super_mario_bros_2d_all_stars` contains iOS-native-aware logic, gated on `window.__p5NativeHost`:

- **`sketch.js` `setup()`** — preset W3C standard gamepad mapping (`useController = true; gpMapped = true; gpMapping.*`) so the player skips the manual mapping flow. `GamepadBridge.swift` always emits standard mapping.
- **`src/mobile.js` `updateTouchControls` / `drawTouchControls`** — early return when a native gamepad is active, so on-screen touch UI disappears. Returns when the gamepad disconnects.
- **`src/mobile.js` `drawNativeGamepadBanner()`** — a 2.5s pill shown on connect/disconnect state flips. Called from `sketch.js` draw loop after `drawTouchControls()`.
- **`src/native-gamepad-bridge.js`** — the monkey-patch shim that wires the Swift bridge's button/axis stream into `navigator.getGamepads()`. Also early-returns if `__p5NativeHost` is undefined.

All of these are no-ops in a regular browser.

## Gamepad button mapping (GamepadBridge.swift ↔ game)

`GamepadBridge.swift` serializes buttons to the **W3C standard mapping** (0=A, 1=B, 2=X, 3=Y, 4=L1, 5=R1, 6=L2, 7=R2, 8=Select, 9=Start/Menu, 10=L3, 11=R3, 12–15=D-pad, 16=Home). Axes are `[LX, LY, RX, RY]` with `-1` = up/left per Gamepad API convention. Any change to this mapping on the Swift side must be matched in `sketch.js`'s `setup()` preset in Marco's repo.

## Xcode project quirks to know

- Created with **Xcode 26**, which uses **`PBXFileSystemSynchronizedRootGroup`** — the inner `ios/MarcoGames/MarcoGames/MarcoGames/` folder auto-syncs with the project navigator. Don't drag-and-drop files or use "Create groups"; just put files on disk.
- `IPHONEOS_DEPLOYMENT_TARGET = 26.0` — if a teammate has an older iPhone, lower it.
- `webView.isInspectable = true` is guarded by `#if DEBUG` in `GameWebView.swift`. To inspect in Safari, build in Debug and enable Web Inspector on both Mac and device (see SETUP.md).
- App Transport Security is using defaults — github.io is HTTPS, so no Info.plist exception is needed.
