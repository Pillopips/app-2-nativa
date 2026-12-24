import CoreImage
import MetalKit
import SwiftUI

/// Lienzo Metal: dibuja la foto revelada ajustada a la pantalla, con los gestos de la web:
/// dos dedos = ampliar y mover a la vez · un dedo con la foto ampliada = mover · doble toque = ajustar / ampliar ·
/// mantener pulsado = ver el original (al soltar vuelven los ajustes).
struct MetalCanvas: UIViewRepresentable {
    var image: CIImage?
    var tick: Int
    var interactive = true                 // en Recortar los gestos son del marco de recorte
    var resetToken = 0                     // al cambiar, vuelve a «ajustar»
    var onCompare: (Bool) -> Void = { _ in }
    var paintMode = false                  // Pincel: un dedo pinta (dos dedos siguen ampliando y moviendo)
    var onPaint: (Int, CGPoint) -> Void = { _, _ in }   // 0 empieza, 1 sigue, 2 termina, 3 se cancela; punto en la foto (0…1, y hacia abajo)
    var brushFraction: CGFloat = 0         // diámetro del pincel (fracción del lado largo de la foto) para dibujar su círculo
    var onTap: ((CGPoint) -> Void)? = nil  // un toque suelto (solo la herramienta Luna): punto en la foto, como en `onPaint`
    var mark: MoonMark? = nil              // círculo que se enseña un momento

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> MTKView {
        let v = MTKView(frame: .zero, device: ImageEngine.shared.device)
        let c = context.coordinator
        v.delegate = c
        c.view = v
        v.framebufferOnly = false
        // Siempre en coma flotante con EDR: lo SDR se ve igual y lo HDR puede pasar del blanco de la pantalla (luces de verdad)
        v.colorPixelFormat = .rgba16Float
        if let layer = v.layer as? CAMetalLayer {
            layer.wantsExtendedDynamicRangeContent = true
            layer.colorspace = CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)
        }
        v.isPaused = true
        v.layer.contentsGravity = .resizeAspect      // al cambiar de tamaño (modo herramienta) la última imagen no se deforma
        v.enableSetNeedsDisplay = true
        v.backgroundColor = UIColor(red: 9 / 255, green: 9 / 255, blue: 10 / 255, alpha: 1)      // el mismo negro que el resto (sin franjas)
        v.isMultipleTouchEnabled = true

