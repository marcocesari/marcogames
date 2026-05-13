//
//  MarcoGamesApp.swift
//  MarcoGames
//
//  Entry point dell'applicazione SwiftUI.
//  Presenta ContentView, che è il selettore di giochi. I modifier
//  "immersivi" (no safe area, home indicator nascosto, schermo sempre
//  acceso) vivono dentro GamePlayerView, non qui — così il menu di
//  selezione resta una normale UI di sistema.
//

import SwiftUI

@main
struct MarcoGamesApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                // Forza tema scuro: si abbina al menu e al canvas dei giochi.
                .preferredColorScheme(.dark)
        }
    }
}
