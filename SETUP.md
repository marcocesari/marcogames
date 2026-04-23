# Guida di setup — Come costruire la app MarcoGames

Questa guida ti porta da zero fino al gioco che gira sul tuo iPhone o iPad con un gamepad Bluetooth che funziona. È scritta passo-passo: puoi seguirla anche se non hai mai usato Xcode.

> **Nota**: questa guida è stata verificata con **Xcode 26**. Il gioco è caricato in streaming da GitHub Pages (`https://marcocesari.github.io/new_super_mario_bros_2d_all_stars/`), quindi la app richiede connessione internet per partire.

## Cosa ti serve prima di cominciare

- **Un Mac** con macOS abbastanza recente (macOS 15 Sequoia o più nuovo per Xcode 26).
- **Un iPhone o un iPad** con iOS/iPadOS **26.0 o superiore** (se hai una versione precedente, abbassa `IPHONEOS_DEPLOYMENT_TARGET` come spiegato sotto).
- **Un cavo USB** per collegare il dispositivo al Mac la prima volta.
- **Un Apple ID**: quello che usi per l'App Store va benissimo. Non serve un "Apple Developer Account" a pagamento per provare l'app sul tuo dispositivo personale.
- **Un gamepad Bluetooth MFi** (es. GameSir G8 in modalità iOS, DualShock 4/5, Xbox controller) accoppiato al dispositivo via Bluetooth.
- **Connessione internet** sul dispositivo iOS (il gioco viene scaricato da GitHub Pages al primo avvio).

## Passo 1 — Installare Xcode

