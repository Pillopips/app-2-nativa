import Foundation

/// La luna de la foto. Para la tabla de un filtro es solo «algo muy claro», y muchos la aclaran hasta borrarle los mares. Aquí se encuentra
/// (un disco claro con relieve sobre cielo liso) o se mide donde se toca (también pequeña, creciente, quemada o de día), y se calcula dónde
/// hay que dejarla ANTES del filtro para que salga como dice el control «Luna»: a 0, sin tocar; a 12, apagada y con las manchas marcadas.
/// Lo aplica `develop` (Develop.metal, «LUNA»). La misma cuenta está en motor/src/luna.rs y en tools/procesador/luna.py: si cambia una, las tres.
struct Moon {
    var x: Float, y: Float, r: Float                 // centro (fracción de la foto) y radio (fracción del lado largo)
    var ring: Float                                  // brillo del cielo que la rodea
    var p2: Float, p10: Float, p50: Float, p90: Float      // brillo de la luna: de lo más oscuro a lo más claro
    var col: (Float, Float, Float)                   // su color, con brillo 1
    var sky: (Float, Float, Float)                   // el color del cielo
    var halo: Float = 0                              // hasta dónde llega su resplandor (en radios, de más)

    /// Lado largo de la copia en la que se busca, y de la copia en la que se mide al tocarla.
    static let side = 768, tapSide = 2048
    /// Por dónde empieza el control al poner un filtro de VSCO.
    static let start: Float = 8
    /// Lo más oscuro de la luna nunca llega al cielo (el mismo número que LUNA_FLOOR en Develop.metal).
    private static let floor: Float = 0.08

    private static func quantile(_ v: [Float], _ q: Float) -> Float {
        let p = q * Float(v.count - 1), i = Int(p)
        return v[i] + (v[min(i + 1, v.count - 1)] - v[i]) * (p - Float(i))
    }

    private static func light(_ px: UnsafeBufferPointer<UInt8>, _ n: Int) -> [Float] {
        var lum = [Float](repeating: 0, count: n)
        for i in 0..<n { lum[i] = 0.2126 * (Float(px[i * 4]) / 255) + 0.7152 * (Float(px[i * 4 + 1]) / 255) + 0.0722 * (Float(px[i * 4 + 2]) / 255) }
        return lum
    }

    // MARK: encontrarla sola

    /// Busca la luna en la foto reducida (RGBA de 8 bits). Se mira una vez por foto.
    static func find(rgba: [UInt8], width w: Int, height h: Int) -> Moon? {
        let n = w * h
        guard n > 0, rgba.count >= n * 4 else { return nil }
        let long = Float(max(w, h)), short = Float(min(w, h))
        return rgba.withUnsafeBufferPointer { px -> Moon? in
            var seen: [Moon] = []
            let lum = light(px, n)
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
            var best: Moon? = nil
            for m in seen where best == nil || m.r > best!.r { best = m }      // luna solo hay una
            return best.map { withGlow($0, px, lum, w, h) }
        }
    }

    /// En cuántas de 36 direcciones llena casi hasta el borde y no pasa de él (una luna, en casi todas; una cara o un letrero, no).
    private static func roundness(_ et: UnsafeMutableBufferPointer<Int32>, _ id: Int32, _ w: Int, _ h: Int, _ cx: Float, _ cy: Float, _ r: Float) -> Int {
        var n = 0
        for k in 0..<36 {
            let c = cos(Float(k) * Float.pi / 18), s = sin(Float(k) * Float.pi / 18)
            func inside(_ q: Float) -> Bool {
                let a = Int((cx + q * c + 0.5).rounded(.down)), b = Int((cy + q * s + 0.5).rounded(.down))
                return a >= 0 && a < w && b >= 0 && b < h && et[b * w + a] == id
            }
            if inside(0.85 * r) && !inside(1.15 * r + 1) { n += 1 }
        }
        return n
    }

