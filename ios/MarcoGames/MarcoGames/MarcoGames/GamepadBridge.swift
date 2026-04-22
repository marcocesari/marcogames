//
//  GamepadBridge.swift
//  MarcoGames
//
//  Legge lo stato del gamepad via Apple GameController framework, lo serializza
//  in JSON compatibile con la Web Gamepad API e lo inietta nel WKWebView
//  chiamando window.__nativeGamepadUpdate(...) definito da native-gamepad-bridge.js.
//
//  Funziona con qualsiasi controller MFi, incluso GameSir G8 in modalità iOS.
//

import Foundation
import GameController
import UIKit
@preconcurrency import WebKit

final class GamepadBridge {

    private weak var webView: WKWebView?
    private var displayLink: CADisplayLink?
    private var lastJSON: String = ""

    /// Tiene traccia se abbiamo già notificato al JS una connessione attiva.
    private var lastConnectedNotified: Bool = false

    init(webView: WKWebView) {
        self.webView = webView
    }

    // MARK: - Lifecycle

    func start() {
        // Registriamo gli osservatori per connessione/disconnessione controller.
        let nc = NotificationCenter.default
        nc.addObserver(self,
                       selector: #selector(controllerConnected),
                       name: .GCControllerDidConnect,
                       object: nil)
        nc.addObserver(self,
                       selector: #selector(controllerDisconnected),
                       name: .GCControllerDidDisconnect,
                       object: nil)

        // Avvia la scoperta dei controller wireless (utile per MFi già
        // accoppiati via Bluetooth — il sistema li rende disponibili subito,
        // ma questa chiamata accelera il riconoscimento).
        GCController.startWirelessControllerDiscovery(completionHandler: nil)

        // Se un controller è già connesso (app aperta con gamepad già pairato),
        // forziamo una notifica subito.
        if let _ = GCController.current ?? GCController.controllers().first {
            notifyConnection(connected: true)
        }

        // CADisplayLink è il polling a frame-rate del sistema (60/120Hz).
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 30,
                                                        maximum: 120,
                                                        preferred: 60)
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Connection events

    @objc private func controllerConnected(_ note: Notification) {
        notifyConnection(connected: true)
    }

    @objc private func controllerDisconnected(_ note: Notification) {
        // Se c'è ancora almeno un controller connesso, non segnalare disconnessione.
        if !GCController.controllers().isEmpty { return }
        notifyConnection(connected: false)
    }

    private func notifyConnection(connected: Bool) {
        guard connected != lastConnectedNotified else { return }
        lastConnectedNotified = connected
        let js = "window.__nativeGamepadConnection && window.__nativeGamepadConnection(\(connected ? "true" : "false"));"
        evaluate(js)
    }

    // MARK: - Frame polling

    @objc private func tick() {
        // Prendiamo il controller corrente (quello "dominante" scelto dal sistema),
        // con fallback al primo disponibile.
        guard let controller = GCController.current ?? GCController.controllers().first,
              let gp = controller.extendedGamepad
        else {
            return
        }

        // Costruisce l'array di 17 bottoni nell'ordine della "standard mapping"
        // della Web Gamepad API:
        //  0=A   1=B   2=X   3=Y
        //  4=L1  5=R1  6=L2  7=R2
        //  8=Select/Options  9=Start/Menu
        // 10=L3 11=R3
        // 12=DpadUp 13=DpadDown 14=DpadLeft 15=DpadRight
        // 16=Home
        var parts: [String] = []
        parts.reserveCapacity(17)

        parts.append(buttonJSON(gp.buttonA))
        parts.append(buttonJSON(gp.buttonB))
        parts.append(buttonJSON(gp.buttonX))
        parts.append(buttonJSON(gp.buttonY))
        parts.append(buttonJSON(gp.leftShoulder))
        parts.append(buttonJSON(gp.rightShoulder))
        parts.append(buttonJSON(gp.leftTrigger))
        parts.append(buttonJSON(gp.rightTrigger))
        parts.append(buttonJSON(gp.buttonOptions))  // 8 = Select
        parts.append(buttonJSON(gp.buttonMenu))     // 9 = Start
        parts.append(buttonJSON(gp.leftThumbstickButton))
        parts.append(buttonJSON(gp.rightThumbstickButton))
        parts.append(buttonJSON(gp.dpad.up))
        parts.append(buttonJSON(gp.dpad.down))
        parts.append(buttonJSON(gp.dpad.left))
        parts.append(buttonJSON(gp.dpad.right))
        parts.append(buttonJSON(gp.buttonHome))

        // Convenzione assi: standard Gamepad API vuole -1 = su/sinistra, +1 = giù/destra.
        // GameController: y = +1 su, quindi invertiamo y.
        let axes: [Float] = [
             gp.leftThumbstick.xAxis.value,
            -gp.leftThumbstick.yAxis.value,
             gp.rightThumbstick.xAxis.value,
            -gp.rightThumbstick.yAxis.value
        ]
        let axesJSON = axes.map { String(format: "%.4f", $0) }.joined(separator: ",")

        let json = "{\"buttons\":[\(parts.joined(separator: ","))],\"axes\":[\(axesJSON)]}"

        // Ottimizzazione: se lo stato non è cambiato dall'ultimo frame, non
        // chiamiamo evaluateJavaScript. Riduce molto il traffico main-thread ↔ web.
        if json == lastJSON { return }
        lastJSON = json

        evaluate("window.__nativeGamepadUpdate && window.__nativeGamepadUpdate(\(json));")
    }

    // MARK: - Helpers

    private func buttonJSON(_ btn: GCControllerButtonInput?) -> String {
        guard let btn = btn else { return "{\"p\":false,\"v\":0}" }
        let pressed = btn.isPressed ? "true" : "false"
        // value è 0..1 per trigger analogici, 0 o 1 per bottoni digitali
        let value = String(format: "%.3f", btn.value)
        return "{\"p\":\(pressed),\"v\":\(value)}"
    }

    private func evaluate(_ js: String) {
        guard let webView = webView else { return }
        // evaluateJavaScript deve girare sul main thread
        if Thread.isMainThread {
            webView.evaluateJavaScript(js, completionHandler: nil)
        } else {
            DispatchQueue.main.async {
                webView.evaluateJavaScript(js, completionHandler: nil)
            }
        }
    }
}
