//
//  MarcoGamesApp.swift
//  MarcoGames
//
//  Entry point dell'applicazione SwiftUI.
//  Presenta una singola vista a schermo intero con il WKWebView che carica
//  il gioco p5.js dal bundle locale.
//

import SwiftUI

@main
struct MarcoGamesApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                // Togliamo ogni safe area / bordo: il gioco occupa tutto lo schermo.
                .ignoresSafeArea()
                // Nasconde l'indicatore home (la barretta in basso su iPhone moderni).
                .persistentSystemOverlays(.hidden)
                // Forza tema scuro: il gioco ha sfondi neri.
                .preferredColorScheme(.dark)
                // Impedisce il dimming del display durante il gioco.
                .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
                .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        }
    }
}
