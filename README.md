# MarcoGames — app contenitore iOS per giochi p5.js

Una app iOS nativa che fa da "contenitore" a giochi scritti in p5.js,
risolvendo il problema principale dei gamepad Bluetooth su iOS: il sistema
operativo li vede (tramite il framework `GameController`), ma il WebView non
li espone alla Web Gamepad API. Questa app legge l'input gamepad via Swift e
lo forwarda nel gioco web come se fosse un normale gamepad.

## Architettura in breve

```
┌──────────────────────────────────────────────┐
│  App iOS (SwiftUI)                           │
│  ┌────────────────────────────────────────┐  │
│  │  WKWebView ← carica index.html locale  │  │
│  │  ┌──────────────────────────────────┐  │  │
│  │  │  Gioco p5.js                     │  │  │
│  │  │  (usa navigator.getGamepads())   │  │  │
│  │  │  ↑                               │  │  │
│  │  │  └─ native-gamepad-bridge.js     │  │  │
│  │  │     (monkey-patch su getGamepads)│  │  │
│  │  └──────────────────────────────────┘  │  │
│  └────────────────────────────────────────┘  │
│                ↑ evaluateJavaScript          │
│  GamepadBridge.swift (60Hz via CADisplayLink)│
│                ↑                             │
│  GameController framework (GCExtendedGamepad)│
│                ↑                             │
│           Gamepad GameSir G8                 │
└──────────────────────────────────────────────┘
```

La stessa versione del gioco (con lo script del bridge già incluso) gira
identica nel browser desktop, su mobile e dentro l'app iOS — il bridge JS è
un no-op quando non c'è un host nativo.

## Struttura del repo

```
marcogames/
├── README.md                  questo file
├── SETUP.md                   guida passo-passo per costruire l'app
├── CLAUDE.md                  note per Claude Code (invarianti, patch, piani)
├── .gitignore
├── design/
│   └── app-icon-source.png    sorgente 1254×1254 della icona app
├── ios/                       app iOS
│   └── MarcoGames/
│       ├── MarcoGames.xcodeproj
│       └── MarcoGames/
│           ├── MarcoGamesApp.swift
│           ├── ContentView.swift
│           ├── GameWebView.swift
│           ├── GamepadBridge.swift
│           ├── Assets.xcassets/
│           └── WebAssets/
│               └── new_super_mario_bros_2d_all_stars/
│                   └── …snapshot patchato del gioco p5.js…
└── web-bridge/
    └── native-gamepad-bridge.js   sorgente unica dello shim JS
```

Lo shim `native-gamepad-bridge.js` è mantenuto come sorgente unica in
`web-bridge/`; viene anche applicato al repo p5js originale
(`/Users/marco/code/new_super_mario_bros_2d_all_stars/src/`) e il file
corrispondente è stato copiato in `WebAssets/` per essere incluso nel bundle.

La copia bundled di `WebAssets/new_super_mario_bros_2d_all_stars/` contiene
patch iOS-specifiche in `sketch.js` e `src/mobile.js` (non presenti nel repo
sorgente) — vedi `CLAUDE.md` per dettagli prima di rigenerarla.

## Per cominciare

Leggi [SETUP.md](SETUP.md). Ti porta da "zero Xcode installato" fino al
gioco che gira sull'iPhone/iPad col gamepad Bluetooth.

## Aggiungere un nuovo gioco p5.js in futuro

L'approccio è lo stesso usato qui:

1. Scrivi/scarica il gioco p5.js come al solito.
2. Includi `web-bridge/native-gamepad-bridge.js` nel gioco con un `<script>`
   tag prima del codice di input del gioco.
3. Assicurati che il gioco usi `navigator.getGamepads()` invece di event
   listener `gamepadconnected`/`gamepaddisconnected` (il bridge supporta
   entrambi, ma il polling è più robusto su iOS).
4. Copia la cartella del gioco dentro `ios/MarcoGames/WebAssets/<nome-gioco>/`.
5. In `GameWebView.swift` cambia il path caricato oppure aggiungi una UI di
   selezione gioco.

## Stato

Funziona end-to-end sul dispositivo fisico.

- [x] Compilazione su Xcode 26
- [x] Esecuzione su iPhone (iOS 26+)
- [ ] Esecuzione su iPad (non ancora testato)
- [x] Gamepad Bluetooth MFi (testato con DualShock; GameSir G8 atteso uguale)
- [x] Mappatura e movimento Mario
- [x] Salto + Yoshi call/dismount
- [x] Audio (via shim Web Audio, workaround WKWebView — vedi `CLAUDE.md`)
- [x] Fallback controlli touch quando il gamepad non è connesso
- [x] Banner di connessione/disconnessione gamepad
- [x] Icona app
