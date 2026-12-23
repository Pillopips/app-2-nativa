import Foundation

/// La luna de la foto. Para la tabla de un filtro es solo «algo muy claro», y muchos la aclaran hasta borrarle los mares. Aquí se encuentra
/// (un disco claro con relieve sobre cielo liso) y se calcula dónde hay que dejarla ANTES del filtro para que ese filtro no la queme.
/// Lo aplica `develop` (Develop.metal, «LUNA»). La misma cuenta está en motor/src/luna.rs y en tools/procesador/luna.py: si cambia una, las tres.
struct Moon {
    var x: Float, y: Float, r: Float                 // centro (fracción de la foto) y radio (fracción del lado largo)
    var ring: Float                                  // brillo del cielo que la rodea
    var p2: Float, p10: Float, p50: Float, p90: Float      // brillo de la luna: de lo más oscuro a lo más claro
    var col: (Float, Float, Float)                   // su color, con brillo 1
    var sky: (Float, Float, Float)                   // el color del cielo

    /// Lado largo de la copia en la que se busca.
    static let side = 768

    private static func quantile(_ v: [Float], _ q: Float) -> Float {
        let p = q * Float(v.count - 1), i = Int(p)
        return v[i] + (v[min(i + 1, v.count - 1)] - v[i]) * (p - Float(i))
    }

    /// Busca la luna en la foto reducida (RGBA de 8 bits). Se mira una vez por foto.
    static func find(rgba: [UInt8], width w: Int, height h: Int) -> Moon? {
        let n = w * h
        guard n > 0, rgba.count >= n * 4 else { return nil }
        let long = Float(max(w, h)), short = Float(min(w, h))
        var seen: [Moon] = []
        rgba.withUnsafeBufferPointer { px in
            var lum = [Float](repeating: 0, count: n)
            for i in 0..<n { lum[i] = 0.2126 * (Float(px[i * 4]) / 255) + 0.7152 * (Float(px[i * 4 + 1]) / 255) + 0.0722 * (Float(px[i * 4 + 2]) / 255) }
            var label = [Int32](repeating: 0, count: n)
            var stack: [Int] = []
            var next: Int32 = 0
            lum.withUnsafeBufferPointer { y in
                label.withUnsafeMutableBufferPointer { et in
                    for i in 0..<20 {
                        let t = 0.92 - 0.04 * Float(i)
                        let first = next
                        for s in 0..<n where y[s] > t && et[s] <= first {
                            // una mancha: todo lo que pasa del umbral y se toca
                            next += 1
                            et[s] = next
                            stack.append(s)
                            var x0 = w, x1 = 0, y0 = h, y1 = 0, area = 0
                            while let p = stack.popLast() {
                                let a = p % w, b = p / w
                                area += 1
                                x0 = min(x0, a); x1 = max(x1, a); y0 = min(y0, b); y1 = max(y1, b)
                                if a > 0, y[p - 1] > t, et[p - 1] <= first { et[p - 1] = next; stack.append(p - 1) }
                                if a + 1 < w, y[p + 1] > t, et[p + 1] <= first { et[p + 1] = next; stack.append(p + 1) }
                                if b > 0, y[p - w] > t, et[p - w] <= first { et[p - w] = next; stack.append(p - w) }
                                if b + 1 < h, y[p + w] > t, et[p + w] <= first { et[p + w] = next; stack.append(p + w) }
                            }
                            // ¿es redonda y de un tamaño razonable?
                            let bw = Float(x1 - x0 + 1), bh = Float(y1 - y0 + 1), r = max(bw, bh) / 2
                            let fill = Float(area) / (Float.pi / 4 * bw * bh)
                            if area < 50 || Float(area) > 0.30 * Float(n) || 2 * r > 0.70 * short || r < 0.0075 * long { continue }
                            if min(bw, bh) < 0.78 * 2 * r || fill <= 0.86 || fill >= 1.12 { continue }
                            if let m = check(px: px, y: y, et: et, id: next, w: w, h: h, cx: Float(x0) + bw / 2 - 0.5, cy: Float(y0) + bh / 2 - 0.5, r: r) {
                                let near = seen.firstIndex { o in
                                    let dx = (o.x - m.x) * Float(w), dy = (o.y - m.y) * Float(h)
                                    return (dx * dx + dy * dy).squareRoot() < max(o.r, m.r) * long
                                }
                                // se queda con el disco entero: el umbral más bajo con el que sigue siendo redondo
                                if let k = near { if m.r < 1.6 * seen[k].r { seen[k] = m } } else { seen.append(m) }
                            }
                        }
                    }
                }
            }
        }
        var best: Moon? = nil
        for m in seen where best == nil || m.r > best!.r { best = m }      // luna solo hay una
        return best
    }