    /// Mira el disco y el anillo de cielo que lo rodea: ¿clara, con relieve, sin quemar y sobre un cielo liso y más oscuro?
    private static func check(px: UnsafeBufferPointer<UInt8>, y: UnsafeBufferPointer<Float>, et: UnsafeMutableBufferPointer<Int32>, id: Int32,
                              w: Int, h: Int, cx: Float, cy: Float, r: Float) -> Moon? {
        let round = roundness(et, id, w, h, cx, cy, r)
        if round < 27 { return nil }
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
        // con más relieve es un letrero o un reloj; si no es bien redonda, una cara
        guard p50 >= 0.55, p90 >= 0.72, quantile(sky, 0.9) - quantile(sky, 0.1) <= 0.11, p10 - ring >= 0.10, p50 - ring >= 0.22,
              burnt <= 0.55, p90 - p10 >= 0.012, p90 - p10 <= (round >= 33 ? 0.45 : 0.35) else { return nil }
        let k = Float(sky.count)
        return Moon(x: (cx + 0.5) / Float(w), y: (cy + 0.5) / Float(h), r: r / Float(max(w, h)), ring: ring, p2: p2, p10: p10, p50: p50, p90: p90,
                    col: tint(px, y, ids, p50), sky: (ss.0 / k, ss.1 / k, ss.2 / k))
    }

    /// El color de la luna, con brillo 1: el de los puntos de brillo medio.
    private static func tint(_ px: UnsafeBufferPointer<UInt8>, _ y: UnsafeBufferPointer<Float>, _ ids: [Int], _ p50: Float) -> (Float, Float, Float) {
        var c: (Float, Float, Float) = (0, 0, 0)
        for p in ids where abs(y[p] - p50) <= 0.02 {
            c.0 += Float(px[p * 4]) / 255; c.1 += Float(px[p * 4 + 1]) / 255; c.2 += Float(px[p * 4 + 2]) / 255
        }
        let l = 0.2126 * c.0 + 0.7152 * c.1 + 0.0722 * c.2
        return l > 1e-4 ? (c.0 / l, c.1 / l, c.2 / l) : (1, 1, 1)
    }

    /// Una luna quemada lleva luz alrededor: hasta dónde llega y cómo es el cielo de detrás.
    private static func withGlow(_ m: Moon, _ px: UnsafeBufferPointer<UInt8>, _ y: [Float], _ w: Int, _ h: Int) -> Moon {
        let r = m.r * Float(max(w, h)), cx = m.x * Float(w) - 0.5, cy = m.y * Float(h) - 0.5, reach = 5.2 * r + 4
        let a0 = max(0, Int(cx - reach)), a1 = min(w - 1, Int(cx + reach) + 1), b0 = max(0, Int(cy - reach)), b1 = min(h - 1, Int(cy + reach) + 1)
        guard a1 >= a0, b1 >= b0 else { return m }
        func band(_ lo: Float, _ hi: Float) -> [Int] {
            var out: [Int] = []
            for b in b0...b1 { for a in a0...a1 {
                let dx = Float(a) - cx, dy = Float(b) - cy, d = (dx * dx + dy * dy).squareRoot()
                if d > lo && d < hi { out.append(b * w + a) }
            } }
            return out
        }
        func mid(_ j: Int) -> Float? {
            let i = 1.25 * r + 1 + 0.4 * r * Float(j)
            var v = band(i, i + 0.4 * r + 1).map { y[$0] }
            if v.count <= 8 { return nil }
            v.sort()
            return quantile(v, 0.5)
        }
        var j = 0
        guard var now = mid(0) else { return m }
        while j < 8, let n = mid(j + 1), now - n >= 0.015 { now = n; j += 1 }
        if j == 0 { return m }
        let off = 0.4 * r * Float(j), ids = band(1.25 * r + 1 + off, 1.9 * r + 2 + off)
        if ids.count <= 8 { return m }
        var out = m, ss: (Float, Float, Float) = (0, 0, 0)
        for p in ids { ss.0 += Float(px[p * 4]) / 255; ss.1 += Float(px[p * 4 + 1]) / 255; ss.2 += Float(px[p * 4 + 2]) / 255 }
        let k = Float(ids.count)
        out.halo = 0.4 * Float(j)
        out.ring = min(quantile(ids.map { y[$0] }.sorted(), 0.8), m.ring)
        out.sky = (ss.0 / k, ss.1 / k, ss.2 / k)
        return out
    }

    // MARK: medirla donde se toca

    /// La luna que hay donde se toca (`tx`, `ty`: fracción de la foto), en la foto reducida a `tapSide`. En cualquier fase.
    static func at(rgba: [UInt8], width w: Int, height h: Int, tx: Float, ty: Float) -> Moon? {
        let n = w * h
        guard n > 0, rgba.count >= n * 4 else { return nil }
        let long = Float(max(w, h)), px0 = tx * Float(w), py0 = ty * Float(h)
        return rgba.withUnsafeBufferPointer { px -> Moon? in
            let lum = light(px, n)
            var best: Moon?
            lum.withUnsafeBufferPointer { y in
                // tres ventanas: lunas pequeñas, medianas y grandes; se queda con la más grande que salga
                for size in [Float(0.07), 0.18, 0.45] {
                    if let m = window(px, y, w, h, px0, py0, size * long, long), m.r > 1.02 * (best?.r ?? 0) { best = m }
                }
            }
            return best.map { withGlow($0, px, lum, w, h) }
        }
    }

