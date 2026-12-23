import Foundation

/// Busca el cielo (o el fondo liso) de una foto pequeña, sea del color que sea: la zona lisa unida al borde de arriba. Lo usa
/// Impreso 70. Devuelve el color del cielo en cada zona y hasta dónde puede llegar; el recorte fino, píxel a píxel, lo hace
/// `impSky` en StyleFX.metal. Réplica de `sky2` en tools/looks/imp2.py.
enum SkyFinder {
    struct Sky {
        var loc: [Float]        // w × h × 4: color del cielo en esa zona (Lab) y cielo seguro (0…1)
        var reach: [Float]      // w × h: hasta dónde puede llegar el cielo
        var horizon: Float      // 0…1 desde arriba
        var moon: [Float]       // w × h × 4: dónde hay luna, sol o estrellas (0…1) y cuánto destacan del cielo (L)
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

    // MARK: luna, sol y estrellas

    /// Lunas (o soles) grandes: círculos con casi todo el borde bajando de claro a oscuro hacia fuera. Centro, radio y claridad de alrededor.
    private static func discs(_ L0: [Float], _ sky: [Float], _ pm: [Float], _ w: Int, _ h: Int, _ yh: Int) -> [(x: Float, y: Float, r: Float, out: Float)] {
        let S = blur(L0, w, h, 0.8), r0 = max(5, Int(0.028 * Float(w))), r1 = Int(0.24 * Float(w))
        guard r1 > r0, h > 4, w > 4 else { return [] }
        // cada punto de un borde vota por los centros que podría tener: los que quedan hacia su lado claro
        var vote = [Float](repeating: 0, count: w * h)
        for y in 1..<max(2, min(h - 1, yh + 1)) { for x in 1..<(w - 1) {
            let i = y * w + x
            guard sky[i] > 0.5, pm[i] < 0.5 else { continue }
            let gx = (S[i + 1] - S[i - 1]) / 2, gy = (S[i + w] - S[i - w]) / 2, g = (gx * gx + gy * gy).squareRoot()
            guard g > 1.2 else { continue }
            for r in r0...r1 {
                let cx = Int((Float(x) + gx / g * Float(r)).rounded()), cy = Int((Float(y) + gy / g * Float(r)).rounded())
                if cx >= 0, cx < w, cy >= 0, cy < h { vote[cy * w + cx] += 1 / Float(r) }
            }
        } }
        vote = blur(vote, w, h, 1.5)
        func at(_ x: Float, _ y: Float) -> Int? {
            let a = Int(x.rounded()), b = Int(y.rounded())
            return a >= 0 && a < w && b >= 0 && b < h ? b * w + a : nil
        }
        let turn = (0..<48).map { (cos(Float($0) * .pi / 24), sin(Float($0) * .pi / 24)) }
        var found: [(x: Float, y: Float, r: Float, out: Float)] = []
        for _ in 0..<6 {
            guard let top = vote.indices.max(by: { vote[$0] < vote[$1] }), vote[top] > 0 else { break }
            let px = top % w, py = top / w
            // el centro y el radio en los que más trozos del borde bajan de claro a oscuro hacia fuera
            var best: (hit: Float, x: Float, y: Float, r: Float) = (0, 0, 0, 0)
            for dy in -3...3 { for dx in -3...3 { for r in r0...r1 {
                let cx = Float(px + dx), cy = Float(py + dy), R = Float(r)
                var hit = 0, ok = 0
                for (c, s) in turn {
                    guard let a = at(cx + (R - 1.5) * c, cy + (R - 1.5) * s), let b = at(cx + (R + 1.5) * c, cy + (R + 1.5) * s), sky[b] > 0.5, pm[b] < 0.5 else { continue }
                    ok += 1
                    if S[a] - S[b] > 3 { hit += 1 }
                }
                if ok >= 30, Float(hit) / Float(ok) > best.hit { best = (Float(hit) / Float(ok), cx, cy, R) }
            } } }
            for y in max(0, py - 8)...min(h - 1, py + 8) { for x in max(0, px - 8)...min(w - 1, px + 8) { vote[y * w + x] = 0 } }
            let small = best.r < 0.06 * Float(w)          // en pequeño, un trozo de nube también puede parecer redondo
            guard best.hit > (small ? 0.9 : 0.75), !found.contains(where: { ($0.x - best.x) * ($0.x - best.x) + ($0.y - best.y) * ($0.y - best.y) < $0.r * $0.r }) else { continue }
            var inside: [Float] = [], outside: [Float] = []
            let R = best.r
            for y in max(0, Int(best.y - R - 6))...min(h - 1, Int(best.y + R + 6)) { for x in max(0, Int(best.x - R - 6))...min(w - 1, Int(best.x + R + 6)) {
                let d = ((Float(x) - best.x) * (Float(x) - best.x) + (Float(y) - best.y) * (Float(y) - best.y)).squareRoot()
                if d < R - 1 { inside.append(L0[y * w + x]) } else if d > R + 2, d < R + 6 { outside.append(L0[y * w + x]) }
            } }
            inside.sort(); outside.sort()
            guard !outside.isEmpty, !inside.isEmpty else { continue }
            let out = outside[outside.count / 2]
            // el borde de una luna es un escalón; el resplandor del sol baja poco a poco y no se recorta en redondo
            let step = turn.compactMap { (c, s) -> Float? in
                guard let a = at(best.x + (R - 1.5) * c, best.y + (R - 1.5) * s), let b = at(best.x + (R + 1.5) * c, best.y + (R + 1.5) * s) else { return nil }
                return S[a] - S[b]
            }.sorted()
            guard step[step.count / 2] > 0.4 * (inside[inside.count / 2] - out) else { continue }
            if inside[inside.count / 2] - out > (small ? 15 : 8), inside[inside.count / 4] > out - (small ? 0 : 3) { found.append((best.x, best.y, R, out)) }
        }
        return found
    }

