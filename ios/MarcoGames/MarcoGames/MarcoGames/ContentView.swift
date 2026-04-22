//
//  ContentView.swift
//  MarcoGames
//
//  Vista root. Al momento contiene solo il WKWebView con il gioco; in futuro
//  qui potremmo aggiungere un selettore di giochi, impostazioni, ecc.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        GameWebView()
            .ignoresSafeArea()
            .background(Color.black)
    }
}

#Preview {
    ContentView()
}
