# Guida di setup — Come costruire la app MarcoGames

Questa guida ti porta da zero fino al gioco che gira sul tuo iPhone o iPad con un gamepad Bluetooth che funziona. È scritta passo-passo: puoi seguirla anche se non hai mai usato Xcode.

> **Nota**: questa guida è stata verificata con **Xcode 26** (il workflow è cambiato parecchio rispetto alle versioni precedenti — in particolare le cartelle del progetto sono "sincronizzate" automaticamente dal filesystem, non più trascinate a mano).

## Cosa ti serve prima di cominciare

- **Un Mac** con macOS abbastanza recente (macOS 15 Sequoia o più nuovo per Xcode 26).
- **Un iPhone o un iPad** su cui provare il gioco. Serve iOS/iPadOS **26.0 o superiore** (il progetto è configurato con questo target; se hai una versione precedente, abbassa `IPHONEOS_DEPLOYMENT_TARGET` come spiegato sotto).
- **Un cavo USB** per collegare l'iPhone/iPad al Mac la prima volta (poi si può anche senza, via Wi-Fi).
- **Un Apple ID**: quello che usi per l'App Store va benissimo. Non serve un "Apple Developer Account" a pagamento per provare l'app sul tuo dispositivo personale.
- **Un gamepad Bluetooth MFi** (es. GameSir G8 in modalità iOS, DualShock 4/5, Xbox controller) accoppiato al dispositivo via Bluetooth.
- **Un po' di pazienza**: Xcode è un programma grosso (15+ GB), scaricarlo richiede tempo.

## Passo 1 — Installare Xcode

1. Apri l'app **Mac App Store** (la icona blu con la A bianca).
2. In alto, nella barra di ricerca, scrivi `Xcode` e premi Invio.
3. Trova l'app chiamata semplicemente **Xcode** (autore: Apple), clicca **Ottieni** o **Installa**.
4. Scaricamento. Ci mette parecchio (dipende dalla connessione, da 30 minuti a qualche ora). Puoi fare altro nel frattempo.
5. Quando finisce, apri Xcode dal Launchpad o dalla cartella Applicazioni.
6. Al primo avvio ti chiede di accettare la licenza e installa "componenti aggiuntivi": clicca Install, inserisci la password del Mac, aspetta.

Quando vedi la schermata di benvenuto di Xcode con scritte tipo "Create New Project…", sei pronto.

## Passo 2 — Creare il progetto Xcode