        let pinch = UIPinchGestureRecognizer(target: c, action: #selector(Coordinator.pinch(_:)))
        let pan = UIPanGestureRecognizer(target: c, action: #selector(Coordinator.pan(_:)))
        pan.maximumNumberOfTouches = 1
        let dbl = UITapGestureRecognizer(target: c, action: #selector(Coordinator.doubleTap(_:)))
        dbl.numberOfTapsRequired = 2
        let hold = UILongPressGestureRecognizer(target: c, action: #selector(Coordinator.hold(_:)))
        hold.minimumPressDuration = 0.14
        hold.allowableMovement = 9
        let paint = UILongPressGestureRecognizer(target: c, action: #selector(Coordinator.paint(_:)))
        paint.minimumPressDuration = 0
        paint.allowableMovement = .greatestFiniteMagnitude
        paint.numberOfTouchesRequired = 1
        let tap = UITapGestureRecognizer(target: c, action: #selector(Coordinator.tap(_:)))
        tap.require(toFail: dbl)
        for g in [pinch, pan, dbl, hold, paint, tap] as [UIGestureRecognizer] { g.delegate = c; v.addGestureRecognizer(g) }
        c.pinchG = pinch; c.panG = pan; c.holdG = hold; c.paintG = paint; c.dblG = dbl; c.tapG = tap
        let cur = CAShapeLayer()
        cur.fillColor = UIColor.clear.cgColor
        cur.strokeColor = UIColor(red: 0.96, green: 0.86, blue: 0.3, alpha: 1).cgColor
        cur.lineWidth = 1.5
        cur.shadowColor = UIColor.black.cgColor; cur.shadowOpacity = 0.5; cur.shadowRadius = 1.5; cur.shadowOffset = .zero
        cur.opacity = 0
        v.layer.addSublayer(cur)
        c.cursor = cur
        let ring = CAShapeLayer()
        ring.fillColor = UIColor.clear.cgColor
        ring.strokeColor = UIColor.white.cgColor
        ring.lineWidth = 1.5
        ring.shadowColor = UIColor.black.cgColor; ring.shadowOpacity = 0.6; ring.shadowRadius = 2; ring.shadowOffset = .zero
        ring.opacity = 0
        v.layer.addSublayer(ring)
        c.ring = ring
        return v
    }

    func updateUIView(_ v: MTKView, context: Context) {
        let c = context.coordinator
        c.image = image
        c.onCompare = onCompare
        c.onPaint = onPaint
        c.paintMode = paintMode
        c.interactive = interactive
        c.onTap = onTap
        c.holdG?.minimumPressDuration = onTap == nil ? 0.14 : 0.35      // para tocar con calma sin que salte el «antes»
        if c.mark != mark { c.show(mark) }
        if paintMode && abs(c.brushFraction - brushFraction) > 1e-6 && c.brushFraction > 0 { c.brushFraction = brushFraction; c.flashCursor() }
        c.brushFraction = brushFraction
        if !paintMode { c.hideCursor(now: true) }
        if c.resetToken != resetToken || !interactive { c.resetToken = resetToken; c.zoom = 1; c.off = .zero }
        v.setNeedsDisplay()
    }

    final class Coordinator: NSObject, MTKViewDelegate, UIGestureRecognizerDelegate {
        weak var view: MTKView?
        var image: CIImage?
        var onCompare: (Bool) -> Void = { _ in }
        var onPaint: (Int, CGPoint) -> Void = { _, _ in }
        var paintMode = false
        var paintG: UILongPressGestureRecognizer?
        var dblG: UITapGestureRecognizer?
        var onTap: ((CGPoint) -> Void)?
        var tapG: UITapGestureRecognizer?
        var ring: CAShapeLayer?
        private(set) var mark: MoonMark?
        private var ringOn = false
        private var painting = false
        var cursor: CAShapeLayer?
        var brushFraction: CGFloat = 0
        private var hideWork: DispatchWorkItem?
        private var lastXf: (s: CGFloat, tx: CGFloat, ty: CGFloat, h: CGFloat, px: CGFloat, ew: CGFloat, eh: CGFloat)?
        var interactive = true
        var resetToken = 0
        var zoom: CGFloat = 1                // sobre «ajustar»
        var off: CGPoint = .zero             // desplazamiento del centro de la foto, en puntos de pantalla (y hacia abajo)
        var pinchG: UIPinchGestureRecognizer?
        var panG: UIPanGestureRecognizer?
        var holdG: UILongPressGestureRecognizer?
        private var lastPinch: (scale: CGFloat, loc: CGPoint)?
        private var comparing = false
        private let maxZoom: CGFloat = 8

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) { view.setNeedsDisplay() }

        // MARK: geometría

        /// Escala de «ajustar» en puntos de pantalla por píxel de la imagen.
        private func fitScale(_ v: UIView) -> CGFloat {
            guard let e = image?.extent, e.width > 0, e.height > 0 else { return 1 }
            return min(v.bounds.width / e.width, v.bounds.height / e.height)
        }

        /// Mantiene la foto dentro de la vista (sin huecos al ampliar; centrada si cabe).
        private func clamp(_ v: UIView) {
            guard let e = image?.extent else { return }
            zoom = min(max(zoom, 1), maxZoom)
            let s = fitScale(v) * zoom
            let mx = max(0, (e.width * s - v.bounds.width) / 2), my = max(0, (e.height * s - v.bounds.height) / 2)
            off.x = min(max(off.x, -mx), mx)
            off.y = min(max(off.y, -my), my)
        }

        /// Amplía a `z` manteniendo quieto el punto de la pantalla `p`.
        private func zoom(to z: CGFloat, at p: CGPoint, in v: UIView) {
            let z2 = min(max(z, 1), maxZoom)
            let c = CGPoint(x: v.bounds.midX, y: v.bounds.midY)
            let k = z2 / zoom
            off.x = (off.x - (p.x - c.x)) * k + (p.x - c.x)
            off.y = (off.y - (p.y - c.y)) * k + (p.y - c.y)
            zoom = z2
            clamp(v)
        }

        // MARK: gestos

        func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith o: UIGestureRecognizer) -> Bool {
            if (g === pinchG && o === panG) || (g === panG && o === pinchG) { return true }
            return (g === pinchG && o === paintG) || (g === paintG && o === pinchG)
        }

        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard interactive, image != nil else { return false }
            if g === paintG { return paintMode }
            if g === tapG { return onTap != nil }
            if paintMode && (g === panG || g === holdG || g === dblG) { return false }   // con el pincel, un dedo pinta
            if g === panG { return zoom > 1.001 }        // con la foto ajustada, arrastrar un dedo no hace nada
            return true
        }

        /// Punto de la vista → posición en la foto (0…1, y hacia abajo), con el zoom de ese momento.
        private func norm(_ p: CGPoint) -> CGPoint? {
            guard let x = lastXf, x.s > 0, x.ew > 0, x.eh > 0 else { return nil }
            let X = p.x * x.px, Yci = x.h - p.y * x.px
            let ix = (X - x.tx) / x.s, iy = (Yci - x.ty) / x.s
            return CGPoint(x: ix / x.ew, y: 1 - iy / x.eh)
        }

        @objc func paint(_ g: UILongPressGestureRecognizer) {
            guard let v = view, let n = norm(g.location(in: v)) else { return }
            switch g.state {
            case .began: painting = true; onPaint(0, n); showCursor(at: g.location(in: v))
            case .changed: if painting { onPaint(1, n); showCursor(at: g.location(in: v)) }
            case .ended: if painting { painting = false; onPaint(2, n) }; hideCursor()
            case .cancelled, .failed: if painting { painting = false; onPaint(3, n) }; hideCursor()
            default: break
            }
        }

        // MARK: la luna: tocarla y enseñar cuál es

        @objc func tap(_ g: UITapGestureRecognizer) {
            guard let v = view, let n = norm(g.location(in: v)) else { return }
            onTap?(n)
        }

        /// Enseña el círculo un segundo y medio; mientras tanto sigue a la foto si se amplía o se mueve.
        func show(_ m: MoonMark?) {
            mark = m
            ringOn = m != nil
            placeRing()
            guard let m else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                guard let self, self.mark?.id == m.id else { return }
                self.ringOn = false
                self.ring?.opacity = 0
            }
        }

        private func placeRing() {
            guard let r = ring else { return }
            CATransaction.begin(); CATransaction.setDisableActions(true)
            defer { CATransaction.commit() }
            guard ringOn, let m = mark, let x = lastXf, x.px > 0 else { r.opacity = 0; return }
            let X = m.at.x * x.ew * x.s + x.tx, Y = (1 - m.at.y) * x.eh * x.s + x.ty
            let d = max(24, m.size * max(x.ew, x.eh) * x.s / x.px + 10)
            r.path = UIBezierPath(ovalIn: CGRect(x: -d / 2, y: -d / 2, width: d, height: d)).cgPath
            r.position = CGPoint(x: X / x.px, y: (x.h - Y) / x.px)
            r.opacity = 1
        }

        // MARK: círculo del pincel (como VSCO: sigue al dedo y aparece en el centro al cambiar el tamaño)

        /// Diámetro del pincel en puntos de pantalla, con el zoom de ese momento.
        private var cursorDiameter: CGFloat {
            guard let x = lastXf, x.px > 0 else { return 0 }
            return brushFraction * max(x.ew, x.eh) * x.s / x.px
        }

        private func showCursor(at p: CGPoint) {
            guard let c = cursor else { return }
            hideWork?.cancel()
            let d = cursorDiameter
            CATransaction.begin(); CATransaction.setDisableActions(true)
            c.path = UIBezierPath(ovalIn: CGRect(x: -d / 2, y: -d / 2, width: d, height: d)).cgPath
            c.position = p
            c.opacity = 1
            CATransaction.commit()
        }

        func flashCursor() {
            guard let v = view, !painting else { return }
            showCursor(at: CGPoint(x: v.bounds.midX, y: v.bounds.midY))
            hideCursor(after: 0.8)
        }

        func hideCursor(now: Bool = false, after t: Double = 0.25) {
            hideWork?.cancel()
            guard let c = cursor else { return }
            if now { CATransaction.begin(); CATransaction.setDisableActions(true); c.opacity = 0; CATransaction.commit(); return }
            let w = DispatchWorkItem { [weak self] in
                guard let self, !self.painting else { return }
                self.cursor?.opacity = 0
            }
            hideWork = w
            DispatchQueue.main.asyncAfter(deadline: .now() + t, execute: w)
        }

        /// Al poner el segundo dedo se cancela el trazo en curso (como en la web).
        private func cancelPaint() {
            guard painting else { return }
            painting = false
            onPaint(3, .zero)
            paintG?.isEnabled = false; paintG?.isEnabled = true
        }

        @objc func pinch(_ g: UIPinchGestureRecognizer) {
            guard let v = view else { return }
            endCompare()
            cancelPaint()
            let loc = g.location(in: v)
            switch g.state {
            case .began:
                lastPinch = (g.scale, loc)
            case .changed:
                guard let l = lastPinch else { lastPinch = (g.scale, loc); return }
                off.x += loc.x - l.loc.x; off.y += loc.y - l.loc.y       // primero se mueve con el centro de los dedos…
                zoom(to: zoom * g.scale / l.scale, at: loc, in: v)       // …y luego se amplía alrededor de él
                lastPinch = (g.scale, loc)
                v.setNeedsDisplay()
            default:
                lastPinch = nil
            }
        }

        @objc func pan(_ g: UIPanGestureRecognizer) {
            guard let v = view, g.numberOfTouches <= 1 || g.state == .ended else { return }
            endCompare()
            let t = g.translation(in: v)
            off.x += t.x; off.y += t.y
            g.setTranslation(.zero, in: v)
            clamp(v)
            v.setNeedsDisplay()
        }

        @objc func doubleTap(_ g: UITapGestureRecognizer) {
            guard let v = view, image != nil else { return }
            endCompare()
            if zoom > 1.01 {
                zoom = 1; off = .zero
            } else {
                // 100 %: un píxel de la vista previa = un píxel de la pantalla (al menos el doble que «ajustar»)
                let px = 1 / (fitScale(v) * v.contentScaleFactor)
                zoom(to: max(2, px), at: g.location(in: v), in: v)
            }
            v.setNeedsDisplay()
        }

        @objc func hold(_ g: UILongPressGestureRecognizer) {
            switch g.state {
            case .began:
                if pinchG?.state == .changed || pinchG?.state == .began { return }
                comparing = true
                onCompare(true)
            case .ended, .cancelled, .failed:
                endCompare()
            default: break
            }
        }

        private func endCompare() {
            if comparing { comparing = false; onCompare(false) }
        }

        // MARK: dibujo

        func draw(in view: MTKView) {
            let engine = ImageEngine.shared
            guard let drawable = view.currentDrawable, let cb = engine.queue.makeCommandBuffer() else { return }
            let w = CGFloat(drawable.texture.width), h = CGFloat(drawable.texture.height)
            let bounds = CGRect(x: 0, y: 0, width: w, height: h)
            // fondo = el negro de la app (#09090a), para que no se vean franjas encima y debajo de la foto
            var out = CIImage(color: CIColor(red: 9 / 255, green: 9 / 255, blue: 10 / 255)).cropped(to: bounds)
            if let img = image {
                clamp(view)
                let e = img.extent
                let px = view.bounds.width > 0 ? w / view.bounds.width : view.contentScaleFactor     // píxeles por punto
                let s = min(w / e.width, h / e.height) * zoom
                let tx = (w - e.width * s) / 2 + off.x * px
                let ty = (h - e.height * s) / 2 - off.y * px        // la imagen de Core Image va con y hacia arriba
                lastXf = (s, tx, ty, h, px, e.width, e.height)
                placeRing()
                let fit = img
                    .transformed(by: CGAffineTransform(translationX: -e.minX, y: -e.minY))
                    .transformed(by: CGAffineTransform(scaleX: s, y: s))
                    .transformed(by: CGAffineTransform(translationX: tx, y: ty))
                out = fit.cropped(to: bounds).composited(over: out)
            }
            let dest = CIRenderDestination(mtlTexture: drawable.texture, commandBuffer: cb)
            dest.colorSpace = CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)
            dest.isFlipped = true
            _ = try? engine.context.startTask(toRender: out, to: dest)
            cb.present(drawable)
            cb.commit()
        }
    }
}