    /// Mira el disco y el anillo de cielo que lo rodea: ¿clara, con relieve, sin quemar y sobre un cielo liso y más oscuro?
    private static func check(px: UnsafeBufferPointer<UInt8>, y: UnsafeBufferPointer<Float>, et: UnsafeMutableBufferPointer<Int32>, id: Int32,
                              w: Int, h: Int, cx: Float, cy: Float, r: Float) -> Moon? {
        let ra = 1.25 * r + 1, rb = 1.9 * r + 2
        var sky: [Float] = [], disc: [Float] = [], ids: [Int] = []
        var ss: (Float, Float, Float) = (0, 0, 0)
        for b in max(0, Int((cy - rb).rounded(.down)))...min(h - 1, Int((cy + rb).rounded(.up))) {
            for a in max(0, Int((cx - rb).rounded(.down)))...min(w - 1, Int((cx + rb).rounded(.up))) {
                let dx = Float(a) - cx, dy = Float(b) - cy, d = (dx * dx + dy * dy).squareRoot(), p = b * w + a
                if d > ra && d < rb {
                    sky.append(y[p])
                    ss.0 += Float(px[p * 4]) / 255; ss.1 += Float(px[p * 4 + 1]) / 255; ss.2 += Float(px[p * 4 + 2]) / 255
                } else if d < r - 1 && et[p] == id { disc.append(y[p]); ids.append(p) }
            }
        }
        if disc.count < 9 || Float(sky.count) < 0.62 * Float.pi * (rb * rb - ra * ra) { return nil }
        sky.sort(); disc.sort()
        let ring = quantile(sky, 0.8), p2 = quantile(disc, 0.02), p10 = quantile(disc, 0.1), p50 = quantile(disc, 0.5), p90 = quantile(disc, 0.9)
        let burnt = Float(disc.filter { $0 > 0.97 }.count) / Float(disc.count)
        guard p50 >= 0.55, p90 >= 0.72, quantile(sky, 0.9) - quantile(sky, 0.1) <= 0.11, p10 - ring >= 0.10, p50 - ring >= 0.22,
              burnt <= 0.55, p90 - p10 >= 0.012, p90 - p10 <= 0.45 else { return nil }
        var c: (Float, Float, Float) = (0, 0, 0)
        for p in ids where abs(y[p] - p50) <= 0.02 {
            c.0 += Float(px[p * 4]) / 255; c.1 += Float(px[p * 4 + 1]) / 255; c.2 += Float(px[p * 4 + 2]) / 255
        }
        let l = max(0.2126 * c.0 + 0.7152 * c.1 + 0.0722 * c.2, 1e-4), k = Float(sky.count)
        return Moon(x: (cx + 0.5) / Float(w), y: (cy + 0.5) / Float(h), r: r / Float(max(w, h)), ring: ring, p2: p2, p10: p10, p50: p50, p90: p90,
                    col: (c.0 / l, c.1 / l, c.2 / l), sky: (ss.0 / k, ss.1 / k, ss.2 / k))
    }

    /// Brillo que da la tabla del filtro (25×25×25, RGBA de 8 bits) a un color.
    private static func out(_ t: UnsafeBufferPointer<UInt8>, _ r: Float, _ g: Float, _ b: Float) -> Float {
        let q = (min(max(r, 0), 1) * 24, min(max(g, 0), 1) * 24, min(max(b, 0), 1) * 24)
        let i = (min(Int(q.0), 23), min(Int(q.1), 23), min(Int(q.2), 23))
        let f = (q.0 - Float(i.0), q.1 - Float(i.1), q.2 - Float(i.2))
        var o: Float = 0
        for n in 0..<8 {
            let dr = n & 1, dg = (n >> 1) & 1, db = (n >> 2) & 1
            let p = (dr == 1 ? f.0 : 1 - f.0) * (dg == 1 ? f.1 : 1 - f.1) * (db == 1 ? f.2 : 1 - f.2)
            if p <= 0 { continue }
            let k = (((i.2 + db) * 25 + i.1 + dg) * 25 + i.0 + dr) * 4
            o += p * (0.2126 * Float(t[k]) + 0.7152 * Float(t[k + 1]) + 0.0722 * Float(t[k + 2])) / 255
        }
        return o
    }

    /// Los ocho números que recibe el sombreador: dónde está, cómo dejarla con esta tabla (brillo medio y contraste) y cómo es.
    func fit(table: [UInt8]) -> [Float] {
        guard table.count >= 25 * 25 * 25 * 4 else { return [Float](repeating: 0, count: 8) }
        return table.withUnsafeBufferPointer { tb -> [Float] in
            let y5 = p50, c = col
            func at(_ v: Float) -> Float { Moon.out(tb, c.0 * v, c.1 * v, c.2 * v) }
            let n5 = at(y5), sk = Moon.out(tb, sky.0, sky.1, sky.2)
            // ni más clara que en la foto ni tan apagada que se confunda con el cielo
            let least = max(min(y5, n5) - 0.08, sk + 0.72 * min(n5 - sk, y5 - ring)), most = max(y5 + 0.02, least)
            let bottom = ring + 0.25 * (p2 - ring), rel = p90 - p10
            var best: (e: Float, t: Float, k: Float) = (.greatestFiniteMagnitude, y5, 1)
            for j in 0..<23 {
                let k = 0.7 + 0.05 * Float(j)
                let q2 = pow(p2 / y5, k), q1 = pow(p10 / y5, k), q9 = pow(p90 / y5, k)
                for i in 0..<73 {
                    let t = y5 - 0.005 * Float(i), l0 = t * q2, low = max(l0, bottom)
                    let a = at(max(t * q1, low)), b = at(max(t, low)), d = at(max(t * q9, low)) - a
                    var e = 3 * max(b - most, 0) + 4 * max(least - b, 0)
                    e += 4 * max(0.95 * rel - d, 0) + 2 * max(d - 1.15 * rel, 0)
                    e += 10 * max(bottom - l0, 0) + 0.10 * (y5 - t) + 0.02 * abs(k - 1)
                    if e < best.e { best = (e, t, k) }
                }
            }
            return [x, y, r, best.t, best.k, y5, p2, ring]
        }
    }
}