1. Apri l'app **Mac App Store**.
2. Cerca `Xcode` e installa l'app di Apple.
3. Al primo avvio accetta la licenza e lascia installare i componenti aggiuntivi (ci vuole un po').

Quando vedi la schermata di benvenuto di Xcode con "Create New Project…", sei pronto.

## Passo 2 — Creare il progetto Xcode

1. **File → New → Project…** (⌘⇧N).
2. Tab **iOS**, template **App**, **Next**.
3. Compila:
   - **Product Name**: `MarcoGames`
   - **Team**: il tuo nome (se non c'è, "Add Account…" e accedi con l'Apple ID)
   - **Organization Identifier**: `com.marcocesari` (o quello che vuoi)
   - **Interface**: **SwiftUI**
   - **Language**: **Swift**
   - **Storage**: **None**
4. **Next**.
5. Salva **dentro `marcogames/ios/MarcoGames/`** (non solo `marcogames/ios/`). La cartella esiste già con dentro i file Swift pre-preparati.
6. Se Xcode chiede di creare un repo git, **togli la spunta** (il repo git è alla radice di `marcogames/`).
7. **Se Xcode dice "A folder named 'MarcoGames' already exists"** → clicca **No / Don't Move to Trash**.

## Passo 3 — Spostare i nostri file dentro il progetto

In Xcode 26 la cartella `MarcoGames/` al livello del `.xcodeproj` è una **Synchronized Root Group**: Xcode include automaticamente qualunque file presente sul filesystem.

Dal Terminale, dalla radice del repo:

```bash
cd ios/MarcoGames
mv MarcoGamesApp.swift ContentView.swift GameWebView.swift GamepadBridge.swift MarcoGames/
```

Torna in Xcode: nella barra laterale sinistra vedi i 4 file Swift dentro il gruppo `MarcoGames`. Se ci sono duplicati di `MarcoGamesApp` o `ContentView` generati da Xcode, sovrascrivili con i nostri (o cancella quelli vecchi).

## Passo 4 — Verificare deployment target e orientamento

1. Clicca sul nome del progetto `MarcoGames` in cima alla lista a sinistra.
2. **General** → **Deployment Info**:
   - **Minimum Deployments**: **iOS 26.0** (abbassa se il tuo dispositivo ha una versione più vecchia).
   - **iPhone/iPad Orientation**: solo **Landscape Left** e **Landscape Right**.

## Passo 5 — Firma e team

1. **Signing & Capabilities** → **Automatically manage signing** spuntato.
2. **Team**: seleziona il tuo nome.

## Passo 6 — Collegare il dispositivo e abilitare lo sviluppatore

1. Collega iPhone/iPad al Mac col cavo USB; se chiede "Fidati del computer?", tocca **Fidati**.
2. In Xcode, nel menu in alto al centro accanto a ▶, seleziona il nome del dispositivo.
3. Abilita **Modalità sviluppatore** sul dispositivo: **Impostazioni → Privacy e sicurezza → Modalità sviluppatore**. Se non la vedi, prova prima a buildare una volta.

## Passo 7 — Build e Run

1. Premi ▶ (⌘R).
2. La prima volta iOS potrebbe dire "App di sviluppatore non attendibile": **Impostazioni → Generali → VPN e gestione dispositivi** → "Fidati".
3. Il gioco si apre a schermo intero orizzontale (dopo qualche secondo di caricamento da GitHub Pages).

## Passo 8 — Accoppiare il gamepad

1. Metti il gamepad in pairing mode.
2. **Impostazioni → Bluetooth** sul dispositivo, accoppialo.
3. Apri MarcoGames. Il gamepad funziona subito: mappatura standard W3C già pre-configurata.

Se il gamepad non è connesso, l'app mostra i controlli touch on-screen come fallback. Appena il gamepad si connette, i touch spariscono.

## Passo 9 — Icona dell'app (opzionale)

L'app ha l'icona predisposta. Per cambiarla:

1. Prepara un PNG **1024×1024** (sfondo opaco, no trasparenza, no angoli arrotondati).
2. In Xcode, apri `MarcoGames/Assets.xcassets → AppIcon`.
3. Trascina il PNG nel riquadro "Any Appearance".
4. Rebuild (⌘R).

## Aggiornare il gioco

Il gioco vive in `github.com/marcocesari/new_super_mario_bros_2d_all_stars`. Push su `main` → GitHub Pages rebuild (~30s–2min) → apri MarcoGames sul device: il nuovo gioco è lì.

Nessun rebuild iOS richiesto, a meno di modifiche al codice Swift nativo (gamepad bridge, WebView config, ecc.).

## Debug con Safari Web Inspector

Il gioco gira dentro un `WKWebView`. Per ispezionare JS/console/network:

1. Sul Mac: **Safari → Settings → Advanced → Show features for web developers**.
2. Sul dispositivo iOS: **Impostazioni → App → Safari → Advanced → Web Inspector**.
3. Builda in DEBUG (default in Xcode). `webView.isInspectable = true` è già guardato da `#if DEBUG`.
4. Apri Safari → **Develop → [nome-dispositivo] → MarcoGames**.

## Cosa fare se qualcosa non va

**Schermo nero, nessun errore**
→ Deployment target più alto della versione iOS del device. Controlla Passo 4.

**"Cannot connect to server" o simile**
→ Il dispositivo non ha internet, oppure GitHub Pages è down. Testa aprendo l'URL del gioco in Safari.

**Xcode errori di firma**
→ Signing & Capabilities → verifica che il Team sia selezionato.

**Il gamepad è accoppiato ma non muove Mario**
→ In Safari Web Inspector, verifica `window.__p5NativeHost === true` e `gpMapped === true`. Controlla che `navigator.getGamepads()[0].id` contenga "Native iOS Gamepad".

## Riepilogo del flusso

```
Gamepad Bluetooth (MFi)
        ↓
GCController framework
        ↓
GamepadBridge.swift (polling 60Hz via CADisplayLink)
        ↓ (JSON via evaluateJavaScript)
window.__nativeGamepadUpdate()
        ↓
src/native-gamepad-bridge.js (monkey-patch navigator.getGamepads)
        ↓
src/input.js pollGamepad()
        ↓
Gioco Mario: movimento, salto, ecc.
```

`window.__p5NativeHost` è `undefined` fuori dalla app iOS, quindi tutte le branch iOS-specific nel codice del gioco sono no-op nei browser normali.