    /// Lunas pequeñas, también las de día (apenas más claras que el cielo): un círculo liso, más claro que todo lo que lo rodea y de borde nítido.
    private static func dots(_ L0: [Float], _ m: [Float], _ pm: [Float], _ w: Int, _ h: Int, _ yh: Int) -> [(x: Int, y: Int, r: Float, out: Float, up: Float)] {
        let a = blur(L0, w, h, 1.2), b = blur(L0, w, h, 0.025 * Float(w))
        let top = max(8, Int(0.035 * Float(w)))
        var found: [(x: Int, y: Int, r: Float, out: Float, up: Float)] = []
        // lo que rodea a cada punto, en ocho direcciones
        var around: [(dx: Int, dy: Int, d: Float, k: Int)] = []
        for dy in -(top + 4)...(top + 4) { for dx in -(top + 4)...(top + 4) {
            let d = Float(dx * dx + dy * dy).squareRoot()
            let t: Float = (atan2(Float(dy), Float(dx)) + Float.pi) / (2 * Float.pi)
            around.append((dx, dy, d, min(7, Int(t * 8))))
        } }
        for y in 2..<max(3, min(h - 2, yh)) { for x in 2..<(w - 2) {
            let i = y * w + x
            guard a[i] - b[i] > 1.5, pm[i] < 0.5, a[i] >= a[i - 1], a[i] >= a[i + 1], a[i] >= a[i - w], a[i] >= a[i + w] else { continue }
            var best: (r: Float, out: Float, up: Float, score: Float) = (0, 0, 0, 0)
            var r: Float = 1.5
            while r <= Float(top) {
                var into: Float = 0, ni: Float = 0, sum = [Float](repeating: 0, count: 8), cnt = sum, edge = sum, ne = sum, all: Float = 0, sq: Float = 0, sky: Float = 0
                for p in around where p.d <= r + 3.5 {
                    let xx = x + p.dx, yy = y + p.dy
                    guard xx >= 0, xx < w, yy >= 0, yy < h else { continue }
                    let q = yy * w + xx, v = L0[q]
                    if p.d <= max(1, r - 0.7) { into += v; ni += 1 }
                    if p.d > r + 1.3 { sum[p.k] += v; cnt[p.k] += 1; all += v; sq += v * v; sky += m[q] > 0.5 ? 1 : 0 }
                    if p.d > r + 0.3, p.d <= r + 1.6 { edge[p.k] += v; ne[p.k] += 1 }
                }
                let n = cnt.reduce(0, +)
                if ni > 0, cnt.allSatisfy({ $0 > 0 }), sky > 0.8 * n {
                    into /= ni
                    let out = all / n, dev = max(0, sq / n - out * out).squareRoot(), up = into - out
                    var worst: Float = 1000, left = [Float](repeating: 0, count: 8)
                    for k in 0..<8 {
                        worst = min(worst, into - sum[k] / cnt[k])                 // también es más claro que lo de su lado más claro
                        if ne[k] > 0 { left[k] = (edge[k] / ne[k] - out) / max(up, 0.001) }        // cuánto queda ya fuera del borde
                    }
                    left.sort()
                    let soft = left[5]
                    if up > 4, worst > 0.7 * up, dev < 0.22 * up, soft < 0.55, up * (1 - soft) > best.score { best = (r, out, up, up * (1 - soft)) }
                }
                r += 0.5
            }
            guard best.score > 0 else { continue }
            var repeated = false
            for f in found {
                let dx = f.x - x, dy = f.y - y, near = f.r + 2
                if Float(dx * dx + dy * dy) < near * near { repeated = true }
            }
            if !repeated { found.append((x, y, best.r, best.out, best.up)) }
        } }
        return found.sorted { $0.up * $0.r > $1.up * $1.r }.prefix(12).map { $0 }
    }