    private static func window(_ px: UnsafeBufferPointer<UInt8>, _ y: UnsafeBufferPointer<Float>, _ w: Int, _ h: Int,
                               _ tx: Float, _ ty: Float, _ half: Float, _ long: Float) -> Moon? {
        let a0 = max(0, Int(tx - half)), a1 = min(w - 1, Int(tx + half)), b0 = max(0, Int(ty - half)), b1 = min(h - 1, Int(ty + half))
        guard a1 > a0, b1 > b0 else { return nil }
        var all: [Float] = []
        all.reserveCapacity((a1 - a0 + 1) * (b1 - b0 + 1))
        var seed = -1, peak: Float = -1
        for b in b0...b1 { for a in a0...a1 {
            let v = y[b * w + a]
            all.append(v)
            let dx = Float(a) + 0.5 - tx, dy = Float(b) + 0.5 - ty
            if v > peak, (dx * dx + dy * dy).squareRoot() < 0.04 * long { peak = v; seed = b * w + a }      // lo más claro junto al dedo
        } }
        all.sort()
        let sky = quantile(all, 0.5)
        guard seed >= 0, peak - sky >= 0.06 else { return nil }
        for f in [Float(0.25), 0.35, 0.45, 0.55, 0.65, 0.75] {
            let t = sky + f * (peak - sky)
            if y[seed] <= t { continue }
            // la mancha que toca el dedo
            var on = [Bool](repeating: false, count: w * h)
            var stack = [seed], ids: [Int] = []
            on[seed] = true
            var x0 = w, x1 = 0, y0 = h, y1 = 0
            while let p = stack.popLast() {
                let a = p % w, b = p / w
                ids.append(p)
                x0 = min(x0, a); x1 = max(x1, a); y0 = min(y0, b); y1 = max(y1, b)
                if a > a0, !on[p - 1], y[p - 1] > t { on[p - 1] = true; stack.append(p - 1) }
                if a < a1, !on[p + 1], y[p + 1] > t { on[p + 1] = true; stack.append(p + 1) }
                if b > b0, !on[p - w], y[p - w] > t { on[p - w] = true; stack.append(p - w) }
                if b < b1, !on[p + w], y[p + w] > t { on[p + w] = true; stack.append(p + w) }
            }
            if ids.count < 12 || (x0 == a0 && a0 > 0) || (y0 == b0 && b0 > 0) || (x1 == a1 && a1 < w - 1) || (y1 == b1 && b1 < h - 1) { continue }      // se sale de la ventana
            var ex: [Float] = [], ey: [Float] = []
            for p in ids.sorted() {
                let a = p % w, b = p / w
                if a == a0 || a == a1 || b == b0 || b == b1 || !on[p - 1] || !on[p + 1] || !on[p - w] || !on[p + w] { ex.append(Float(a)); ey.append(Float(b)) }
            }
            guard let c = circle(ex, ey), c.r >= 2, c.r <= 0.35 * long else { continue }
            let cx = c.x, cy = c.y, r = c.r, tol = max(0.07 * r, 1)
            var arc = [Bool](repeating: false, count: 36), out = 0
            for i in ex.indices {
                let dx = ex[i] - cx, dy = ey[i] - cy, d = (dx * dx + dy * dy).squareRoot()
                if abs(d - r + 0.5) <= tol { arc[(Int(((atan2(dy, dx) / (2 * Float.pi) + 0.5) * 36).rounded(.down)) + 36) % 36] = true }
                if d > r + tol { out += 1 }
            }
            // una luna, en cualquier fase, tiene al menos medio borde redondo
            if arc.filter({ $0 }).count < 14 || Float(ids.count) < 0.05 * Float.pi * r * r || Float(out) > 0.04 * Float(ex.count) { continue }
            let ra = 1.25 * r + 1, rb = 1.9 * r + 2
            var ringV: [Float] = [], ss: (Float, Float, Float) = (0, 0, 0)
            for b in max(0, Int(cy - rb))...max(0, min(h - 1, Int(cy + rb) + 1)) { for a in max(0, Int(cx - rb))...max(0, min(w - 1, Int(cx + rb) + 1)) {
                let dx = Float(a) - cx, dy = Float(b) - cy, d = (dx * dx + dy * dy).squareRoot(), p = b * w + a
                if d > ra && d < rb { ringV.append(y[p]); ss.0 += Float(px[p * 4]) / 255; ss.1 += Float(px[p * 4 + 1]) / 255; ss.2 += Float(px[p * 4 + 2]) / 255 }
            } }
            let inner = ids.filter { p in
                let dx = Float(p % w) - cx, dy = Float(p / w) - cy
                return (dx * dx + dy * dy).squareRoot() < max(r - 1, 0.75 * r)
            }
            if inner.count < 5 || ringV.count < 8 { continue }
            let v = inner.map { y[$0] }.sorted()
            ringV.sort()
            let ring = quantile(ringV, 0.8), k = Float(ringV.count)
            func at(_ q: Float) -> Float { max(quantile(v, q), ring + 0.02) }
            if at(0.5) - ring < 0.05 { continue }
            return Moon(x: (cx + 0.5) / Float(w), y: (cy + 0.5) / Float(h), r: r / long, ring: ring, p2: at(0.02), p10: at(0.1), p50: at(0.5), p90: at(0.9),
                        col: tint(px, y, inner, at(0.5)), sky: (ss.0 / k, ss.1 / k, ss.2 / k))
        }
        return nil
    }

