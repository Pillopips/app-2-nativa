import SwiftUI

/// Marco de recorte encima del encuadre completo: se mueve arrastrando dentro y se redimensiona desde las esquinas.
struct CropOverlay: View {
    @ObservedObject var model: EditorModel
    @State private var mode = 0              // 0 nada, 1 mover, 2 esquina
    @State private var start = (w: Float(0), h: Float(0), ox: Float(0), oy: Float(0))
    @State private var fixed = (x: Float(0), y: Float(0))
    @State private var sign = (x: Float(1), y: Float(1))

    var body: some View {
        GeometryReader { geo in
            let g = model.edit.geo
            let fr = g.frame(model.photoW, model.photoH)
            let fit = min(geo.size.width / CGFloat(fr.0), geo.size.height / CGFloat(fr.1))   // puntos por píxel de la foto
            let cx = geo.size.width / 2, cy = geo.size.height / 2
            let r = g.resolved(model.photoW, model.photoH, showAll: false)
            let rect = CGRect(x: cx + CGFloat(r.ox - r.w / 2) * fit, y: cy + CGFloat(r.oy - r.h / 2) * fit,
                              width: CGFloat(r.w) * fit, height: CGFloat(r.h) * fit)
            ZStack {
                Path { p in
                    p.addRect(CGRect(origin: .zero, size: geo.size))
                    p.addRect(rect)
                }
                .fill(Color.black.opacity(0.55), style: FillStyle(eoFill: true))
                Path { p in
                    for i in 1..<3 {
                        let x = rect.minX + rect.width * CGFloat(i) / 3, y = rect.minY + rect.height * CGFloat(i) / 3
                        p.move(to: CGPoint(x: x, y: rect.minY)); p.addLine(to: CGPoint(x: x, y: rect.maxY))
                        p.move(to: CGPoint(x: rect.minX, y: y)); p.addLine(to: CGPoint(x: rect.maxX, y: y))
                    }
                }
                .stroke(Color.white.opacity(0.35), lineWidth: 0.5)
                Rectangle().path(in: rect).stroke(Color.white, lineWidth: 1)
                ForEach(0..<4, id: \.self) { i in
                    let px = i % 2 == 0 ? rect.minX : rect.maxX, py = i < 2 ? rect.minY : rect.maxY
                    Path { p in
                        let dx: CGFloat = i % 2 == 0 ? 16 : -16, dy: CGFloat = i < 2 ? 16 : -16
                        p.move(to: CGPoint(x: px + dx, y: py)); p.addLine(to: CGPoint(x: px, y: py)); p.addLine(to: CGPoint(x: px, y: py + dy))
                    }
                    .stroke(Color.white, lineWidth: 3)
                }
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { v in changed(v, rect: rect, fit: Float(fit), r: r) }
                .onEnded { _ in mode = 0; model.commit() })
        }
    }

    private func changed(_ v: DragGesture.Value, rect: CGRect, fit: Float, r: (w: Float, h: Float, ox: Float, oy: Float)) {
        let W = model.photoW, H = model.photoH
        if mode == 0 {
            start = r
            let corners = [CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
                           CGPoint(x: rect.minX, y: rect.maxY), CGPoint(x: rect.maxX, y: rect.maxY)]
            var best = -1, bd: CGFloat = 36
            for (i, c) in corners.enumerated() {
                let d = hypot(c.x - v.startLocation.x, c.y - v.startLocation.y)
                if d < bd { bd = d; best = i }
            }
            if best >= 0 {
                mode = 2
                sign = (best % 2 == 0 ? -1 : 1, best < 2 ? -1 : 1)
                fixed = (r.ox - sign.x * r.w / 2, r.oy - sign.y * r.h / 2)   // esquina opuesta
            } else if rect.contains(v.startLocation) {
                mode = 1
            } else { mode = -1 }
        }
        var g = model.edit.geo
        let tx = Float(v.translation.width) / fit, ty = Float(v.translation.height) / fit
        if mode == 1 {
            // mover: la mayor fracción del desplazamiento que deja el recorte dentro de la foto
            var lo: Float = 0, hi: Float = 1
            if g.fits(W, H, cx: start.ox + tx, cy: start.oy + ty, a: start.w / 2, b: start.h / 2) { lo = 1 }
            else { for _ in 0..<14 { let m = (lo + hi) / 2; if g.fits(W, H, cx: start.ox + tx * m, cy: start.oy + ty * m, a: start.w / 2, b: start.h / 2) { lo = m } else { hi = m } } }
            g.w = start.w; g.h = start.h; g.ox = start.ox + tx * lo; g.oy = start.oy + ty * lo
        } else if mode == 2 {
            let qx = start.ox + sign.x * start.w / 2 + tx, qy = start.oy + sign.y * start.h / 2 + ty
            var w = max(64, (qx - fixed.x) * sign.x), h = max(64, (qy - fixed.y) * sign.y)
            if let ar = g.ratio(W, H) { if w / h > ar { w = h * ar } else { h = w / ar } }
            func place(_ k: Float) -> (Float, Float, Float, Float) {
                let ww = w * k, hh = h * k
                return (ww, hh, fixed.x + sign.x * ww / 2, fixed.y + sign.y * hh / 2)
            }
            var k: Float = 1
            var c = place(1)
            if !g.fits(W, H, cx: c.2, cy: c.3, a: c.0 / 2, b: c.1 / 2) {
                var lo: Float = 0.02, hi: Float = 1
                for _ in 0..<16 { let m = (lo + hi) / 2; let t = place(m); if g.fits(W, H, cx: t.2, cy: t.3, a: t.0 / 2, b: t.1 / 2) { lo = m } else { hi = m } }
                k = lo; c = place(k)
            }
            g.w = c.0; g.h = c.1; g.ox = c.2; g.oy = c.3
        } else { return }
        model.edit.geo = g
    }
}