    /// Lo claro, compacto y de borde nítido rodeado de cielo: no es cielo, y el cielo pintado no debe taparlo. Va de lo más claro a lo
    /// menos, para no tomar por luna su resplandor; las nubes no cuentan (bordes blandos y forma irregular). Devuelve la zona (0/1) y el
    /// cielo de alrededor, que en la foto queda mordido por el resplandor.
    private static func moons(_ L0: [Float], _ Lw: [Float], _ m: [Float], _ pm: [Float], _ w: Int, _ h: Int, _ yh: Int) -> (ob: [Float], around: [Float]) {
        let n = w * h
        var ob = [Float](repeating: 0, count: n), around = ob, grad = ob
        let near = dilate(m, w, h, max(2, Int(0.055 * Float(w)))), sky2 = dilate(m, w, h, 2)
        for y in 0..<h { for x in 0..<w {
            let x0 = max(0, x - 1), x1 = min(w - 1, x + 1), a = max(0, y - 1) * w, b = y * w, c = min(h - 1, y + 1) * w
            let gx = L0[a + x1] - L0[a + x0] + 2 * (L0[b + x1] - L0[b + x0]) + L0[c + x1] - L0[c + x0]
            let gy = L0[c + x0] - L0[a + x0] + 2 * (L0[c + x] - L0[a + x]) + L0[c + x1] - L0[a + x1]
            grad[b + x] = (gx * gx + gy * gy).squareRoot() / 8
        } }
        func pct(_ v: [Float], _ q: Float) -> Float { let s = v.sorted(); return s.isEmpty ? 0 : s[Int(q * Float(s.count - 1))] }
        var stamp = [Int32](repeating: 0, count: n), id: Int32 = 0       // 3k+1 dentro, 3k+2 pegado, 3k+3 a dos píxeles
        let steps: [Float] = [45, 30, 20, 13, 9]
        // Se apuntan primero y se decide al final: varios trozos claros sueltos en un cielo de día son claros de las nubes (o letreros),
        // no la luna, y entonces tampoco cuentan los círculos pequeños poco marcados.
        var wires = 0, small: [Int] = [], sun = false
        var finds: [(ob: [Int], around: [Int], day: Bool, weak: Bool, scrap: Bool)] = []
        func add(_ o: [Int], _ a: [Int], day: Bool = false, weak: Bool = false, scrap: Bool = false) {
            for i in o { ob[i] = 1 }
            finds.append((o, a, day, weak, scrap))
        }
        // las lunas grandes, por su borde redondo: así salen enteras aunque una nube apague un trozo o las cruce una rama o una veleta
        for c in discs(L0, sky2, pm, w, h, yh) {
            let rr = c.r * 1.3 + 2.5
            var o: [Int] = [], ar: [Int] = []
            for y in max(0, Int(c.y - rr))...min(h - 1, Int(c.y + rr) + 1) { for x in max(0, Int(c.x - rr))...min(w - 1, Int(c.x + rr) + 1) {
                let i = y * w + x, d = ((Float(x) - c.x) * (Float(x) - c.x) + (Float(y) - c.y) * (Float(y) - c.y)).squareRoot()
                guard d < rr, L0[i] > c.out - 6 else { continue }
                ar.append(i)
                if d < c.r + 0.3 { o.append(i) }
            } }
            add(o, ar, day: c.out > 50, weak: c.r < 0.06 * Float(w))
        }
        for c in dots(L0, m, pm, w, h, yh) where c.out > 50 || c.up > 18 {        // de noche la luna destaca mucho más
            let rr = Int(c.r * 1.3 + 3)
            var o: [Int] = [], ar: [Int] = []
            for y in max(0, c.y - rr)...min(h - 1, c.y + rr) { for x in max(0, c.x - rr)...min(w - 1, c.x + rr) {
                let d = Float((x - c.x) * (x - c.x) + (y - c.y) * (y - c.y)).squareRoot(), i = y * w + x
                guard d < Float(rr) else { continue }
                ar.append(i)
                if d < c.r + 0.8, L0[i] > c.out + 0.4 * c.up { o.append(i) }
            } }
            add(o, ar, day: c.out > 50, weak: c.up < 25)
        }
        // el sol: lo quemado, compacto y más claro que su resplandor (que no tiene borde: se funde solo con el cielo pintado)
        let hot = (0..<n).map { $0 < min(n, (yh + 1) * w) && near[$0] > 0.5 && pm[$0] < 0.5 && L0[$0] > 96 }
        let burnt = components(hot, w, h).filter { $0.count > 12 }
        sun = !burnt.isEmpty
        for c in burnt.sorted(by: { $0.count > $1.count }) where burnt.count < 4 && c.count * 33 < n {     // muchas manchas quemadas son nubes, no el sol
            var one = [Float](repeating: 0, count: n)
            for p in c { one[p] = 1 }
            let far = dilate(one, w, h, max(3, Int(0.03 * Float(w)))), close = dilate(one, w, h, max(2, Int(0.015 * Float(w))))
            let ring = (0..<n).filter { far[$0] > 0.5 && close[$0] < 0.5 }
            let xs = c.map { $0 % w }, ys = c.map { $0 / w }
            let bw = Float(xs.max()! - xs.min()! + 1), bh = Float(ys.max()! - ys.min()! + 1)
            guard !ring.isEmpty, pct(ring.map { L0[$0] }, 0.7) < 90, max(bw, bh) / min(bw, bh) < 2.2, Float(c.count) > 0.35 * bw * bh else { continue }
            add(c, (0..<n).filter { far[$0] > 0.5 && L0[$0] > 50 })
            break                                  // sol solo hay uno: el trozo más grande
        }
        for th in steps {
            let taken = dilate(ob, w, h, 1)
            var on = [Bool](repeating: false, count: n)
            for i in 0..<min(n, (yh + 1) * w) where near[i] > 0.5 && pm[i] < 0.5 && taken[i] < 0.5 {
                on[i] = L0[i] - Lw[i] > max(th, 0.15 * Lw[i])
            }
            for c in components(on, w, h) where c.count * 10 <= n {
                let ar = Float(c.count), inside = id + 1, touch = id + 2, ring2 = id + 3
                id += 3
                for p in c { stamp[p] = inside }
                func grow(_ from: [Int], _ mark: Int32) -> [Int] {
                    var out: [Int] = []
                    for p in from {
                        let x = p % w, y = p / w
                        for yy in max(0, y - 1)...min(h - 1, y + 1) { for xx in max(0, x - 1)...min(w - 1, x + 1) {
                            let q = yy * w + xx
                            if stamp[q] < inside { stamp[q] = mark; out.append(q) }
                        } }
                    }
                    return out
                }
                let beside = grow(c, touch), ring = grow(beside, ring2)
                guard !ring.isEmpty else { continue }
                // borde = lo pegado por fuera y la última fila por dentro
                var edge = beside
                for p in c {
                    let x = p % w, y = p / w
                    var rim = false
                    for yy in max(0, y - 1)...min(h - 1, y + 1) { for xx in max(0, x - 1)...min(w - 1, x + 1) where stamp[yy * w + xx] != inside { rim = true } }
                    if rim { edge.append(p) }
                }
                // forma: redonda (Q = 1), en cuarto (algo menos) o alargada
                var cx: Float = 0, cy: Float = 0
                for p in c { cx += Float(p % w); cy += Float(p / w) }
                cx /= ar; cy /= ar
                var sxx: Float = 0, syy: Float = 0, sxy: Float = 0, far2: Float = 0, lw: Float = 0
                for p in c {
                    let dx = Float(p % w) - cx, dy = Float(p / w) - cy
                    sxx += dx * dx; syy += dy * dy; sxy += dx * dy
                    far2 = max(far2, dx * dx + dy * dy)
                    lw += Lw[p]
                }
                let q = ar * ar / (2 * Float.pi * (sxx + syy + ar / 6))
                var asp: Float = 1
                if c.count > 2 {
                    let k = 1 / (ar - 1), a = sxx * k + 1 / 12, b = syy * k + 1 / 12, d = sxy * k
                    let half = (a + b) / 2, root = max(0, half * half - (a * b - d * d)).squareRoot()
                    asp = ((half + root) / max(half - root, 1e-4)).squareRoot()
                }
                let out = pct(ring.map { L0[$0] }, 0.5), d = pct(c.map { L0[$0] }, 0.8) - out
                let inSky = ring.reduce(Float(0)) { $0 + (sky2[$1] > 0.5 ? 1 : 0) } / Float(ring.count)
                let sharp = pct(edge.map { grad[$0] }, 0.6) / max(d, 1)
                guard inSky > 0.7, out > 0.55 * lw / ar else { continue }
                let big = ar > 0.006 * Float(n), tiny = c.count < 12
                let ok = big ? (q > 0.88 && d > 11 && sharp > 0.16)
                    : (tiny ? (asp < 2.6 && d > 14) : (q > 0.30 && asp < 3.2 && d > (out < 50 ? 24 : 15) && sharp > 0.20))
                guard ok else { continue }
                var line = false                          // un cable iluminado sigue por los dos lados
                if tiny {
                    func lit(_ dx: Float, _ dy: Float) -> Bool {
                        let x = Int((cx + dx).rounded()), y = Int((cy + dy).rounded())
                        return x >= 0 && x < w && y >= 0 && y < h && L0[y * w + x] - out > 0.35 * d
                    }
                    for t in 0..<16 where !line {
                        let a = Float(t) * Float.pi / 16, r = far2.squareRoot() + 3, c = cos(a), s = sin(a)
                        line = (lit(r * c, r * s) || lit(1.5 * r * c, 1.5 * r * s)) && (lit(-r * c, -r * s) || lit(-1.5 * r * c, -1.5 * r * s))
                    }
                }
                let rr = far2.squareRoot() * 1.25 + 2.5
                var halo: [Int] = []
                for y in max(0, Int(cy - rr))...min(h - 1, Int(cy + rr) + 1) { for x in max(0, Int(cx - rr))...min(w - 1, Int(cx + rr) + 1) {
                    let dx = Float(x) - cx, dy = Float(y) - cy, i = y * w + x
                    if dx * dx + dy * dy < rr * rr && L0[i] > 0.55 * Lw[i] { halo.append(i) }
                } }
                // un punto minúsculo en un cielo claro no es una estrella; lo descartado cuenta como trozo suelto
                let no = line || (tiny && out > 48 && d < 30)
                if line { wires += 1 }
                add(c, no ? [] : halo, day: out > 50, weak: no, scrap: !big)
                if tiny { small.append(finds.count - 1) }
            }
        }
        let cloudy = finds.reduce(0) { $0 + ($1.scrap && $1.day ? 1 : 0) } >= (sun ? 1 : 3)       // con el sol en la foto, basta uno
        ob = [Float](repeating: 0, count: n)
        if wires >= 5 { for i in small { finds[i].weak = true } }          // lo que queda suelto de un cable tampoco es una estrella
        for f in finds where !(f.scrap && f.weak) && !(cloudy && f.day && (f.scrap || f.weak)) {
            for i in f.ob { ob[i] = 1 }
            for i in f.around { around[i] = 1 }
        }
        return (ob, around)
    }

