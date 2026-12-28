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
    var map: [SIMD4<Float>] = []                     // el cielo de alrededor por casillas (`NA` direcciones × `ND` distancias): su color medio y cuántos puntos tiene
    var lit: (Float, Float, Float) = (0, 0, 1)       // de dónde sale su luz: el centro de lo iluminado (en radios) y el radio de un disco igual de grande (llena: 0, 0 y 1)

    /// Lado largo de la copia en la que se busca, y de la copia en la que se mide al tocarla.
    static let side = 768, tapSide = 2048
    /// Por dónde empieza el control al poner un filtro de VSCO.
    static let start: Float = 8
    /// Lo más oscuro de la luna nunca llega al cielo (el mismo número que LUNA_FLOOR en Develop.metal).
    private static let floor: Float = 0.08
    /// El mapa del cielo de alrededor: 24 direcciones y 38 distancias, cada cuarto de radio desde 1,15.
    private static let NA = 24, ND = 38, D0: Float = 1.15, DP: Float = 0.25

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

    /// Lo último, para las dos maneras de encontrarla: su tamaño de verdad, hasta dónde llega su luz y cómo es el cielo de alrededor.
    private static func withGlow(_ m: Moon, _ px: UnsafeBufferPointer<UInt8>, _ y: [Float], _ w: Int, _ h: Int) -> Moon {
        var o = halo(refine(m, px, y, w, h), px, y, w, h)
        o.map = around(o, px, w, h)
        o.lit = litPart(o, y, w, h)
        return o
    }

    private static func mean(_ px: UnsafeBufferPointer<UInt8>, _ ids: [Int]) -> (Float, Float, Float) {
        var s: (Float, Float, Float) = (0, 0, 0)
        for p in ids { s.0 += Float(px[p * 4]) / 255; s.1 += Float(px[p * 4 + 1]) / 255; s.2 += Float(px[p * 4 + 2]) / 255 }
        let k = Float(ids.count)
        return (s.0 / k, s.1 / k, s.2 / k)
    }

    /// Con mucho resplandor, la mancha clara es más grande que la luna: si más adentro hay un borde mucho más marcado, la luna es esa.
    private static func refine(_ m: Moon, _ px: UnsafeBufferPointer<UInt8>, _ y: [Float], _ w: Int, _ h: Int) -> Moon {
        let long = Float(max(w, h)), r = m.r * long, x0 = m.x * Float(w) - 0.5, y0 = m.y * Float(h) - 0.5
        let de = max(0.06 * r, 1), step = max(0.02 * r, 0.25)
        if w < 3 || h < 3 { return m }
        let dirs: [(Float, Float)] = (0..<36).map { k in (cos(Float(k) * Float.pi / 18), sin(Float(k) * Float.pi / 18)) }
        func at(_ q: Float, _ cx: Float, _ cy: Float, _ d: (Float, Float)) -> Float {
            let a = min(max(cx + q * d.0, 0), Float(w) - 1.001), b = min(max(cy + q * d.1, 0), Float(h) - 1.001)
            let i = Int(a), j = Int(b), u = a - Float(i), v = b - Float(j), p = j * w + i
            let top = y[p] * (1 - u) + y[p + 1] * u, bottom = y[p + w] * (1 - u) + y[p + w + 1] * u
            return top * (1 - v) + bottom * v
        }
        func fall(_ q: Float, _ cx: Float, _ cy: Float, _ d: (Float, Float)) -> Float { at(q - de, cx, cy, d) - at(q + de, cx, cy, d) }
        // el escalón más marcado entre dos distancias: cuánto baja el brillo (en la dirección del medio) y dónde
        func sharpest(_ a: Float, _ b: Float, _ cx: Float, _ cy: Float) -> (Float, Float) {
            var best: (Float, Float) = (-.greatestFiniteMagnitude, 0)
            for i in 0...max(0, Int((b - a) / step)) {
                let q = a + step * Float(i), c = quantile(dirs.map { fall(q, cx, cy, $0) }.sorted(), 0.5)
                if c > best.0 { best = (c, q) }
            }
            return best
        }
        func near(_ cx: Float, _ cy: Float, _ reach: Float, _ body: (Int, Float) -> Void) {
            for b in Int(max(cy - reach, 0))...max(Int(max(cy - reach, 0)), min(Int(max(cy + reach, 0)) + 1, h - 1)) {
                for a in Int(max(cx - reach, 0))...max(Int(max(cx - reach, 0)), min(Int(max(cx + reach, 0)) + 1, w - 1)) {
                    let dx = Float(a) - cx, dy = Float(b) - cy
                    body(b * w + a, (dx * dx + dy * dy).squareRoot())
                }
            }
        }
        // la mancha puede estar descentrada (más resplandor o nubes por un lado): el centro sale de lo más claro, si es redondo
        var disc: [Int] = []
        near(x0, y0, r) { p, d in if d < r { disc.append(p) } }
        if disc.isEmpty { return m }
        let t = quantile(disc.map { y[$0] }.sorted(), 0.98) - 0.05
        var n = 0.0, sx = 0.0, sy = 0.0, sq = 0.0
        for p in disc where y[p] > t {
            let a = Double(p % w) - Double(x0), b = Double(p / w) - Double(y0)
            n += 1; sx += a; sy += b; sq += a * a + b * b
        }
        let mx = sx / max(n, 1), my = sy / max(n, 1), rc = (n / Double.pi).squareRoot(), spread = max(2 * (sq / max(n, 1) - mx * mx - my * my), 0).squareRoot()
        let round = n > 0 && spread < 1.12 * rc && rc > 0.25 * Double(r)
        let cx = round ? x0 + Float(mx) : x0, cy = round ? y0 + Float(my) : y0
        let (e, q) = sharpest(0.3 * r, 0.88 * r, cx, cy)
        if e < 0.05 || e < 1.5 * sharpest(0.9 * r, 1.12 * r, x0, y0).0 { return m }
        var ex: [Float] = [], ey: [Float] = []
        for d in dirs {
            var best: (Float, Float) = (-.greatestFiniteMagnitude, 0)
            for i in -8...8 {
                let v = Float(i) / 8 * 0.22 * q, c = fall(q + v, cx, cy, d)
                if c > best.0 { best = (c, q + v) }
            }
            if best.0 > 0.5 * e { ex.append(cx + best.1 * d.0); ey.append(cy + best.1 * d.1) }
        }
        guard ex.count >= 12, let c = circle(ex, ey) else { return m }
        let r1 = c.r - 0.5, off = ((c.x - x0) * (c.x - x0) + (c.y - y0) * (c.y - y0)).squareRoot()
        if abs(r1 - q) > 0.25 * q || off > 0.8 * r || r1 < 2 { return m }
        var inner: [Int] = [], ringIds: [Int] = []
        near(c.x, c.y, 1.9 * r1 + 3) { p, d in
            if d < max(r1 - 1, 0.75 * r1) { inner.append(p) } else if d > 1.25 * r1 + 1 && d < 1.9 * r1 + 2 { ringIds.append(p) }
        }
        if inner.count < 5 || ringIds.count < 8 { return m }
        let v = inner.map { y[$0] }.sorted(), ring = quantile(ringIds.map { y[$0] }.sorted(), 0.8)
        func lum(_ q: Float) -> Float { max(quantile(v, q), ring + 0.02) }
        let col = y.withUnsafeBufferPointer { tint(px, $0, inner, lum(0.5)) }
        return Moon(x: (c.x + 0.5) / Float(w), y: (c.y + 0.5) / Float(h), r: r1 / long, ring: ring, p2: lum(0.02), p10: lum(0.1), p50: lum(0.5), p90: lum(0.9),
                    col: col, sky: mean(px, ringIds))
    }

    /// El color medio del cielo en cada casilla de alrededor, y cuántos puntos tiene.
    private static func around(_ m: Moon, _ px: UnsafeBufferPointer<UInt8>, _ w: Int, _ h: Int) -> [SIMD4<Float>] {
        let r = m.r * Float(max(w, h)), x = m.x * Float(w) - 0.5, y = m.y * Float(h) - 0.5, reach = (D0 + Float(ND) * DP) * r
        var s = [SIMD4<Double>](repeating: .zero, count: NA * ND)
        let b0 = Int(max(y - reach, 0)), b1 = min(Int(max(y + reach, 0)) + 1, h - 1), a0 = Int(max(x - reach, 0)), a1 = min(Int(max(x + reach, 0)) + 1, w - 1)
        guard b1 >= b0, a1 >= a0 else { return [] }
        for b in b0...b1 { for a in a0...a1 {
            let dx = Float(a) - x, dy = Float(b) - y, d = (dx * dx + dy * dy).squareRoot() / r
            if d < D0 { continue }
            let j = Int((d - D0) / DP)
            if j >= ND { continue }
            let g = Int(((atan2(dy, dx) / (2 * Float.pi) + 0.5) * Float(NA)).rounded(.down)) % NA, p = (b * w + a) * 4
            s[j * NA + g] += SIMD4(Double(Float(px[p]) / 255), Double(Float(px[p + 1]) / 255), Double(Float(px[p + 2]) / 255), 1)
        } }
        return s.map { q in let n = max(q.w, 1); return SIMD4(Float(q.x / n), Float(q.y / n), Float(q.z / n), Float(q.w)) }
    }

    /// La parte iluminada: de ahí sale la luz de una luna creciente.
    private static func litPart(_ m: Moon, _ lum: [Float], _ w: Int, _ h: Int) -> (Float, Float, Float) {
        let r = m.r * Float(max(w, h)), x = m.x * Float(w) - 0.5, y = m.y * Float(h) - 0.5, t = 0.5 * (m.ring + m.p50)
        let b0 = Int(max(y - r, 0)), b1 = min(Int(max(y + r, 0)) + 1, h - 1), a0 = Int(max(x - r, 0)), a1 = min(Int(max(x + r, 0)) + 1, w - 1)
        guard b1 >= b0, a1 >= a0 else { return (0, 0, 1) }
        var n = 0.0, k = 0.0, sx = 0.0, sy = 0.0
        for b in b0...b1 { for a in a0...a1 {
            let dx = (Float(a) - x) / r, dy = (Float(b) - y) / r
            if (dx * dx + dy * dy).squareRoot() < 0.97 {
                n += 1
                if lum[b * w + a] > t { k += 1; sx += Double(dx); sy += Double(dy) }
            }
        } }
        let q = k / max(n, 1)
        return q > 0.8 || k < 5 ? (0, 0, 1) : (Float(sx / k), Float(sy / k), Float(q.squareRoot()))
    }

    /// Una luna quemada lleva luz alrededor: hasta dónde llega y cómo es el cielo de detrás.
    private static func halo(_ m: Moon, _ px: UnsafeBufferPointer<UInt8>, _ y: [Float], _ w: Int, _ h: Int) -> Moon {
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

    // MARK: el cielo de detrás y la luz de alrededor

    /// De sRGB a luz lineal.
    private static func lin(_ v: Double) -> Double { v <= 0.04045 ? max(v, 0) / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
    private static func luma(_ c: [Double]) -> Double { 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2] }

    /// Resuelve un sistema de ecuaciones con varias columnas a la derecha (Gauss, con el pivote más grande).
    private static func solve(_ m: [[Double]], _ v: [[Double]]) -> [[Double]] {
        var a = m, b = v
        let n = a.count, k = b[0].count
        func safe(_ q: Double) -> Double { abs(q) < 1e-15 ? 1e-15 : q }
        for i in 0..<n {
            var p = i
            for j in i..<n where abs(a[j][i]) >= abs(a[p][i]) { p = j }
            a.swapAt(i, p); b.swapAt(i, p)
            let q = safe(a[i][i])
            for j in 0..<n where j != i {
                let f = a[j][i] / q
                for c in i..<n { a[j][c] -= f * a[i][c] }
                for c in 0..<k { b[j][c] -= f * b[i][c] }
            }
        }
        for i in 0..<n { let q = safe(a[i][i]); for c in 0..<k { b[i][c] /= q } }
        return b
    }

    /// La casilla `g` a la distancia `d`: su sitio, en radios; y las cinco formas con las que se dibuja el cielo.
    private static func shapes(_ g: Int, _ d: Double) -> [Double] {
        let a = ((Double(g) + 0.5) / Double(NA) - 0.5) * 2 * Double.pi, x = d * cos(a), y = d * sin(a)
        return [1, x, y, x * x - y * y, 2 * x * y]
    }

    /// Hasta dónde se corrige, en radios. El control «Tamaño» va de -6 (solo la luna) a 6 (casi el doble); a 0, lo que mide la app. Con
    /// resplandor, por debajo de 0 lo que baja es cuánto se quita: si se acortara la zona saldría un cerco.
    func zone(_ size: Float) -> Float {
        let z = 1.35 + 1.6 * halo, f = size > 0 ? max(1.8 * z, 3) : halo > 0 ? z : 1.2
        return min(z * pow(f / z, min(abs(size), 6) / 6), 8)
    }

    /// Lo que enseña el círculo al mover «Tamaño»: hasta dónde llega, en radios (a -6, el borde de la luna).
    func ringSize(_ size: Float) -> Float { size < 0 ? 1.05 + (zone(0) - 1.05) * (1 + max(size, -6) / 6) : zone(size) }

    /// El cielo que habría sin la luna: los números que mejor siguen al que hay en el borde de la zona, sin contar lo oscuro que asome (ramas, tejados).
    private func background(_ zone: Float) -> [[Double]] {
        let z = Double(max(zone, 1.2)), none = [Double](repeating: 0, count: 3)
        var c: [[Double]] = [[Double(sky.0), Double(sky.1), Double(sky.2)], none, none, none, none]
        guard map.count >= Self.NA * Self.ND else { return c }
        var v: [(f: [Double], c: [Double], n: Double)] = []
        for j in 0..<Self.ND {
            let d = Double(Self.D0) + Double(Self.DP) * (Double(j) + 0.5)
            if abs(d - z) > max(0.13 * z, 0.25) { continue }
            for g in 0..<Self.NA {
                let q = map[j * Self.NA + g]
                if q.w > 0 { v.append((Self.shapes(g, d / z), [Double(q.x), Double(q.y), Double(q.z)], Double(q.w))) }
            }
        }
        if v.count < 5 { return c }
        let total = v.reduce(0) { $0 + $1.n }, y = v.map { Self.luma($0.c) }, sorted = y.sorted()
        let m = sorted[min(Int(0.6 * Double(sorted.count)), sorted.count - 1)]
        var e = y.map { $0 - m }
        for _ in 0..<6 {
            var a = [[Double]](repeating: [Double](repeating: 0, count: 5), count: 5), b = [[Double]](repeating: none, count: 5), s = 0.0
            for (i, q) in v.enumerated() {
                let t = e[i] / (e[i] < 0 ? 0.04 : 0.12), p = q.n / total / (1 + t * t)
                s += p
                for k in 0..<5 {
                    for n in 0..<5 { a[k][n] += p * q.f[k] * q.f[n] }
                    for n in 0..<3 { b[k][n] += p * q.f[k] * q.c[n] }
                }
            }
            for (k, l) in [0, 0.01, 0.01, 0.04, 0.04].enumerated() { a[k][k] += l * s }
            c = Self.solve(a, b)
            let l = c.map { Self.luma($0) }
            for (i, q) in v.enumerated() {
                var now = 0.0
                for k in 0..<5 { now += q.f[k] * l[k] }
                e[i] = y[i] - now
            }
        }
        for (k, q) in [1, z, z, z * z, z * z].enumerated() { for n in 0..<3 { c[k][n] /= q } }
        return c
    }

    /// Su color en luz lineal, y su brillo.
    private var tone: (c: [Double], l: Double) {
        let c = [col.0, col.1, col.2].map { Self.lin(Double(min($0, 1))) }
        return (c, max(Self.luma(c), 1e-9))
    }

    /// La luz que suelta la luna alrededor (lineal, lo que pasa del cielo de detrás): cuánta según se aleja, exp(g0 + g1·x + g2·x²) con x = d - 1,15,
    /// y de qué color.
    private func shed(_ zone: Float, _ c: [[Double]]) -> [Float] {
        let nothing = [Float](repeating: 0, count: 6)
        guard zone >= 1.6, map.count >= Self.NA * Self.ND else { return nothing }
        var v: [(x: Double, y: Double, p: Double)] = [], hue = [0.0, 0.0, 0.0], all: [Double] = []
        func quant(_ l: [Double], _ q: Double) -> Double {
            let s = l.sorted(), p = q * Double(s.count - 1), i = Int(p)
            return s[i] + (s[min(i + 1, s.count - 1)] - s[i]) * (p - Double(i))
        }
        for j in 0..<Self.ND {
            let d = Double(Self.D0) + Double(Self.DP) * (Double(j) + 0.5)
            if d > Double(zone) { break }
            var e: [(y: Double, c: [Double])] = []
            for g in 0..<Self.NA {
                let q = map[j * Self.NA + g]
                if q.w <= 0 { continue }
                let b = Self.shapes(g, d), own = [Double(q.x), Double(q.y), Double(q.z)]
                var k = [0.0, 0.0, 0.0]
                for n in 0..<3 {
                    var s = 0.0
                    for i in 0..<5 { s += b[i] * c[i][n] }
                    k[n] = Self.lin(own[n]) - Self.lin(min(max(s, 0), 1))
                }
                e.append((Self.luma(k), k))
            }
            if e.count < 5 { continue }
            let q = quant(e.map { $0.y }, 0.45), m = quant(e.map { abs($0.y - q) }, 0.5) + 1e-6, some = e.filter { abs($0.y - q) <= m }
            for n in 0..<3 { hue[n] += max(some.reduce(0) { $0 + $1.c[n] } / Double(some.count), 0) * max(q, 0) }
            all.append(q)
            if q > 2e-4 { v.append((d - Double(Self.D0), log(q), q)) }
        }
        let l = Self.luma(hue)
        if halo <= 0 && all.count > 1 && all[0] > 2e-4 && all[1] < 0.45 * all[0] { v.removeFirst() }      // (si no tenía resplandor y cae de golpe, es el filo de una luna pequeña)
        if v.count < (halo > 0 ? 2 : 3) || l < 1e-9 { return nothing }
        let n = v.reduce(0) { $0 + $1.p }, mx = v.reduce(0) { $0 + $1.p * $1.x } / n, my = v.reduce(0) { $0 + $1.p * $1.y } / n
        let sxx = v.reduce(0) { $0 + $1.p * ($1.x - mx) * ($1.x - mx) }, sxy = v.reduce(0) { $0 + $1.p * ($1.x - mx) * ($1.y - my) }
        let slope = min(sxy / max(sxx, 1e-9), 0)
        var g = [my - slope * mx, slope, 0]
        if v.count > 3 {
            var a = [[Double]](repeating: [0, 0, 0], count: 3), b = [[Double]](repeating: [0], count: 3)
            for q in v {
                let f = [1, q.x, q.x * q.x]
                for i in 0..<3 {
                    for k in 0..<3 { a[i][k] += q.p * f[i] * f[k] }
                    b[i][0] += q.p * f[i] * q.y
                }
            }
            a[2][2] += 1e-3 * n
            let r = Self.solve(a, b)
            if r[1][0] <= 0 && r[1][0] + 2 * r[2][0] * Double(zone - Self.D0) <= 0 { g = [r[0][0], r[1][0], r[2][0]] }      // (siempre menos luz cuanto más lejos)
        }
        let own = tone
        func mixed(_ k: Int) -> Float { Float((min(max(hue[k] / l, 0.6), 1.5) + min(max(own.c[k] / own.l, 0.6), 1.5)) / 2) }
        return [Float(g[0]), Float(g[1]), Float(g[2]), mixed(0), mixed(1), mixed(2)]
    }

    /// El control «Resplandor» (0 a 12): cuánta de su luz se quita, cuánta se añade y cómo de ancha. A 0 baja con la luna; hasta 6 vuelve la que
    /// tenía en la foto; de ahí a 12, más. Si no tenía, se añade desde el principio.
    private func shine(_ t: Float, _ sky: [Double], _ g: [Float], _ glow: Float) -> (out: Float, add: Float, wide: Float) {
        let v = Double(min(max(glow, 0), 12)), g1 = g[4] > 0 ? exp(Double(g[0]) - 0.15 * max(Double(g[1]), -1.2)) : 0
        let l = Self.lin(Double(min(t, 1))), c = Self.luma(sky.map { Self.lin(min(max($0, 0), 1)) })
        let room = max(0.75 * l - c, 0)          // (junto al borde, nunca más clara que la luna)
        let had = min(g1 / 0.15, 1), k = min(v / 6, 1, g1 > 0 ? room / g1 : 1), s = v / 12 * (1 - had) + max(v - 6, 0) / 6 * had
        // si no tenía, la que se añade cuenta también con lo clara que era antes de bajarla: si no, apenas se vería
        let fresh = max(0.75 * (l + 0.25 * max(Self.lin(Double(min(p50, 1))) - l, 0)) - c, 0), room2 = room + (fresh - room) * (1 - had)
        return (Float(1 - k), Float(pow(s, 1.3) * max(room2 - max(k, 0.12) * g1, 0.5 * room2)), Float(1 + s))
    }

    /// Cuántos números recibe el sombreador.
    static let count = 40

    /// Los números que recibe el sombreador con el control en `value` (0 a 12), su «Tamaño» en `size` (-6 a 6) y su «Resplandor» en `glow` (0 a 12).
    func numbers(_ f: Fit, value: Float, size: Float = 0, glow: Float = 0, table: [UInt8]?, mix: Float) -> [Float] {
        if value <= 0 && glow <= 0 { return [Float](repeating: 0, count: Self.count) }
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
        let z = zone(size), t = p50 + (f.t - p50) * u, c = background(z), g = shed(z, c), b = shine(t, c[0], g, glow), own = tone
        var o: [Float] = [x, y, r, t, 1 + (f.k - 1) * s, p50, p2, halo, min(1.5 * s, 1), z]
        for i in 0..<15 { o.append(Float(c[i / 3][i % 3])) }
        o += g
        o.append(b.out * (1 + min(max(size, -6), 0) / 6))
        o.append(b.add)
        o.append(b.wide * pow(1.8, min(max(size, -6), 6) / 6) * (0.4 + 0.6 * lit.2))
        for i in 0..<3 { o.append(Float(min(max(own.c[i] / own.l, 0.6), 1.5))) }
        o += [lit.0, lit.1, lit.2]
        return o
    }

    private static func reading<T>(_ table: [UInt8]?, _ body: (UnsafeBufferPointer<UInt8>?) -> T) -> T {
        guard let table, table.count >= 25 * 25 * 25 * 4 else { return body(nil) }
        return table.withUnsafeBufferPointer { body($0) }
    }
}
