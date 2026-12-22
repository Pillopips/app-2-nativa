import Foundation

/// Busca el cielo (o el fondo liso) de una foto pequeña, sea del color que sea: la zona lisa unida al borde de arriba. Lo usa
/// Impreso 70. Devuelve el color del cielo en cada zona y hasta dónde puede llegar; el recorte fino, píxel a píxel, lo hace
/// `impSky` en StyleFX.metal. Réplica de `sky2` en tools/looks/imp2.py.
enum SkyFinder {
    struct Sky {
        var loc: [Float]        // w × h × 4: color del cielo en esa zona (Lab) y cielo seguro (0…1)
        var reach: [Float]      // w × h: hasta dónde puede llegar el cielo
        var horizon: Float      // 0…1 desde arriba
    }

    private static func sstep(_ a: Float, _ b: Float, _ x: Float) -> Float {
        let t = min(1, max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
    }

    // MARK: desenfoques y máximos (borde repetido)

    /// Media móvil de radio r por filas (o columnas): cuesta lo mismo sea cual sea el radio.
    private static func box(_ a: [Float], _ w: Int, _ h: Int, _ r: Int, rows: Bool) -> [Float] {
        var o = a
        let n = rows ? w : h, m = rows ? h : w, st = rows ? 1 : w, ln = rows ? w : 1
        let inv = 1 / Float(2 * r + 1)
        a.withUnsafeBufferPointer { s in
            o.withUnsafeMutableBufferPointer { d in
                for j in 0..<m {
                    let b = j * ln
                    var acc: Float = 0
                    for i in -r...r { acc += s[b + min(n - 1, max(0, i)) * st] }
                    for i in 0..<n {
                        d[b + i * st] = acc * inv
                        acc += s[b + min(n - 1, i + r + 1) * st] - s[b + max(0, i - r) * st]
                    }
                }
            }
        }
        return o
    }

    /// Gaussiano: exacto si es pequeño; si es grande, tres medias móviles seguidas (casi igual y mucho más rápido).
    static func blur(_ a: [Float], _ w: Int, _ h: Int, _ sigma: Float) -> [Float] {
        guard sigma > 0.3 else { return a }
        if sigma > 2.5 {
            let r = max(1, Int(((4 * sigma * sigma + 1).squareRoot() / 2 - 0.5).rounded()))
            var o = a
            for _ in 0..<3 { o = box(o, w, h, r, rows: true); o = box(o, w, h, r, rows: false) }
            return o
        }
        let r = max(1, Int((sigma * 3).rounded(.up)))
        var k = [Float](repeating: 0, count: 2 * r + 1)
        for j in -r...r { k[j + r] = exp(-Float(j * j) / (2 * sigma * sigma)) }
        let ks = k.reduce(0, +); for j in 0..<k.count { k[j] /= ks }
        var t = a, o = a
        a.withUnsafeBufferPointer { s in
            t.withUnsafeMutableBufferPointer { d in
                for y in 0..<h { for x in 0..<w {
                    var v: Float = 0
                    for j in -r...r { v += k[j + r] * s[y * w + min(w - 1, max(0, x + j))] }
                    d[y * w + x] = v
                } }
            }
        }
        t.withUnsafeBufferPointer { s in
            o.withUnsafeMutableBufferPointer { d in
                for y in 0..<h { for x in 0..<w {
                    var v: Float = 0
                    for j in -r...r { v += k[j + r] * s[min(h - 1, max(0, y + j)) * w + x] }
                    d[y * w + x] = v
                } }
            }
        }
        return o
    }

    /// Ensancha una zona (0/1) r píxeles hacia cada lado.
    private static func dilate(_ a: [Float], _ w: Int, _ h: Int, _ r: Int) -> [Float] {
        let b = box(box(a.map { $0 > 0.5 ? 1 : 0 }, w, h, r, rows: true).map { $0 > 1e-4 ? 1 : 0 }, w, h, r, rows: false)
        return b.map { $0 > 1e-4 ? 1 : 0 }
    }

    /// Zonas conectadas (4 vecinos) de los píxeles marcados: lista de índices de cada una.
    private static func components(_ on: [Bool], _ w: Int, _ h: Int) -> [[Int]] {
        var seen = on.map { !$0 }, out: [[Int]] = []
        for i in 0..<on.count where !seen[i] {
            var q = [i], k = 0
            seen[i] = true
            while k < q.count {
                let p = q[k]; k += 1
                let x = p % w, y = p / w
                if x > 0, !seen[p - 1] { seen[p - 1] = true; q.append(p - 1) }
                if x < w - 1, !seen[p + 1] { seen[p + 1] = true; q.append(p + 1) }
                if y > 0, !seen[p - w] { seen[p - w] = true; q.append(p - w) }
                if y < h - 1, !seen[p + w] { seen[p + w] = true; q.append(p + w) }
            }
            out.append(q)
        }
        return out
    }

    // MARK: búsqueda

    /// `px` = foto pequeña en sRGB (RGBA 0…1); `subject` = máscara del sujeto al mismo tamaño (vacía si no hay).
    static func find(_ px: [Float], _ w: Int, _ h: Int, subject: [Float], indoor: Bool) -> Sky? {
        let n = w * h, W = Float(w)
        guard n > 64, h > 8 else { return nil }
        let pm = subject.count == n ? subject : [Float](repeating: 0, count: n)
        var lab0 = [Float](repeating: 0, count: n), A = lab0, B = lab0
        for i in 0..<n { let c = StyleFX.lab(px[i * 4], px[i * 4 + 1], px[i * 4 + 2]); lab0[i] = c.0; A[i] = c.1; B[i] = c.2 }
        let L = blur(lab0, w, h, 0.004 * W); A = blur(A, w, h, 0.004 * W); B = blur(B, w, h, 0.004 * W)
        // bordes (de color y brillo) y textura fina
        var E = [Float](repeating: 0, count: n)
        for y in 0..<h { for x in 0..<w {
            let i = y * w + x
            func g(_ j: Int) -> Float {
                let dl = L[i] - L[j], da = A[i] - A[j], db = B[i] - B[j]
                return (dl * dl + 0.36 * (da * da + db * db)).squareRoot()
            }
            E[i] = max(x > 0 ? g(i - 1) : 0, y > 0 ? g(i - w) : 0)
        } }
        let fine = blur(lab0, w, h, 0.006 * W)
        var tex = [Float](repeating: 0, count: n)
        for i in 0..<n { tex[i] = abs(lab0[i] - fine[i]) }
        tex = blur(tex, w, h, 0.012 * W)

        let top = max(2, Int(0.05 * Float(h)))
        let topS = L[0..<(top * w)].sorted(), allS = L.sorted()
        var Lt = topS[Int(0.75 * Float(topS.count - 1))]
        let med = allS[n / 2]
        var seeds = (0..<(top * w)).filter { tex[$0] < 2.2 && L[$0] > 0.62 * Lt && pm[$0] < 0.5 }
        // ramas, un tejado o una farola tapando el borde de arriba: se empieza por la zona lisa y clara más grande de la mitad de arriba
        var below = false
        if Lt < 0.35 * med || Float(seeds.count) < 0.35 * Float(top * w) {
            let hi = 45 * h / 100, up = L[0..<(hi * w)].sorted(), p80 = up[Int(0.8 * Float(up.count - 1))]
            let on = (0..<n).map { $0 < hi * w && tex[$0] < 3 && E[$0] < 5 && pm[$0] < 0.5 && L[$0] > max(0.72 * p80, 1.05 * med, 18) }
            if let c = components(on, w, h).max(by: { $0.count < $1.count }), Float(c.count) > 0.03 * Float(n), c.count > seeds.count {
                below = true
                seeds = c
                Lt = c.map { L[$0] }.reduce(0, +) / Float(c.count)
            }
        }
        guard Lt >= 0.35 * med else { return nil }
        let floorL = 0.5 * Lt
        // en lo oscuro los bordes también son más débiles: de noche hace falta menos para cortar (la pared negra y la mesa negra)
        let eT = min(6, max(1.3, 0.16 * Lt)), tT = min(3.2, max(0.8, 0.09 * Lt))

        // 1. desde el borde de arriba, por lo liso y sin caer a zonas mucho más oscuras
        var m = [Float](repeating: 0, count: n), ref = m
        var q: [Int] = []
        for i in seeds { m[i] = 1; ref[i] = L[i]; q.append(i) }
        guard below || Float(q.count) >= 0.12 * Float(top * w) else { return nil }
        var k = 0
        while k < q.count {
            let p = q[k]; k += 1
            let x = p % w, y = p / w, r = ref[p]
            func go(_ j: Int) {
                guard m[j] == 0, E[j] < eT, tex[j] < tT, L[j] > max(floorL, 0.72 * r), pm[j] < 0.5 else { return }
                m[j] = 1
                ref[j] = max(0.985 * r, min(L[j], 1.03 * r + 0.4))
                q.append(j)
            }
            if y < h - 1 { go(p + w) }
            if y > 0 { go(p - w) }
            if x < w - 1 { go(p + 1) }
            if x > 0 { go(p - 1) }
        }
        // solo es cielo si por encima también lo hay en buena parte
        var cum = [Float](repeating: 0, count: n)
        for x in 0..<w {
            var s: Float = 0
            var y0 = 0                                    // si se empezó por debajo de las ramas, se cuenta desde el primer cielo de la columna
            if below { while y0 < h - 1 && m[y0 * w + x] == 0 { y0 += 1 } }
            for y in y0..<h { let i = y * w + x; s += max(m[i], pm[i] > 0.5 ? 1 : 0); cum[i] = s / Float(y - y0 + 1) }
        }
        cum = blur(cum, w, h, 0.01 * W)
        for i in 0..<n { m[i] *= sstep(0.15, 0.35, cum[i]) }

        // 2. cielo partido por postes o ramas: zonas lisas del mismo color a un salto corto
        let cand = (0..<n).map { E[$0] < eT && tex[$0] < tT * 1.25 && pm[$0] < 0.5 && L[$0] > floorL }
        let jump = max(2, Int(0.055 * W))
        for _ in 0..<4 {
            let c2 = blur(m, w, h, 0.12 * W)
            func mean(_ v: [Float]) -> [Float] { blur((0..<n).map { v[$0] * m[$0] }, w, h, 0.12 * W) }
            let ml = mean(L), ma = mean(A), mb = mean(B)
            var dd = [Float](repeating: 0, count: n)
            for i in 0..<n {
                let c = max(c2[i], 1e-3), dl = L[i] - ml[i] / c, da = A[i] - ma[i] / c, db = B[i] - mb[i] / c
                dd[i] = (dl * dl + 0.5 * (da * da + db * db)).squareRoot()
            }
            let near = dilate(m, w, h, jump)
            var stack = (0..<n).filter { dd[$0] < 10 && cand[$0] && near[$0] > 0.5 && m[$0] < 0.5 }
            if stack.count < 3 { break }
            for i in stack { m[i] = 1 }
            var steps = Int(0.12 * W)
            while !stack.isEmpty && steps > 0 {
                steps -= 1
                var next: [Int] = []
                for p in stack {
                    let x = p % w, y = p / w
                    for j in [x > 0 ? p - 1 : -1, x < w - 1 ? p + 1 : -1, y > 0 ? p - w : -1, y < h - 1 ? p + w : -1]
                    where j >= 0 && m[j] < 0.5 && cand[j] && dd[j] < 15 { m[j] = 1; next.append(j) }
                }
                stack = next
            }
        }
        // 3. nubes y claros: zonas lisas por encima del horizonte, rodeadas de cielo o pegadas arriba
        func rows() -> [Float] { (0..<h).map { y in m[(y * w)..<((y + 1) * w)].reduce(0, +) / W } }
        func horizon(_ f: [Float]) -> (Float, Int) {
            let t = below ? (f.max() ?? 0) : f.prefix(max(2, h / 8)).reduce(0, +) / Float(max(2, h / 8))
            return (t, f.lastIndex { $0 > 0.3 * max(t, 0.05) } ?? 0)
        }
        let y0 = horizon(rows()).1
        for c in components(m.map { $0 < 0.5 }, w, h) where c.count > 8 {
            let bottom = c.map { $0 / w }.max() ?? h
            guard Float(bottom + 1) < 0.8 * Float(y0) else { continue }
            let k = 1 / Float(c.count)
            var sp: Float = 0, st: Float = 0, sl: Float = 0
            for i in c { sp += pm[i]; st += tex[i]; sl += L[i] }
            if sp * k < 0.2 && st * k < 2.2 && sl * k > 0.3 * Lt { for i in c { m[i] = 1 } }
        }
        // 3b. hasta dónde baja: si se ve dónde se apoya el sujeto (no lo corta el borde de abajo) y la foto es oscura o de interior, por ahí
        // hay suelo o mesa, no cielo: a oscuras no se distinguen por el borde
        var limit = Lt < 14 ? Float(0.62) : Float(1.2)
        let rowsS = (0..<h).filter { y in pm[(y * w)..<((y + 1) * w)].reduce(0) { $0 + ($1 > 0.5 ? 1 : 0) } > max(1, 0.015 * W) }
        if Lt < 35 || indoor, let a = rowsS.first, let b = rowsS.last, b < 95 * h / 100, b - a > h / 8 {
            limit = min(limit, (Float(a) + 0.55 * Float(b - a)) / Float(h))
        }
        if limit < 1 {
            for y in 0..<h {
                let k = 1 - sstep(limit - 0.10, limit + 0.06, Float(y) / Float(h))
                if k < 1 { for x in 0..<w { m[y * w + x] *= k } }
            }
        }
        let (t, yhI) = horizon(rows())
        let area = m.reduce(0, +) / Float(n)
        guard t >= 0.1, area > 0.03, !(area < 0.1 && Lt < 0.6 * med) else { return nil }
        let yh = max(yhI, Int(0.18 * Float(h)))

        // 4. color del cielo en cada zona (cerca, y más lejos donde no hay cielo) y hasta dónde puede llegar
        func masked(_ v: [Float], _ s: Float) -> [Float] { blur((0..<n).map { v[$0] * m[$0] }, w, h, s) }
        let s1 = 0.045 * W, s2 = 0.18 * W
        let d1 = blur(m, w, h, s1), d2 = blur(m, w, h, s2)
        let near1 = [masked(L, s1), masked(A, s1), masked(B, s1)], far = [masked(L, s2), masked(A, s2), masked(B, s2)]
        var loc = [Float](repeating: 0, count: n * 4)
        for i in 0..<n {
            let f = sstep(0.02, 0.12, d1[i])
            for c in 0..<3 { loc[i * 4 + c] = near1[c][i] / max(d1[i], 1e-4) * f + far[c][i] / max(d2[i], 1e-4) * (1 - f) }
        }
        for y in 0..<h { for x in 0..<w {          // cielo seguro: la zona, un píxel más estrecha
            var v: Float = 1
            for yy in max(0, y - 1)...min(h - 1, y + 1) { for xx in max(0, x - 1)...min(w - 1, x + 1) { v = min(v, m[yy * w + xx]) } }
            loc[(y * w + x) * 4 + 3] = v
        } }
        var reach = blur(dilate(m, w, h, max(1, Int(0.035 * W))), w, h, 0.01 * W)
        if limit < 1 {
            for y in 0..<h {
                let k = 1 - sstep(limit - 0.10, limit + 0.06, Float(y) / Float(h))
                if k < 1 { for x in 0..<w { reach[y * w + x] *= k } }
            }
        }
        return Sky(loc: loc, reach: reach, horizon: (Float(yh) + 0.5) / Float(h))
    }
}
