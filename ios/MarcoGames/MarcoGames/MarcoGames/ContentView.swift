//
//  ContentView.swift
//  MarcoGames
//
//  Vista root. Mostra la lista dei giochi disponibili: ogni gioco è un
//  tile orizzontale grande con l'artwork hero. Scroll laterale per
//  vedere altri giochi quando aggiunti. Toccando una tile si apre
//  GamePlayerView con il WKWebView a tutto schermo.
//
//  L'app è landscape-only (vedi build settings, INFOPLIST_KEY_UI...).
//  Tutti i giochi devono rispettare il contratto bridge documentato in
//  super_vexo/BRIDGE.md.
//

import SwiftUI

struct Game: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let url: URL
    let imageName: String
}

extension Game {
    static let library: [Game] = [
        Game(
            id: "super_mario",
            title: "New Super Mario Bros 2D",
            subtitle: "Platformer · p5.js",
            url: URL(string: "https://marcocesari.github.io/new_super_mario_bros_2d_all_stars/")!,
            imageName: "MarioHero"
        ),
        Game(
            id: "super_vexo",
            title: "Super Vexo",
            subtitle: "Space adventure · Three.js",
            url: URL(string: "https://marcocesari.github.io/super_vexo/")!,
            imageName: "SuperVexoHero"
        ),
    ]
}

// MARK: - Brand

// Bologna FC "rossoblù" — red and blue side by side, never blended (a
// red↔blue gradient passes through magenta, which we want to avoid).
private let brandRed  = Color(red: 0.86, green: 0.15, blue: 0.15)   // #DC2626
private let brandBlue = Color(red: 0.23, green: 0.51, blue: 0.96)   // #3B82F6

/// Wordmark glyph: a gamepad SF Symbol coloured with a hard-stop
/// gradient — red on the left half, blue on the right. A nod to
/// Bologna's rossoblù home kit. Hard stops keep the colours discrete
/// (no magenta blend in the middle).
struct BrandMark: View {
    var body: some View {
        Image(systemName: "gamecontroller.fill")
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(
                LinearGradient(
                    stops: [
                        .init(color: brandRed,  location: 0.5),
                        .init(color: brandBlue, location: 0.5),
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
    }
}

// MARK: - Selection screen

struct ContentView: View {
    private static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.05, green: 0.07, blue: 0.14),
            Color.black
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    var body: some View {
        NavigationStack {
            ZStack {
                Self.backgroundGradient
                    .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 8) {
                    header
                    tileStrip
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Game.self) { game in
                GamePlayerView(game: game)
            }
        }
    }

    /// Quiet wordmark in the top-left: a pill with a bicolor brand mark
    /// (rossoblù) and the app name in tracked-out monospace caps. Reads
    /// as a retro arcade/console nameplate without dominating the artwork.
    private var header: some View {
        HStack(spacing: 9) {
            BrandMark()
            Text("MARCOGAMES")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .tracking(2)
                .foregroundStyle(.white.opacity(0.9))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(.white.opacity(0.06))
                .overlay(Capsule().strokeBorder(.white.opacity(0.08), lineWidth: 1))
        )
        .padding(.leading, 24)
        .padding(.top, 12)
    }

    private var tileStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 24) {
                ForEach(Game.library) { game in
                    NavigationLink(value: game) {
                        GameTile(game: game)
                    }
                    .buttonStyle(TilePressStyle())
                    .accessibilityLabel(game.title)
                    .accessibilityHint(game.subtitle)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Tile

struct GameTile: View {
    let game: Game

    // Sized to fill most of landscape iPhone 17 (~956x440 pt usable) while
    // still letting the next tile peek in on the right. Aspect ~2.12:1
    // closely matches the hero PNGs (~2.2:1) so cropping is minimal.
    private let tileWidth: CGFloat = 720
    private let tileHeight: CGFloat = 340

    // The hero PNG already contains the game title and tagline — no
    // text is overlaid on top.
    var body: some View {
        Image(game.imageName)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: tileWidth, height: tileHeight)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(.white.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.55), radius: 22, x: 0, y: 14)
    }
}

/// Subtle press-down feedback: scale + dim, no chrome.
struct TilePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Player

/// Schermata di gioco a tutto schermo. Nessun back button visibile.
///
/// Gesto "torna al menu":
///   1. Tocca l'angolo in alto a sinistra (hit area 90x90pt invisibile).
///   2. Dopo 0.5s di tenuta, compare un cerchio di progresso intorno al
///      dito che si riempie nei 2s successivi.
///   3. Al pieno, viene presentato un dialog di conferma — l'utente può
///      tornare al menu o continuare a giocare. Questo "doppio gate" evita
///      che si esca dal gioco per sbaglio e si perda il progresso.
///   4. Se l'utente rilascia il dito prima del pieno, il cerchio svanisce
///      e nulla accade.
struct GamePlayerView: View {
    let game: Game
    @Environment(\.dismiss) private var dismiss

    /// 0 prima della grace, poi animato a 1 nei 2s successivi.
    @State private var holdProgress: CGFloat = 0
    @State private var showConfirm = false
    @State private var holdTask: Task<Void, Never>?

    private let preFeedbackDelay: TimeInterval = 0.5
    private let fillDuration: TimeInterval = 2.0

    var body: some View {
        ZStack(alignment: .topLeading) {
            GameWebView(url: game.url)
                .ignoresSafeArea()
                .background(Color.black)

            backHoldHotspot
        }
        .toolbar(.hidden, for: .navigationBar)
        .persistentSystemOverlays(.hidden)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            cancelHold()
        }
        .confirmationDialog(
            "Exit \(game.title)?",
            isPresented: $showConfirm,
            titleVisibility: .visible
        ) {
            Button("Back to menu", role: .destructive) { dismiss() }
            Button("Keep playing", role: .cancel) { cancelHold() }
        } message: {
            Text("Your progress in this game may not be saved.")
        }
    }

    private var backHoldHotspot: some View {
        ZStack {
            if holdProgress > 0 {
                Circle()
                    .stroke(.white.opacity(0.18), lineWidth: 4)
                    .frame(width: 56, height: 56)

                // Red sweeps the right half of the circle (clockwise from
                // 12 to 6), blue sweeps the left half back up. Same
                // rossoblù split as the header mark, never blended.
                arc(from: 0,   to: min(holdProgress, 0.5), color: brandRed)
                arc(from: 0.5, to: max(0.5, holdProgress), color: brandBlue)
            }
        }
        .frame(width: 90, height: 90)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if holdTask == nil { startHold() }
                }
                .onEnded { _ in
                    // If the dialog is already up, leave the ring alone —
                    // the dialog itself is the "are you sure".
                    if !showConfirm { cancelHold() }
                }
        )
    }

    private func arc(from: CGFloat, to: CGFloat, color: Color) -> some View {
        Circle()
            .trim(from: from, to: to)
            .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
            .frame(width: 56, height: 56)
            .rotationEffect(.degrees(-90))
    }

    private func startHold() {
        holdTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(preFeedbackDelay))
            guard !Task.isCancelled else { return }
            withAnimation(.linear(duration: fillDuration)) {
                holdProgress = 1
            }
            try? await Task.sleep(for: .seconds(fillDuration))
            guard !Task.isCancelled else { return }
            showConfirm = true
        }
    }

    private func cancelHold() {
        holdTask?.cancel()
        holdTask = nil
        withAnimation(.easeOut(duration: 0.2)) {
            holdProgress = 0
        }
    }
}

#Preview {
    ContentView()
}