1. In Xcode, vai su menu **File → New → Project…** (oppure premi ⌘⇧N).
2. Nella finestra che si apre, in alto seleziona la tab **iOS**, scegli il template **App**, clicca **Next**.
3. Compila la schermata **Choose options for your new project** esattamente così:
   - **Product Name**: `MarcoGames`
   - **Team**: il tuo nome (se non c'è, clicca "Add Account…" e accedi col tuo Apple ID, poi torna indietro e selezionalo)
   - **Organization Identifier**: `com.marcocesari` (o quello che vuoi, tutto attaccato senza spazi/caratteri strani)
   - **Bundle Identifier**: si compila da solo (`com.marcocesari.MarcoGames`)
   - **Interface**: **SwiftUI**
   - **Language**: **Swift**
   - **Storage**: **None**
4. Clicca **Next**.
5. Xcode chiede dove salvare. **Naviga dentro `marcogames/ios/MarcoGames/`** (non solo `marcogames/ios/`). Questo è importante: la cartella `ios/MarcoGames/` esiste già con dentro i file Swift e `WebAssets/` pre-preparati; Xcode creerà il suo progetto `MarcoGames.xcodeproj` e la sottocartella `MarcoGames/` al livello giusto.
6. Se Xcode chiede di creare un repo git, **togli la spunta** (il repo git sta fuori, alla radice di `marcogames/`).

   Alla fine avrai questa struttura:
   ```
   ios/MarcoGames/
   ├── MarcoGames.xcodeproj        ← creato da Xcode
   ├── MarcoGames/                 ← creato da Xcode
   │   ├── MarcoGamesApp.swift     ← generato da Xcode (DA SOSTITUIRE)
   │   ├── ContentView.swift       ← generato da Xcode (DA SOSTITUIRE)
   │   └── Assets.xcassets
   ├── MarcoGamesApp.swift         ← nostri file (DA SPOSTARE dentro MarcoGames/)
   ├── ContentView.swift
   ├── GameWebView.swift
   ├── GamepadBridge.swift
   └── WebAssets/                  ← gioco p5.js (DA SPOSTARE dentro MarcoGames/)
   ```

   **Se Xcode dice "A folder named 'MarcoGames' already exists"** → clicca **No / Don't Move to Trash** (la cartella contiene i nostri file; Xcode deve aggiungere i suoi al suo interno).

## Passo 3 — Spostare i nostri file dentro il progetto

In Xcode 26 non serve più trascinare i file a mano: la cartella `MarcoGames/` al livello del `.xcodeproj` è una **Synchronized Root Group**, cioè Xcode include automaticamente qualunque file (o sottocartella) presente sul filesystem.

Basta spostare (in Finder o via Terminale) i nostri file Swift e `WebAssets/` dentro la cartella `MarcoGames/` (quella allo stesso livello del `.xcodeproj`), sovrascrivendo gli Swift di default generati da Xcode.

Dal Terminale, dalla radice del progetto:

```bash
cd ios/MarcoGames
mv MarcoGamesApp.swift ContentView.swift GameWebView.swift GamepadBridge.swift MarcoGames/
mv WebAssets MarcoGames/
```

Torna in Xcode: nella barra laterale sinistra ora vedi automaticamente i 4 file Swift + la cartella `WebAssets` dentro il gruppo `MarcoGames`. Se ci sono duplicati di `MarcoGamesApp` o `ContentView`, è perché non hai sovrascritto quelli originali — cancella quelli vecchi e tieni i nostri.

> **Attenzione (Xcode 26)**: l'opzione "Create folder references" (cartella blu) non esiste più nella UI. Le sottocartelle dentro la Synchronized Group vengono incluse **mantenendo la struttura di cartelle** nell'app bundle — che è esattamente il comportamento che ci serve. Se apri il file `MarcoGames.xcodeproj/project.pbxproj` vedrai che `WebAssets` è elencato come `PBXFileReference` con `lastKnownFileType = folder` (già configurato nel repo).

## Passo 4 — Verificare deployment target e orientamento

1. Clicca sul nome del progetto `MarcoGames` in cima alla lista a sinistra.
2. Al centro appare il pannello di configurazione. Vai su **General**.
3. Scendi fino a **Deployment Info**:
   - **Minimum Deployments**: deve essere compatibile con la versione iOS del tuo dispositivo. Il progetto è configurato a **iOS 26.0**; se il tuo iPhone ha una versione più vecchia, abbassalo.
   - **iPhone Orientation / iPad Orientation**: solo **Landscape Left** e **Landscape Right** spuntate.

## Passo 5 — Firma e team

1. Sempre nel pannello del progetto, vai su **Signing & Capabilities**.
2. Assicurati che **Automatically manage signing** sia spuntato.
3. In **Team**, seleziona il tuo nome (quello che hai aggiunto prima). Se non lo vedi: clicca il pulsante, poi "Add an Account…", accedi con l'Apple ID.

Se Xcode segna un errore rosso tipo "Signing for 'MarcoGames' requires a development team", il team non è selezionato: sceglilo dalla lista.

## Passo 6 — Collegare il dispositivo e abilitare lo sviluppatore

1. Collega iPhone/iPad al Mac col cavo USB.
2. Sblocca il dispositivo. Se chiede "Fidati del computer?", tocca **Fidati** e inserisci il codice.
3. In Xcode, in alto al centro, accanto al pulsante ▶, c'è un menu che dice "My Mac" o "Any iOS Device". Cliccalo e seleziona il **nome del tuo dispositivo**.
4. Abilita **Modalità sviluppatore** sul dispositivo:
   - **Impostazioni → Privacy e sicurezza → Modalità sviluppatore**.
   - Se non la vedi: collegati prima con Xcode e prova a buildare una volta; dopo il primo tentativo apparirà.
   - Attivala, il dispositivo si riavvia. Al riavvio conferma "Attiva" e inserisci il codice.

## Passo 7 — Build e Run

1. Premi ▶ in alto a sinistra (oppure ⌘R).
2. La prima compilazione ci mette qualche minuto.
3. La prima volta, iOS potrebbe dire "App di sviluppatore non attendibile". Vai su **Impostazioni → Generali → VPN e gestione dispositivi**, trova il tuo Apple ID sotto "App per sviluppatori", entra, tocca **Fidati**.
4. Riavvia l'app dal dispositivo. Il gioco dovrebbe aprirsi a schermo intero orizzontale.

## Passo 8 — Accoppiare il gamepad

1. Metti il gamepad in pairing mode (per il GameSir G8 tieni premuto Home; switch in posizione **G/iOS**).
2. **Impostazioni → Bluetooth** sul dispositivo, accoppia il gamepad.
3. Apri la app MarcoGames. Il gamepad funziona subito: mappatura standard W3C già pre-configurata per `GamepadBridge.swift`.

Se il gamepad non è connesso, l'app mostra i controlli touch on-screen come fallback. Appena il gamepad si connette, i touch spariscono.

## Passo 9 — Icona dell'app (opzionale)

L'app ha lo slot icona predisposto ma vuoto (vedrai un'icona bianca di default sul dispositivo finché non la popoli). Per aggiungerla:

