# Context for Claude

Project-level notes about MarcoGames that are non-obvious from the code alone. README.md describes *what* the project is; SETUP.md walks through initial Xcode setup. This file captures *why* certain things are the way they are and what to watch out for when making changes.

## The bundled game has iOS-specific patches

`ios/MarcoGames/MarcoGames/MarcoGames/WebAssets/new_super_mario_bros_2d_all_stars/` is a **vendored snapshot** of Marco's original game repo at `/Users/marco/code/new_super_mario_bros_2d_all_stars/`, with **iOS-specific patches applied only to the bundled copy**. If you regenerate WebAssets from Marco's source, you'll lose these patches — re-apply them afterwards, or upstream them to the source repo gated on `window.__p5NativeHost`.

The patches are workarounds for WKWebView `file://` bugs:

- **`sketch.js`**
  - `_loadSoundNative(path, onSuccess, onError)` — a minimal p5.SoundFile-compatible shim built on Web Audio directly, because p5.sound's `loadSound` hangs in WKWebView (fetch succeeds, `decodeAudioData` callback never fires).
  - `loadSoundSafe` and the yoshiHatchSound line branch on `window.__p5NativeHost` to use `_loadSoundNative` on the native host and `loadSound` elsewhere.
  - `_loadAllSounds()` is called via `setTimeout(…, 0)` in `setup()` on native host (not in `preload()`) so a stuck audio decode can't block the canvas from appearing.
  - At the end of `setup()`, on native host: preset `useController = true; gpMapped = true;` and the standard W3C button indices for `gpMapping.jump/eat/dismount/callYoshi/start`, so the user bypasses the manual mapping flow — `GamepadBridge.swift` always emits standard mapping.
- **`src/mobile.js`**
  - `updateTouchControls` and `drawTouchControls` early-return when `window.__p5NativeHost && getGamepad()`, so on-screen touch UI disappears while a native gamepad is active and returns when it disconnects.
  - `drawNativeGamepadBanner()` — a 2.5s pill shown on connect/disconnect state flips. Hooked into the draw loop from `sketch.js` after `drawTouchControls()`.

`src/native-gamepad-bridge.js` is **not** patched per-bundle — its canonical source is `web-bridge/native-gamepad-bridge.js`, and the two are kept in sync.

## Eventual move to GitHub Pages hosting

The plan is to host the game at `https://marcocesari.github.io/new_super_mario_bros_2d_all_stars` and switch `GameWebView.swift` from `loadFileURL` to `webView.load(URLRequest(url: ...))`. Deferred because the ~30s–2min GH-Pages build loop is painful during active game dev.

When it happens, most of the patches above become unnecessary:

- Remove `_loadSoundNative` and the `window.__p5NativeHost` branches in `loadSoundSafe` / yoshiHatchSound → p5.sound's native `loadSound` works fine over HTTPS.
- Remove the `setTimeout(_loadAllSounds, 0)` workaround → sounds can go back into `preload()`.
- Remove the WKWebView preferences `allowFileAccessFromFileURLs` / `allowUniversalAccessFromFileURLs` in `GameWebView.swift` — these are `file://`-specific.

What **stays**: the gamepad auto-config in `setup()` and the touch-hide/banner logic in `mobile.js`. Those are about the native bridge, not hosting.

## Xcode project quirks to know

- The project was created with **Xcode 26**, which uses **`PBXFileSystemSynchronizedRootGroup`** — the inner `ios/MarcoGames/MarcoGames/MarcoGames/` folder auto-syncs with the project navigator. Don't try to drag-and-drop files or use "Create groups" — just put files on disk and they appear.
- `WebAssets` is **not** inside the synchronized group. It's a sibling of `MarcoGames.xcodeproj` at `ios/MarcoGames/MarcoGames/WebAssets/`, manually registered in `project.pbxproj` as a `PBXFileReference` with `lastKnownFileType = folder` (UUID prefix `FAB00…`). This preserves the folder structure in the app bundle, which the game's relative paths (`assets/mario.png`, `libraries/p5.min.js`, etc.) depend on.
- `IPHONEOS_DEPLOYMENT_TARGET = 26.0` — if a teammate has an older iPhone, lower this.
- `webView.isInspectable = true` is guarded by `#if DEBUG` in `GameWebView.swift`. To inspect in Safari, build in Debug and enable Web Inspector on both Mac and device (see SETUP.md).

## Gamepad button mapping (GamepadBridge.swift ↔ game)

`GamepadBridge.swift` serializes buttons to the **W3C standard mapping** (0=A, 1=B, 2=X, 3=Y, 4=L1, 5=R1, 6=L2, 7=R2, 8=Select, 9=Start/Menu, 10=L3, 11=R3, 12–15=D-pad, 16=Home). Axes are `[LX, LY, RX, RY]` with `-1` = up/left per Gamepad API convention. Any change to this mapping on the Swift side must be matched in `sketch.js`'s `setup()` preset.
