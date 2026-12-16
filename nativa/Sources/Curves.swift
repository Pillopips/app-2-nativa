import Foundation

typealias CurvePoints = [[Float]]

/// Curvas maestra + R, G, B como puntos (x, y) de 0 a 1. JSON neutro.
struct CurveSet: Codable, Equatable {
    static let identity: CurvePoints = [[0, 0], [1, 1]]
    var m: CurvePoints = CurveSet.identity
    var r: CurvePoints = CurveSet.identity
    var g: CurvePoints = CurveSet.identity
    var b: CurvePoints = CurveSet.identity

    static func isId(_ p: CurvePoints) -> Bool {
        p.count == 2 && abs(p[0][1]) < 1e-4 && abs(p[1][1] - 1) < 1e-4
    }
    var isIdentity: Bool { CurveSet.isId(m) && CurveSet.isId(r) && CurveSet.isId(g) && CurveSet.isId(b) }

    subscript(ch: Int) -> CurvePoints {
        get { [m, r, g, b][ch] }
        set { switch ch { case 0: m = newValue; case 1: r = newValue; case 2: g = newValue; default: b = newValue } }
    }

    /// Spline monótona (Fritsch-Carlson), igual que el editor web.
    static func evaluator(_ pts: CurvePoints) -> (Float) -> Float {
        let p = pts.sorted { $0[0] < $1[0] }
        let n = p.count
        guard n >= 2 else { return { $0 } }
        let xs = p.map { $0[0] }, ys = p.map { $0[1] }
        var d = [Float](repeating: 0, count: n - 1), m = [Float](repeating: 0, count: n)
        for i in 0..<(n - 1) { d[i] = (ys[i + 1] - ys[i]) / max(1e-6, xs[i + 1] - xs[i]) }
        m[0] = d[0]; m[n - 1] = d[n - 2]
        if n > 2 { for i in 1..<(n - 1) { m[i] = d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2 } }
        for i in 0..<(n - 1) {
            if abs(d[i]) < 1e-9 { m[i] = 0; m[i + 1] = 0; continue }
            let a = m[i] / d[i], b = m[i + 1] / d[i], q = a * a + b * b
            if q > 9 { let t = 3 / q.squareRoot(); m[i] = t * a * d[i]; m[i + 1] = t * b * d[i] }
        }
        return { x in
            if x <= xs[0] { return ys[0] }
            if x >= xs[n - 1] { return ys[n - 1] }
            var i = 0
            while x > xs[i + 1] { i += 1 }
            let h = xs[i + 1] - xs[i], t = (x - xs[i]) / h, t2 = t * t, t3 = t2 * t
            return (2 * t3 - 3 * t2 + 1) * ys[i] + (t3 - 2 * t2 + t) * h * m[i] + (-2 * t3 + 3 * t2) * ys[i + 1] + (t3 - t2) * h * m[i + 1]
        }
    }

    /// Tabla final: 3 canales × 256 entradas (la maestra ya compuesta con R, G, B).
    func table() -> [Float] {
        let em = CurveSet.evaluator(m), ec = [CurveSet.evaluator(r), CurveSet.evaluator(g), CurveSet.evaluator(b)]
        var out = [Float](repeating: 0, count: 768)
        func cl(_ v: Float) -> Float { min(1, max(0, v)) }
        for ch in 0..<3 { for i in 0..<256 { out[ch * 256 + i] = cl(ec[ch](cl(em(Float(i) / 255)))) } }
        return out
    }
}
