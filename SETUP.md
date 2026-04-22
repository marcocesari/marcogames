# Guida di setup — Come costruire la app MarcoGames

Questa guida ti porta da zero fino al gioco che gira sul tuo iPhone o iPad con il gamepad GameSir G8 che funziona. È scritta passo-passo: puoi seguirla anche se non hai mai usato Xcode.

## Cosa ti serve prima di cominciare

- **Un Mac** con macOS abbastanza recente (meglio se macOS 14 Sonoma o più nuovo).
- **Un iPhone o un iPad** su cui provare il gioco. iOS 16 o superiore.
- **Un cavo USB** per collegare l'iPhone/iPad al Mac la prima volta (poi si può anche senza, via Wi-Fi).
- **Un Apple ID**: quello che usi per l'App Store va benissimo. Non serve un "Apple Developer Account" a pagamento per provare l'app sul tuo dispositivo personale.
- **Il gamepad GameSir G8** carico, e con lo switch in modalità **iOS (G)** — non Android/A.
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

Useremo Xcode per creare un progetto "vuoto" e poi ci trascineremo dentro i file che ho già preparato.

1. In Xcode, vai su menu **File → New → Project…** (oppure premi ⌘ Shift N).
2. Nella finestra che si apre, in alto seleziona la tab **iOS**.
3. Scegli il template **App** e clicca **Next**.
4. Compila la schermata **Choose options for your new project** esattamente così:
   - **Product Name**: `MarcoGames`
   - **Team**: il tuo nome (se non c'è, clicca "Add Account…" e accedi col tuo Apple ID, poi torna indietro e selezionalo)
   - **Organization Identifier**: `com.fab.marcogames` (puoi cambiare `fab` con quello che vuoi, basta che sia scritto tutto attaccato senza spazi né caratteri strani)
   - **Bundle Identifier**: si compila da solo, lascialo così (vedrai `com.fab.marcogames.MarcoGames`)
   - **Interface**: **SwiftUI** ← importante
   - **Language**: **Swift**
   - **Storage**: **None**
   - **Include Tests**: spuntato o no, come vuoi, non cambia nulla
5. Clicca **Next**.
6. Xcode ti chiede dove salvare il progetto. Naviga fino alla cartella `marco1/ios/` e clicca **Create**.

   Attenzione: Xcode creerà una sottocartella `MarcoGames` dentro `ios/`. Quindi alla fine il percorso sarà `marco1/ios/MarcoGames/MarcoGames.xcodeproj`. Questo è il comportamento corretto.

   Se ti chiede di creare un repo git, **togli la spunta** (il repo git ce l'abbiamo già fuori, in `marco1/`).

7. Si apre il progetto. Vedrai sulla sinistra la lista dei file, in cui Xcode ha creato già:
   - `MarcoGamesApp.swift`
   - `ContentView.swift`
   - `Assets.xcassets`
   - `Preview Content`
8. **Cancelliamo i due file Swift che Xcode ha creato, perché li sostituiamo con i miei**:
   - Clicca con il tasto destro su `MarcoGamesApp.swift` → **Delete** → **Move to Trash**.
   - Stessa cosa per `ContentView.swift` → **Delete** → **Move to Trash**.

## Passo 3 — Trascinare dentro i file Swift

Nel Finder apri la cartella `marco1/ios/MarcoGames/`. Trovi questi file:

- `MarcoGamesApp.swift`
- `ContentView.swift`
- `GameWebView.swift`
- `GamepadBridge.swift`

1. Selezionali tutti e quattro (click sul primo, Shift-click sull'ultimo).
2. Trascinali nella finestra di Xcode, dentro il gruppo `MarcoGames` (quello con la icona della cartella gialla, sotto `MarcoGames` in cima).
3. Xcode apre un dialogo. Controlla queste impostazioni:
   - **Copy items if needed**: **DESPUNTATO** (i file sono già nella cartella giusta, non vogliamo copiarli)
   - **Added folders**: selezionato **Create groups**
   - **Add to targets**: la casella accanto a `MarcoGames` deve essere **spuntata**
4. Clicca **Finish**.

I quattro file adesso sono nella lista di sinistra in Xcode.

## Passo 4 — Aggiungere la cartella WebAssets (il gioco p5.js)

Questo passo è delicato: la cartella `WebAssets` deve essere aggiunta come **folder reference** (cartella **blu** in Xcode), non come "group" (cartella gialla). Altrimenti i sottopercorsi dei file non si conservano e il gioco non trova i suoi asset.

1. Nel Finder apri `marco1/ios/MarcoGames/`. Vedi la cartella `WebAssets`.
2. Trascina la cartella `WebAssets` intera dentro Xcode, nel gruppo `MarcoGames`.
3. Nel dialogo che si apre, imposta così:
   - **Copy items if needed**: **DESPUNTATO**
   - **Added folders**: **Create folder references** ← questo è quello importante!
   - **Add to targets**: `MarcoGames` spuntato
4. Clicca **Finish**.

Ora in Xcode vedi una cartella **blu** chiamata `WebAssets`. Se è **gialla**, hai sbagliato: cancellala (Delete → Remove Reference) e riprova scegliendo "Create folder references".

## Passo 5 — Impostare orientamento e schermo intero

1. In Xcode, clicca sul nome del progetto `MarcoGames` in cima alla lista a sinistra (quello con la icona blu del progetto).
2. Al centro appare il pannello di configurazione. In alto ci sono le tab: **General**, **Signing & Capabilities**, ecc.
3. Vai su **General**.
4. Scendi fino alla sezione **Deployment Info**:
   - **Minimum Deployments**: metti **iOS 16.0**
   - **iPhone Orientation**: lascia spuntate solo **Landscape Left** e **Landscape Right**. Togli la spunta a Portrait e Upside Down.
   - **iPad Orientation**: stessa cosa, solo Landscape Left e Landscape Right.
   - **Status Bar Style**: metti la spunta su **Hide status bar** e **Requires full screen**.
5. Scorri ancora più giù, fino a **Supported Destinations**. Devi vedere sia "iPhone" che "iPad". Se manca iPad, clicca il **+** sotto la lista e aggiungilo.

## Passo 6 — Firma e team

1. Sempre nel pannello del progetto, vai su **Signing & Capabilities**.
2. Assicurati che **Automatically manage signing** sia spuntato.
3. In **Team**, seleziona il tuo nome (quello che hai aggiunto prima). Se non lo vedi: clicca il pulsante, poi "Add an Account…", accedi con l'Apple ID.
4. **Bundle Identifier**: lascialo com'è.

Se Xcode segna un errore rosso tipo "Signing for 'MarcoGames' requires a development team", significa che il team non è selezionato: sceglilo dalla lista.

## Passo 7 — Collegare il dispositivo e abilitare lo sviluppatore

1. Collega il tuo iPhone/iPad al Mac col cavo USB.
2. Sblocca il dispositivo. Potrebbe chiederti se "fidarti del computer": tocca **Fidati** e inserisci il codice.
3. In Xcode, in alto al centro, accanto al pulsante di avvio (il triangolo ▶), c'è un menu che dice "Any iOS Device" o simile. Cliccalo e seleziona il **nome del tuo dispositivo**.
4. Sul dispositivo devi abilitare la **Modalità sviluppatore** (richiesta da iOS 16 in su):
   - Vai in **Impostazioni → Privacy e sicurezza → Modalità sviluppatore**.
   - Se non la vedi: collegati prima con Xcode e prova a buildare una volta; dopo il primo tentativo apparirà.
   - Attivala, il dispositivo si riavvia.
   - Al riavvio conferma "Attiva" e inserisci il codice.

## Passo 8 — Build e Run

1. In Xcode, premi il triangolo ▶ in alto a sinistra (oppure ⌘R).
2. La prima compilazione ci mette qualche minuto (deve compilare anche le librerie di sistema).
3. La prima volta che parte sul dispositivo, iOS potrebbe dire "App di sviluppatore non attendibile". Vai su **Impostazioni → Generali → VPN e gestione dispositivi**, trova il tuo Apple ID sotto "App per sviluppatori", entra, tocca **Fidati**.
4. Riavvia l'app dal dispositivo. Il gioco dovrebbe aprirsi a schermo intero orizzontale.

## Passo 9 — Accoppiare il GameSir G8

1. Sul G8, assicurati che lo switch laterale sia in posizione **G (iOS)**.
2. Tieni premuto il pulsante Home del G8 finché non lampeggia in modalità pairing.
3. Sul iPhone/iPad vai in **Impostazioni → Bluetooth**. Accendi il Bluetooth se non è già su.
4. Aspetta che appaia "GameSir G8" nella lista dispositivi, toccalo per accoppiarlo.
5. Apri la app MarcoGames. Sei nel menu principale:
   - Scegli **I have a controller**.
   - La prima volta ti guida nella mappatura: ti dice "Press MOVE LEFT", premi una freccia, ecc. Fai tutta la sequenza.
   - Se la mappatura parte e riconosce i bottoni, il ponte funziona. 🎉

## Cosa fare se qualcosa non va

**Il gioco non si apre, schermo nero o errore "WebAssets non trovato"**
→ La cartella WebAssets non è stata aggiunta come "folder reference" (cartella blu). Rimuovi e riaggiungi con l'opzione giusta (Passo 4).

**Il gamepad non viene riconosciuto, la app resta ferma sul menu con "Waiting for controller…"**
→ Prova a uscire e rientrare nella app col gamepad già connesso. Se il G8 non si connette al sistema, controlla lo switch (deve essere su G), spegni/accendi, verifica in Impostazioni → Bluetooth.

**Xcode dice "Could not launch MarcoGames" o errori di firma**
→ Pannello progetto → Signing & Capabilities → verifica che il Team sia selezionato. Se l'Apple ID è appena stato aggiunto, aspetta qualche minuto che Xcode generi i certificati.

**Errore "Device is locked"**
→ Sblocca il dispositivo e premi di nuovo ▶.

**Nel gioco il d-pad va ma i bottoni no**
→ Rifai la mappatura: nella app tocca il titolo del gioco o chiudi/riapri, dovrebbe rimettere in mappatura. Mappatura salvata solo per sessione al momento.

## Come aggiornare il gioco in futuro

Quando modifichi il gioco p5.js (nel repo `/Users/marco/code/new_super_mario_bros_2d_all_stars/`), per vedere i cambiamenti nella app iOS devi ricopiare i file dentro `WebAssets/new_super_mario_bros_2d_all_stars/` dentro il progetto. Il modo più semplice è un piccolo script che copia la cartella (lo possiamo scrivere quando serve).

## Riepilogo del flusso

```
Gamepad G8 (Bluetooth)
        ↓ (MFi protocol, via iOS)
GCController framework
        ↓
GamepadBridge.swift (polling 60Hz)
        ↓ (JSON via evaluateJavaScript)
window.__nativeGamepadUpdate()
        ↓
native-gamepad-bridge.js (monkey-patch navigator.getGamepads)
        ↓
src/input.js pollGamepad()
        ↓
Gioco Mario: movimento, salto, ecc.
```

Tutto il pezzo "web" resta identico alla versione che gira in Chrome e nei browser mobili, quindi il gioco continua a funzionare anche da browser senza la app iOS.