    /// El círculo del borde de fuera: los dos puntos más separados (los cuernos) y el más alejado de su línea; luego se afina.
    private static func circle(_ x: [Float], _ y: [Float]) -> (x: Float, y: Float, r: Float)? {
        let n = x.count
        guard n >= 6 else { return nil }
        func farthest(_ a: Float, _ b: Float) -> Int {
            var k = 0, best: Float = -1
            for i in 0..<n { let d = (x[i] - a) * (x[i] - a) + (y[i] - b) * (y[i] - b); if d > best { best = d; k = i } }
            return k
        }
        var i = farthest(x.reduce(0, +) / Float(n), y.reduce(0, +) / Float(n)), j = i
        for _ in 0..<4 { j = i; i = farthest(x[i], y[i]) }
        let ax = x[i], ay = y[i], bx = x[j], by = y[j]
        var k = 0, far: Float = -1
        for q in 0..<n { let d = abs((bx - ax) * (y[q] - ay) - (by - ay) * (x[q] - ax)); if d > far { far = d; k = q } }
        let cx = x[k], cy = y[k], det = 2 * (ax * (by - cy) + bx * (cy - ay) + cx * (ay - by))
        if abs(det) < 1e-6 { return nil }
        // (respecto al primer punto: con números grandes se perderían decimales)
        let px = bx - ax, py = by - ay, qx = cx - ax, qy = cy - ay, p2 = px * px + py * py, q2 = qx * qx + qy * qy, e = 2 * (px * qy - py * qx)
        if abs(e) < 1e-6 { return nil }
        let ux = (qy * p2 - py * q2) / e, uy = (px * q2 - qx * p2) / e
        var u = ax + ux, v = ay + uy, r = (ux * ux + uy * uy).squareRoot()
        for _ in 0..<4 {
            var X: [Float] = [], Y: [Float] = []
            for q in 0..<n {
                let dx = x[q] - u, dy = y[q] - v
                if abs((dx * dx + dy * dy).squareRoot() - r) <= max(0.07 * r, 1) { X.append(dx); Y.append(dy) }
            }
            if X.count < 6 { break }
            let m = Float(X.count), mx = X.reduce(0, +) / m, my = Y.reduce(0, +) / m
            var mz: Float = 0
            for q in X.indices { mz += X[q] * X[q] + Y[q] * Y[q] }
            mz /= m
            var sxx: Float = 0, syy: Float = 0, sxy: Float = 0, sxz: Float = 0, syz: Float = 0
            for q in X.indices {
                let dx = X[q] - mx, dy = Y[q] - my, dz = X[q] * X[q] + Y[q] * Y[q] - mz
                sxx += dx * dx; syy += dy * dy; sxy += dx * dy; sxz += dx * dz; syz += dy * dz
            }
            let d = sxx * syy - sxy * sxy
            if d <= 1e-6 * sxx * syy { break }
            let a = (sxz * syy - syz * sxy) / (2 * d), b = (syz * sxx - sxz * sxy) / (2 * d)
            r = max(a * a + b * b + mz - 2 * (a * mx + b * my), 0).squareRoot()
            u += a; v += b
        }
        return (u, v, r + 0.5)
    }

