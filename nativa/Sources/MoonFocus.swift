import SwiftUI

/// Círculo que enseña un momento qué luna ha cogido la app (centro 0…1 en la vista previa, y hacia abajo, y diámetro en fracción de su lado largo).
struct MoonMark: Equatable {
    let id = UUID()
    let at: CGPoint
    let size: CGFloat
}

/// Herramienta «Luna»: un control de 0 a 12 que la apaga y le marca las manchas, el «Resplandor» (la luz que tiene alrededor: a 0 baja con ella,
/// a 6 vuelve la de la foto y de ahí a 12 se le añade) y el «Tamaño» de la zona que se corrige. La app la busca sola; si no la ve o coge otra cosa, se toca
/// en la foto (también vale para lunas pequeñas, crecientes, quemadas o de día).
extension EditorModel {
    /// Colocación de la foto en la vista previa con esta herramienta (sin marco).
    private func moonPlace(_ s: DevelopSession) -> Placement { s.placement(edit, scale: 1, showAll: false, noFrame: true) }

    /// Punto de la vista previa → punto de la foto (los dos de 0 a 1, y hacia abajo).
    private func photoPoint(_ n: CGPoint, _ s: DevelopSession) -> (x: Float, y: Float) {
        let p = moonPlace(s), W = Float(s.width), H = Float(s.height)
        let dx = (Float(n.x) - 0.5) * Float(p.w) + p.ox, dy = (Float(n.y) - 0.5) * Float(p.h) + p.oy
        return (0.5 + (p.m.0 * dx + p.m.1 * dy) / W, 0.5 + (p.m.2 * dx + p.m.3 * dy) / H)
    }

    /// Enseña un momento la luna que se está ajustando.
    private func showMoon(_ m: Moon, _ s: DevelopSession, zone: Float = 1) {
        let p = moonPlace(s), sx = (m.x - 0.5) * Float(s.width), sy = (m.y - 0.5) * Float(s.height)
        // (la matriz es un giro con o sin espejo: su inversa es ella misma traspuesta)
        let dx = p.m.0 * sx + p.m.2 * sy - p.ox, dy = p.m.1 * sx + p.m.3 * sy - p.oy
        let size = 2 * m.r * zone * Float(max(s.width, s.height)) / Float(max(p.w, p.h))
        moonMark = MoonMark(at: CGPoint(x: CGFloat(0.5 + dx / Float(p.w)), y: CGFloat(0.5 + dy / Float(p.h))), size: CGFloat(size))
    }

    /// Busca la luna al abrir la herramienta. `start`: si el control estaba a 0 sin haberlo tocado, lo sube ya (✕ lo deja como estaba).
    func lookForMoon(start: Bool) {
        guard let s = session else { return }
        moonState = .looking
        let e = edit
        Task {
            let m: Moon? = await Task.detached(priority: .userInitiated) { s.whereMoon(e) }.value
            guard s === session, moonOn, edit.moonAt == e.moonAt else { return }
            guard let m else { moonState = .none; return }
            moonState = .found
            if start && edit.moon == nil && edit.moonValue < Moon.start { edit.moon = Moon.start }
            showMoon(m, s)
        }
    }

    /// Al mover «Tamaño», enseña hasta dónde llega.
    func showMoonZone() {
        guard let s = session else { return }
        let e = edit
        Task {
            let m: Moon? = await Task.detached(priority: .userInitiated) { s.whereMoon(e) }.value
            guard s === session, moonOn, let m, edit.moonSize == e.moonSize else { return }
            showMoon(m, s, zone: m.ringSize(e.moonSize))
        }
    }

    /// Un toque en la foto: esa es la luna. Si ahí no hay ninguna, se queda la que había y lo dice.
    func tapMoon(_ n: CGPoint) {
        guard let s = session, moonState != .looking else { return }
        let p = photoPoint(n, s)
        guard p.x > 0, p.x < 1, p.y > 0, p.y < 1 else { return }
        let had = moonState
        moonState = .looking
        let e = edit
        Task {
            let r: (moon: Moon, at: [Float])? = await Task.detached(priority: .userInitiated) { s.tapMoon(p.x, p.y) }.value
            guard s === session, moonOn else { return }
            guard let r else { moonState = had == .none || had == .missedNone ? .missedNone : .missed; return }
            moonState = .found
            var x = edit
            x.moonAt = r.at
            if x.moonValue == 0 && (e.moon == nil || e.moon == 0) { x.moon = Moon.start }
            edit = x
            commit()
            showMoon(r.moon, s)
        }
    }

    /// «Restablecer»: los controles vuelven a donde empiezan y la luna, a la que encuentra la app.
    func resetMoon() {
        edit.clearMoon()
        commit()
        lookForMoon(start: false)
    }
}

struct MoonFocus: View {
    @ObservedObject var model: EditorModel

    private var doubled: Bool { model.takes.contains { $0.vis } }
    private var ready: Bool { !doubled && model.moonState != .none && model.moonState != .missedNone }

    private var note: String {
        if doubled { return "Con una doble exposición la luna no se ajusta." }
        switch model.moonState {
        case .looking: return "Buscando la luna…"
        case .found: return "¿Ha cogido otra cosa? Toca la luna en la foto."
        case .none: return "No veo la luna. Tócala en la foto."
        case .missed, .missedNone: return "Ahí no veo una luna. Amplía la foto y toca justo encima."
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            WebSlider(value: Binding(get: { model.edit.moonValue }, set: { model.edit.moon = ($0 * 10).rounded() / 10 }), range: 0...12, origin: Moon.start,
                      label: "Intensidad", valueText: Self.text(model.edit.moonValue), onEnd: { model.commit() })
            WebSlider(value: Binding(get: { model.edit.moonGlow }, set: { model.edit.moonGlow = ($0 * 10).rounded() / 10 }), range: 0...12, origin: 0,
                      label: "Resplandor", valueText: Self.text(model.edit.moonGlow), onEnd: { model.commit() })
            WebSlider(value: Binding(get: { model.edit.moonSize }, set: { let v = ($0 * 10).rounded() / 10; if v != model.edit.moonSize { model.edit.moonSize = v; model.showMoonZone() } }),
                      range: -6...6, origin: 0, label: "Tamaño", valueText: Self.signed(model.edit.moonSize), onEnd: { model.commit() })
        }
            .disabled(!ready).opacity(ready ? 1 : 0.35)
        Text(note)
            .font(.system(size: 12.5)).foregroundStyle(Color.mut)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 34)
            .padding(.bottom, 2)
    }

    static func signed(_ v: Float) -> String { (v > 0.05 ? "+" : v < -0.05 ? "−" : "") + text(abs(v)) }
    static func text(_ v: Float) -> String { v < 0.05 ? "0" : String(format: "%.1f", v).replacingOccurrences(of: ".", with: ",") }
}
