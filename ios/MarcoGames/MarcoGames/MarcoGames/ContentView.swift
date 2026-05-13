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

/// Small brand mark used as the wordmark's leading glyph: a gamepad
/// SF Symbol split vertically — red on the left half, blue on the right.
/// A nod to Bologna's rossoblù home kit, applied to the gamepad shape.
struct BrandMark: View {
    private let size: CGFloat = 14

    var body: some View {
        // Base layer: full gamepad in blue. The overlay paints the left
        // half red by masking a half-width rectangle onto a red copy.
        Image(systemName: "gamecontroller.fill")
            .font(.system(size: size, weight: .bold))
            .foregroundStyle(brandBlue)
            .overlay(
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: size, weight: .bold))
                    .foregroundStyle(brandRed)
                    .mask(
                        GeometryReader { geo in
                            Rectangle()
                                .frame(width: geo.size.width / 2)
                        }
                    )
            )
    }
}

// MARK: - Selection screen

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.05, green: 0.07, blue: 0.14),
                        Color.black
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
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

    var body: some View {
        // The hero PNG already contains the game title and tagline — we
        // intentionally don't overlay any text on top.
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

    /// 0 prima dei 0.5s di grace, poi 0..1 nei successivi 2s.
    @State private var holdProgress: CGFloat = 0
    @State private var isHolding = false
    @State private var showConfirm = false
    @State private var holdTask: Task<Void, Never>?

    private let preFeedbackDelay: TimeInterval = 0.5
    private let totalHoldDuration: TimeInterval = 2.5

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
            // Backdrop ring (visible only once holdProgress > 0).
            Circle()
                .stroke(.white.opacity(0.18), lineWidth: 4)
                .frame(width: 56, height: 56)
                .opacity(holdProgress > 0 ? 1 : 0)

            // Bicolor filling arc: red sweeps the first half of the
            // circle (right side, clockwise from 12), blue sweeps the
            // second half (left side, back up to 12). Same rossoblù
            // split as the header mark, never blended.
            Circle()
                .trim(from: 0, to: min(holdProgress, 0.5))
                .stroke(brandRed, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .frame(width: 56, height: 56)
                .rotationEffect(.degrees(-90))
                .opacity(holdProgress > 0 ? 1 : 0)

            Circle()
                .trim(from: 0.5, to: max(0.5, holdProgress))
                .stroke(brandBlue, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .frame(width: 56, height: 56)
                .rotationEffect(.degrees(-90))
                .opacity(holdProgress > 0.5 ? 1 : 0)

            // Subtle inner glow when getting close.
            Circle()
                .fill(.white.opacity(0.08))
                .frame(width: 56 * (0.85 + 0.15 * holdProgress),
                       height: 56 * (0.85 + 0.15 * holdProgress))
                .blur(radius: 6)
                .opacity(Double(holdProgress))
        }
        .frame(width: 90, height: 90)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isHolding { startHold() }
                }
                .onEnded { _ in
                    // Don't cancel the ring if we already triggered the
                    // dialog — the dialog itself is the "are you sure".
                    if !showConfirm { cancelHold() }
                }
        )
        .animation(.easeOut(duration: 0.2), value: holdProgress)
    }

    private func startHold() {
        isHolding = true
        let started = Date()
        holdTask?.cancel()
        holdTask = Task { @MainActor in
            while !Task.isCancelled {
                let elapsed = Date().timeIntervalSince(started)
                if elapsed >= totalHoldDuration {
                    holdProgress = 1
                    showConfirm = true
                    return
                }
                if elapsed < preFeedbackDelay {
                    holdProgress = 0
                } else {
                    let t = (elapsed - preFeedbackDelay) / (totalHoldDuration - preFeedbackDelay)
                    holdProgress = CGFloat(t)
                }
                try? await Task.sleep(nanoseconds: 16_000_000)
            }
        }
    }

    private func cancelHold() {
        holdTask?.cancel()
        holdTask = nil
        isHolding = false
        withAnimation(.easeOut(duration: 0.2)) {
            holdProgress = 0
        }
    }
}

#Preview {
    ContentView()
}