    // MARK: dejarla en su sitio

    /// Brillo que da la tabla del filtro (25×25×25, RGBA de 8 bits), a su intensidad, a un color. Sin tabla, el suyo.
    private static func out(_ t: UnsafeBufferPointer<UInt8>?, _ mix: Float, _ r: Float, _ g: Float, _ b: Float) -> Float {
        let c = (min(max(r, 0), 1), min(max(g, 0), 1), min(max(b, 0), 1)), own = 0.2126 * c.0 + 0.7152 * c.1 + 0.0722 * c.2
        guard let t else { return own }
        let q = (c.0 * 24, c.1 * 24, c.2 * 24)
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
        return own + (o - own) * mix
    }

    /// El control a 12 con un filtro: brillo y contraste que hay que darle antes de la tabla, y el brillo que sale sin tocarla y así.
    struct Fit { var t: Float, k: Float, from: Float, to: Float }

    func fit(table: [UInt8]?, mix: Float) -> Fit {
        Self.reading(table) { tb in
            func at(_ v: Float) -> Float { let q = min(v, 1); return Self.out(tb, mix, col.0 * q, col.1 * q, col.2 * q) }
            let y5 = p50, n5 = Self.out(tb, mix, col.0 * y5, col.1 * y5, col.2 * y5), sk = Self.out(tb, mix, sky.0, sky.1, sky.2)
            // nunca tan apagada que se confunda con el cielo; las manchas, hasta el doble de marcadas mientras quepan entre el cielo y la luna
            let goal = min(n5, max(0.38, sk + 0.38 * max(n5 - sk, 0)))
            let rel = min(2.2 * (p90 - p10), 2.2 * max(goal - sk, 0), 0.75 * goal), bottom = ring + Self.floor * (p2 - ring)
            var best: (e: Float, f: Fit) = (.greatestFiniteMagnitude, Fit(t: y5, k: 1, from: n5, to: n5))
            for j in 0..<36 {
                let k = 0.7 + 0.1 * Float(j)
                let q2 = pow(p2 / y5, k), q1 = pow(p10 / y5, k), q9 = pow(p90 / y5, k)
                for i in 0..<76 {
                    let t = y5 - 0.01 * Float(i)
                    if t <= ring + 0.1 * (y5 - ring) { break }
                    let l0 = t * q2, low = max(l0, bottom)
                    let a = at(max(t * q1, low)), b = at(max(t, low)), d = at(max(t * q9, low)) - a
                    let e = 3 * abs(b - goal) + 2 * abs(d - rel) + 2 * max(bottom - l0, 0) + 0.004 * abs(k - 1)
                    if e < best.e { best = (e, Fit(t: t, k: k, from: n5, to: b)) }
                }
            }
            return best.f
        }
    }

    /// Los doce números que recibe el sombreador con el control en `value` (0 a 12).
    func numbers(_ f: Fit, value: Float, table: [UInt8]?, mix: Float) -> [Float] {
        let s = min(max(value, 0) / 12, 1), goal = f.from + (f.to - f.from) * s
        let u: Float = Self.reading(table) { tb in
            // el brillo de la luna baja a paso constante con el control, dé lo que dé la tabla
            var u0: Float = 0, u1: Float = 1
            for _ in 0..<16 {
                let u = (u0 + u1) / 2, v = p50 + (f.t - p50) * u
                if Self.out(tb, mix, col.0 * v, col.1 * v, col.2 * v) > goal { u0 = u } else { u1 = u }
            }
            return (u0 + u1) / 2
        }
        let l = max(0.2126 * sky.0 + 0.7152 * sky.1 + 0.0722 * sky.2, 1e-3)
        return [x, y, r, p50 + (f.t - p50) * u, 1 + (f.k - 1) * s, p50, p2, ring, halo, min(1.5 * s, 1), min(sky.0 / l, 3), min(sky.2 / l, 3)]
    }

    private static func reading<T>(_ table: [UInt8]?, _ body: (UnsafeBufferPointer<UInt8>?) -> T) -> T {
        guard let table, table.count >= 25 * 25 * 25 * 4 else { return body(nil) }
        return table.withUnsafeBufferPointer { body($0) }
    }
}