    /// ¿Comparten color el sujeto y el fondo? (0…1) Se mira por dentro del sujeto, lejos del borde. Si se parecen (una cara con la misma
    /// luz que la pared, una camiseta blanca y un cielo gris) no se puede separar por color lo que hay entre los pelos.
    static func shared(_ px: [Float], _ w: Int, _ h: Int, sky: Sky, subject: [Float]) -> Float {
        guard subject.count == w * h, sky.loc.count == 4 * w * h else { return 1 }
        let out = dilate(subject.map { $0 > 0.5 ? 0 : 1 }, w, h, max(2, Int(0.03 * Float(w))))
        var inside: Float = 0, same: Float = 0
        for i in 0..<(w * h) where out[i] < 0.5 {
            let c = StyleFX.lab(px[i * 4], px[i * 4 + 1], px[i * 4 + 2]), a = sky.loc[i * 4 + 1], b = sky.loc[i * 4 + 2]
            let v = sstep(10, 32, (a * a + b * b).squareRoot()), d = c.0 - sky.loc[i * 4]
            let dl = d / (d < 0 ? 5 + 15 * v : 5 + 9 * v)
            let dc = ((c.1 - a) * (c.1 - a) + (c.2 - b) * (c.2 - b)).squareRoot() / (4 + 13 * v)
            inside += 1
            if dl * dl + dc * dc < 1 { same += 1 }
        }
        return inside < 40 ? 1 : sstep(0.02, 0.038, same / inside)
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
        // 2b. el agua que refleja el cielo: si a una misma altura se corta el cielo en casi todas las columnas (la línea del mar o de la otra
        // orilla), lo de abajo no es cielo. Con ramas o postes el corte no es parejo y no pasa.
        var shore = h
        for y in 6..<max(7, h - 4) {
            var up = 0, cut = 0
            for x in 0..<w where m[(y - 4) * w + x] > 0.5 && m[(y - 5) * w + x] > 0.5 {
                up += 1
                if (-2...2).contains(where: { m[(y + $0) * w + x] < 0.5 || E[(y + $0) * w + x] > eT }) { cut += 1 }
            }
            guard up > w / 6, Float(cut) > 0.95 * Float(up) else { continue }
            let low = m[((y + 3) * w)...].reduce(0, +)
            if low > 0.004 * Float(n) {
                shore = min(h, y + 1)
                for i in (shore * w)..<n { m[i] = 0 }
            }
            break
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

        // 3c. la luna, el sol y las estrellas: su zona pasa a ser cielo (se pinta por debajo) y ellos se apartan, para ponerlos después
        let s1 = 0.045 * W, s2 = 0.18 * W
        let wm = blur((0..<n).map { L[$0] * m[$0] }, w, h, s2), wd = blur(m, w, h, s2)
        let (ob, around) = moons(lab0, (0..<n).map { wm[$0] / max(wd[$0], 1e-4) }, m, pm, w, h, yh)
        let grown = dilate(ob, w, h, 1), hasMoon = ob.contains { $0 > 0.5 }
        var clean = m                                      // cielo sin la luna ni su resplandor: de ahí sale el color del cielo
        if hasMoon { for i in 0..<n { m[i] = max(m[i], around[i]); clean[i] = m[i] * (1 - around[i]) * (1 - grown[i]) } }

        // 4. color del cielo en cada zona (cerca, y más lejos donde no hay cielo) y hasta dónde puede llegar
        func masked(_ v: [Float], _ s: Float) -> [Float] { blur((0..<n).map { v[$0] * clean[$0] }, w, h, s) }
        let d1 = blur(clean, w, h, s1), d2 = blur(clean, w, h, s2)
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
        var moon = [Float](repeating: 0, count: n * 4)
        if hasMoon {
            let soft = blur(around, w, h, 0.7), where1 = blur(grown, w, h, 0.8)
            for i in 0..<n {
                loc[i * 4 + 3] = max(loc[i * 4 + 3], soft[i])
                moon[i * 4] = min(1, 1.6 * where1[i])
                guard ob[i] > 0.5 else { continue }
                let x = i % w, y = i / w, d = lab0[i] - loc[i * 4]
                for yy in max(0, y - 4)...min(h - 1, y + 4) { for xx in max(0, x - 4)...min(w - 1, x + 4) {
                    let j = (yy * w + xx) * 4 + 1
                    moon[j] = max(moon[j], d)
                } }
            }
        }
        var reach = blur(dilate(m, w, h, max(1, Int(0.035 * W))), w, h, 0.01 * W)
        if limit < 1 {
            for y in 0..<h {
                let k = 1 - sstep(limit - 0.10, limit + 0.06, Float(y) / Float(h))
                if k < 1 { for x in 0..<w { reach[y * w + x] *= k } }
            }
        }
        for i in min(n, (shore + 1) * w)..<n { reach[i] = 0; loc[i * 4 + 3] = 0 }
        return Sky(loc: loc, reach: reach, horizon: (Float(yh) + 0.5) / Float(h), moon: moon)
    }
}