1. Prepara un PNG **1024×1024** (sfondo opaco, no trasparenza, no angoli arrotondati — ci pensa iOS).
2. In Xcode, nella barra laterale, apri `MarcoGames/Assets.xcassets → AppIcon`.
3. Trascina il PNG nel riquadro "Any Appearance" (il primo, in alto). Facoltativo: versioni "Dark" e "Tinted" nei riquadri successivi.
4. Rebuild (⌘R). L'icona appare sul dispositivo.

## Debug con Safari Web Inspector

Il gioco gira dentro un `WKWebView`. Per ispezionare JS/console/network:

1. Sul Mac: **Safari → Settings → Advanced → Show features for web developers**.
2. Sul dispositivo iOS: **Impostazioni → App → Safari → Advanced → Web Inspector**.
3. Builda in DEBUG (default in Xcode quando premi ▶). `webView.isInspectable = true` è già guardato da `#if DEBUG` in `GameWebView.swift`.
4. Apri Safari → menu **Develop → [nome-dispositivo] → MarcoGames**.

## Come aggiornare il gioco p5.js

**Nota importante**: la copia di `WebAssets/new_super_mario_bros_2d_all_stars/` bundle nell'app contiene **patch iOS-specifiche** in `sketch.js` e `src/mobile.js` che non esistono nel repo sorgente originale del gioco. Non sovrascrivere la copia bundled a cuor leggero — perderesti le patch.

Le patch servono a aggirare bug di `WKWebView` con URL `file://`:
- Shim Web Audio in `sketch.js` (`_loadSoundNative`) perché `loadSound` di p5.sound si blocca.
- Caricamento suoni differito con `setTimeout` per non bloccare `preload()`.
- Mappatura gamepad pre-configurata in `setup()`.
- Controlli touch nascosti quando il gamepad nativo è connesso (`mobile.js`).

Il piano a lungo termine è spostare il gioco su GitHub Pages (`https://marcocesari.github.io/...`) — in quel caso la maggior parte di queste patch sparisce, perché HTTPS non soffre dei bug di `file://`.

## Cosa fare se qualcosa non va

**Schermo nero, nessun errore nella console**
→ Probabile deployment target più alto della versione iOS del device. Controlla Passo 4.

**"WebAssets non trovato" (testo rosso su nero)**
→ La cartella `WebAssets` non è finita dentro la Synchronized Group. Verifica che sia dentro `ios/MarcoGames/MarcoGames/WebAssets/` (e non un livello più su).

**Xcode dice "Could not launch MarcoGames" o errori di firma**
→ Pannello progetto → Signing & Capabilities → verifica che il Team sia selezionato.

**Errore "Device is locked"**
→ Sblocca il dispositivo e premi di nuovo ▶.

**Il gamepad è accoppiato ma non muove Mario**
→ Controlla che `window.__p5NativeHost` sia `true` in Safari Web Inspector. Se lo è, controlla che `gpMapped` sia `true` e `gpMapping.jump === 0`. Se tutto ok, verifica che `navigator.getGamepads()` ritorni il gamepad sintetico (deve avere `id` che contiene "Native iOS Gamepad").

**Nessun suono**
→ Controlla in Safari Web Inspector: `getAudioContext().state` deve essere `"running"`. I suoni passano dallo shim `_loadSoundNative` che usa Web Audio direttamente (p5.sound non funziona in `WKWebView`).

## Riepilogo del flusso

```
Gamepad Bluetooth (MFi)
        ↓ (protocollo MFi, via iOS)
GCController framework
        ↓
GamepadBridge.swift (polling 60Hz via CADisplayLink)
        ↓ (JSON via evaluateJavaScript)
window.__nativeGamepadUpdate()
        ↓
native-gamepad-bridge.js (monkey-patch navigator.getGamepads)
        ↓
src/input.js pollGamepad()
        ↓
Gioco Mario: movimento, salto, ecc.
```

Il codice web continua a funzionare identico in Chrome e nei browser mobili — `window.__p5NativeHost` è undefined fuori dalla app iOS, quindi tutte le patch iOS sono no-op nel browser normale.
