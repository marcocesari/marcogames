# MarcoGames — app contenitore iOS per giochi p5.js

Una app iOS nativa che fa da "contenitore" a giochi scritti in p5.js,
risolvendo il problema principale dei gamepad Bluetooth su iOS: il sistema
operativo li vede (tramite il framework `GameController`), ma il WebView non
li espone alla Web Gamepad API. Questa app legge l'input gamepad via Swift e
lo forwarda nel gioco web come se fosse un normale gamepad.

I giochi girano in remoto su GitHub Pages — la app iOS è solo il
contenitore che li carica dentro un `WKWebView` e collega il gamepad
nativo. Aggiornare un gioco = push al suo repo, niente rebuild iOS.

Giochi inclusi al momento:

- **New Super Mario Bros 2D — All Stars** (p5.js):
  `https://marcocesari.github.io/new_super_mario_bros_2d_all_stars/`
- **Super Vexo and the Mystery of the System** (Three.js):
  `https://marcocesari.github.io/super_vexo/`

`ContentView` mostra un menu con i giochi disponibili; toccando una
voce si apre `GamePlayerView` con il `WKWebView` a tutto schermo.

## Architettura in breve

```
┌──────────────────────────────────────────────────────┐
│  App iOS (SwiftUI)                                   │
│  ┌────────────────────────────────────────────────┐  │
│  │  WKWebView ← carica da github.io               │  │
│  │  ┌──────────────────────────────────────────┐  │  │
│  │  │  Gioco p5.js                             │  │  │
│  │  │  (usa navigator.getGamepads())           │  │  │
│  │  │  ↑                                       │  │  │
│  │  │  └─ src/native-gamepad-bridge.js         │  │  │
│  │  │     (monkey-patch su getGamepads)        │  │  │
│  │  └──────────────────────────────────────────┘  │  │
│  └────────────────────────────────────────────────┘  │
│                ↑ evaluateJavaScript                  │
│  GamepadBridge.swift (60Hz via CADisplayLink)        │
│                ↑                                     │
│  GameController framework (GCExtendedGamepad)        │
│                ↑                                     │
│           Gamepad Bluetooth MFi                      │
└──────────────────────────────────────────────────────┘
```

La stessa versione del gioco gira identica nel browser desktop, su mobile
e dentro l'app iOS — tutte le patch native sono gated su `window.__p5NativeHost`
(iniettato da `GameWebView.swift` via `WKUserScript`), quindi sono no-op nel
browser normale.

## Struttura del repo

```
marcogames/
├── README.md                  questo file
├── SETUP.md                   guida passo-passo per costruire l'app
├── CLAUDE.md                  note per Claude Code (invarianti, contratti)
├── .gitignore
├── design/
│   └── app-icon-source.png    sorgente 1254×1254 della icona app
└── ios/                       app iOS
    └── MarcoGames/
        ├── MarcoGames.xcodeproj
        └── MarcoGames/
            ├── MarcoGamesApp.swift
            ├── ContentView.swift
            ├── GameWebView.swift
            ├── GamepadBridge.swift
            └── Assets.xcassets/
```

Il codice del gioco p5.js (+ lo shim `native-gamepad-bridge.js`) vive nel
repo separato `github.com/marcocesari/new_super_mario_bros_2d_all_stars`.

## Per cominciare

Leggi [SETUP.md](SETUP.md). Ti porta da "zero Xcode installato" fino al
gioco che gira sull'iPhone/iPad col gamepad Bluetooth.

## Aggiungere un nuovo gioco

1. Scrivi/hostalo su GitHub Pages (o qualunque HTTPS). Se usa un
   bundler (Vite, ecc.), o committi `docs/` e configuri Pages su
   `main /docs` (come `super_vexo`), oppure usi una Action di build.
   Se è plain JS senza build step, Pages serve direttamente da `main /`
   (come `new_super_mario_bros_2d_all_stars`).
2. Includi il bridge gamepad seguendo `BRIDGE.md` (nel repo `super_vexo`)
   e usa `navigator.getGamepads()` per leggere l'input.
3. Aggiungi un nuovo entry in `Game.library` dentro `ContentView.swift`.
   Niente altro: il `GameWebView` accetta già qualsiasi URL.

## Stato

Funziona end-to-end sul dispositivo fisico.

- [x] Compilazione su Xcode 26
- [x] Esecuzione su iPhone (iOS 26+)
- [ ] Esecuzione su iPad (non ancora testato)
- [x] Gamepad Bluetooth MFi (testato con DualShock)
- [x] Mappatura e movimento Mario
- [x] Salto + Yoshi call/dismount
- [x] Audio
- [x] Fallback controlli touch quando il gamepad non è connesso
- [x] Banner di connessione/disconnessione gamepad
- [x] Icona app
- [x] Caricamento del gioco da GitHub Pages (update senza rebuild iOS)
