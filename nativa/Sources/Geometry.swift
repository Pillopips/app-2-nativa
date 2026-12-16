import Foundation

/// Recorte, enderezado, giro y volteo. Todo en píxeles de la foto completa y «ejes de salida» (x a la derecha, y hacia abajo,
/// origen en el centro del encuadre girado). JSON neutro.
struct AspectOption: Identifiable {
    let id: String
    let label: String
}

struct Geometry: Codable, Equatable {
    var angle: Float = 0          // grados (enderezar), -45…45
    var quarter: Int = 0          // giros de 90° en sentido horario
    var flip: Bool = false        // espejo horizontal
    var aspect: String = "orig"   // free, orig, 1:1, 4:5, 3:4, 3:2, 16:9, 9:16 …
    var w: Float = 0              // tamaño del recorte (0 = automático)
    var h: Float = 0
    var ox: Float = 0             // centro del recorte
    var oy: Float = 0

    var isIdentity: Bool { angle == 0 && quarter % 4 == 0 && !flip && w == 0 && (aspect == "orig" || aspect == "free") }

    static let aspects: [AspectOption] = [
        AspectOption(id: "free", label: "Libre"), AspectOption(id: "orig", label: "Original"), AspectOption(id: "1:1", label: "1:1"),
        AspectOption(id: "4:5", label: "4:5"), AspectOption(id: "3:4", label: "3:4"), AspectOption(id: "2:3", label: "2:3"),
        AspectOption(id: "3:2", label: "3:2"), AspectOption(id: "16:9", label: "16:9"), AspectOption(id: "9:16", label: "9:16")
    ]

    /// Matriz posición-en-la-foto = M · (d + off): sx = m0·dx + m1·dy, sy = m2·dx + m3·dy.
    var matrix: (Float, Float, Float, Float) {
        let phi = (angle + 90 * Float(quarter)) * Float.pi / 180
        let c = cos(phi), s = sin(phi), f: Float = flip ? -1 : 1
        return (c * f, s, -s * f, c)
    }

    /// Tamaño del encuadre completo (tras los giros de 90°), sin recortar.
    func frame(_ srcW: Float, _ srcH: Float) -> (Float, Float) { quarter % 2 != 0 ? (srcH, srcW) : (srcW, srcH) }

    /// ¿Cabe un rectángulo de centro (cx, cy) y semilados (a, b) dentro de la foto girada?
    func fits(_ srcW: Float, _ srcH: Float, cx: Float, cy: Float, a: Float, b: Float) -> Bool {
        let m = matrix
        let sx = abs(m.0 * cx + m.1 * cy), sy = abs(m.2 * cx + m.3 * cy)
        return sx + abs(m.0) * a + abs(m.1) * b <= srcW / 2 + 0.5 && sy + abs(m.2) * a + abs(m.3) * b <= srcH / 2 + 0.5
    }

    /// Proporción ancho/alto elegida (nil = libre).
    func ratio(_ srcW: Float, _ srcH: Float) -> Float? {
        switch aspect {
        case "free": return nil
        case "orig": let f = frame(srcW, srcH); return f.0 / f.1
        default:
            let p = aspect.split(separator: ":").compactMap { Float($0) }
            return p.count == 2 && p[1] > 0 ? p[0] / p[1] : nil
        }
    }

    /// Mayor rectángulo con esa proporción (centrado en cx, cy) que cabe en la foto girada.
    func largest(_ srcW: Float, _ srcH: Float, ratio ar: Float, cx: Float, cy: Float) -> (w: Float, h: Float) {
        let m = matrix
        let sx = abs(m.0 * cx + m.1 * cy), sy = abs(m.2 * cx + m.3 * cy)
        let t1 = (srcW / 2 - sx) / max(1e-4, abs(m.0) * ar + abs(m.1))
        let t2 = (srcH / 2 - sy) / max(1e-4, abs(m.2) * ar + abs(m.3))
        let t = max(1, min(t1, t2))
        return (2 * ar * t, 2 * t)
    }

    /// Recorte efectivo: si no hay recorte manual, el mayor rectángulo que cabe con la proporción elegida.
    func resolved(_ srcW: Float, _ srcH: Float, showAll: Bool) -> (w: Float, h: Float, ox: Float, oy: Float) {
        let fr = frame(srcW, srcH)
        if showAll { return (fr.0, fr.1, 0, 0) }
        if w > 0, h > 0 { return (w, h, ox, oy) }
        let ar = ratio(srcW, srcH) ?? (fr.0 / fr.1)
        if angle == 0 && aspect == "orig" { return (fr.0, fr.1, 0, 0) }
        let r = largest(srcW, srcH, ratio: ar, cx: 0, cy: 0)
        return (r.w, r.h, 0, 0)
    }

    /// Cambia el giro/volteo/proporción: el recorte manual se descarta y vuelve a ser automático.
    mutating func resetCrop() { w = 0; h = 0; ox = 0; oy = 0 }
}
