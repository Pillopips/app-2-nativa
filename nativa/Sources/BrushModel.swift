import CoreGraphics
import Foundation

/// Pincel: trazos sobre la foto (aclarar, oscurecer, marcar piel, borrar). Cada trazo es una versión de la máscara con su parche
/// (antes / después); `Edit.maskVer` dice qué versión corresponde a cada paso del historial, así deshacer y rehacer también la mueven.
extension EditorModel {
    private var brush: BrushMask.Brush {
        BrushMask.Brush(mode: brushMode, soft: Double(brushSoft), flow: Double(brushFlow), op: Double(brushOp))
    }

    /// ¿Hay algo pintado?
    var maskHasStrokes: Bool { session?.mask?.any ?? false }

    /// Lleva la máscara a la versión `v` (deshaciendo y rehaciendo trazos por el árbol de versiones).
    func syncMask(to v: Int) {
        guard let m = session?.mask else { maskShown = v; return }
        func chain(_ x0: Int) -> [Int] {
            var a = [x0], x = x0
            while x != 0, let p = maskPatches[x]?.parent { a.append(p); x = p }
            if a.last != 0 { a.append(0) }
            return a
        }
        let a = chain(maskShown), b = chain(v)
        let common = a.first { b.contains($0) } ?? 0
        for x in a { if x == common { break }; if let p = maskPatches[x] { m.applyPatch(p.patch, after: false) } }
        var up: [Int] = []
        for x in b { if x == common { break }; up.append(x) }
        for x in up.reversed() { if let p = maskPatches[x] { m.applyPatch(p.patch, after: true) } }
        maskShown = v
        requestRender()
    }

    private func newVersion(_ patch: BrushMask.Patch) {
        let v = maskNext
        maskNext += 1
        maskPatches[v] = (parent: maskShown, patch: patch)
        maskShown = v
        edit.maskVer = v
        commit()
    }

    /// Punto de la vista previa (0…1, y hacia abajo) → píxel de la máscara (sistema de la foto original).
    private func maskPoint(_ n: CGPoint, _ m: BrushMask, _ s: DevelopSession) -> (Double, Double)? {
        let pl = s.placement(edit, scale: 1, showAll: false, noFrame: true)
        let W = Double(s.width), H = Double(s.height)
        guard W > 0, H > 0 else { return nil }
        let dx = (Double(n.x) - 0.5) * Double(pl.w) + Double(pl.ox)
        let dy = (Double(n.y) - 0.5) * Double(pl.h) + Double(pl.oy)
        let sx = W / 2 + Double(pl.m.0) * dx + Double(pl.m.1) * dy
        let sy = H / 2 + Double(pl.m.2) * dx + Double(pl.m.3) * dy
        return (sx / W * Double(m.w), sy / H * Double(m.h))
    }

    /// Radio del pincel en píxeles de la máscara (el tamaño es relativo al lado largo del recorte, como en la web).
    private func brushRadius(_ m: BrushMask, _ s: DevelopSession) -> Double {
        let pl = s.placement(edit, scale: 1, showAll: false, noFrame: true)
        let diam = brushDiameterFraction * Double(max(pl.w, pl.h))
        return max(0.8, diam / 2 * Double(m.w) / Double(max(1, s.width)))
    }

    /// Diámetro del pincel en fracción del lado largo del recorte (para dibujar el círculo en pantalla).
    /// Pincel grande y suave como el de VSCO: del 7,5 % al 24 % del lado largo (a media barra, como una quinta parte del ancho).
    var brushDiameterFraction: Double { 0.075 * pow(3.2, Double(brushSize)) }

    func brushBegin(_ n: CGPoint) {
        guard let s = session else { return }
        let m: BrushMask
        if let x = s.mask { m = x } else { m = BrushMask(photoW: s.width, photoH: s.height); s.mask = m }
        guard let p = maskPoint(n, m, s) else { return }
        let R = brushRadius(m, s)
        let st = BrushMask.Stroke(last: p, R: R, a: BrushMask.alpha(R, flow: Double(brushFlow)))
        stroke = st
        m.stamp(st, p.0, p.1, R, st.a, brush)
        requestRender()
    }

    func brushMove(_ n: CGPoint) {
        guard let s = session, let m = s.mask, let st = stroke, let p = maskPoint(n, m, s) else { return }
        m.strokeTo(st, p, brush)
        requestRender()
    }

    func brushEnd() {
        guard let s = session, let m = s.mask, let st = stroke else { return }
        stroke = nil
        let patch = m.end(st, brush)
        newVersion(patch)
    }

    func brushCancel() {
        guard let m = session?.mask, let st = stroke else { stroke = nil; return }
        stroke = nil
        m.cancel(st)
        requestRender()
    }

    /// «Borrar trazos» (se puede deshacer).
    func clearMask() {
        guard let m = session?.mask, let p = m.clearPatch() else { return }
        newVersion(p)
    }
}
