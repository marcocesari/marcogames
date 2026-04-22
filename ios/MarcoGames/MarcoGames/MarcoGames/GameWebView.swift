//
//  GameWebView.swift
//  MarcoGames
//
//  Wrapper SwiftUI intorno a un WKWebView che carica il gioco p5.js dal
//  bundle locale dell'app. Si occupa anche di:
//    - iniettare il flag window.__p5NativeHost (letto da native-gamepad-bridge.js)
//    - creare e avviare il GamepadBridge che forwarda input gamepad nativi al web
//

import SwiftUI
import WebKit

struct GameWebView: UIViewRepresentable {

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()

        // Permette l'audio in linea senza richiedere gesture utente (altrimenti
        // la musica del gioco non parte finché non si tocca lo schermo).
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []

        // Allow file:// pages to load other file:// resources as same-origin.
        // p5.sound's AudioWorklet module fetch otherwise fails with
        // "Cross-origin script load denied", which blocks p5 setup entirely.
        config.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
        config.setValue(true, forKey: "allowUniversalAccessFromFileURLs")

        // Iniettiamo un flag globale PRIMA che gli script della pagina partano,
        // così native-gamepad-bridge.js capisce di essere dentro l'app iOS.
        let marker = WKUserScript(
            source: "window.__p5NativeHost = true;",
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )
        config.userContentController.addUserScript(marker)

        // Preferences: attiva developer tools per facilitare il debug via Safari.
        if #available(iOS 16.4, *) {
            // Abilita Web Inspector (Safari → Develop → [dispositivo])
            // Utile in fase di sviluppo; rimuovere prima di rilasciare in App Store.
            config.defaultWebpagePreferences.preferredContentMode = .mobile
        }

        let webView = WKWebView(frame: .zero, configuration: config)

        // Sfondo nero e scroll disabilitato: il gioco è un canvas che deve
        // occupare l'intero schermo senza rimbalzi.
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black

        #if DEBUG
        if #available(iOS 16.4, *) { webView.isInspectable = true }
        #endif

        // Carica index.html dal bundle. Il path è
        // WebAssets/new_super_mario_bros_2d_all_stars/index.html (mantenuto come
        // cartella referenziata in Xcode, non "group", per preservare struttura).
        if let indexURL = Bundle.main.url(
            forResource: "index",
            withExtension: "html",
            subdirectory: "WebAssets/new_super_mario_bros_2d_all_stars"
        ) {
            webView.loadFileURL(indexURL, allowingReadAccessTo: Bundle.main.bundleURL)
        }

        // Avviamo il ponte gamepad. Lo teniamo nel coordinator per evitare
        // che venga deallocato quando makeUIView finisce.
        context.coordinator.bridge = GamepadBridge(webView: webView)
        context.coordinator.bridge?.start()

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // Nessun aggiornamento: il WebView si configura una sola volta.
    }

    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        coordinator.bridge?.stop()
    }

    final class Coordinator {
        var bridge: GamepadBridge?
    }
}
