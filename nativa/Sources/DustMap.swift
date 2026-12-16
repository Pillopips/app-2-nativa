import Foundation

/// Polvo, pelos y arañazos: mapa RGBA8 generado con el mismo rasterizador que el editor web (makeDustData).
/// Canales: R = claros (nivel 1), G = claros (nivel 2), B = oscuros (nivel 1), A = oscuros (nivel 2).
/// Misma semilla, misma secuencia del generador y mismos bytes que la web (salvo diferencias de último bit en sin/cos/log/exp/pow/atan2 entre librerías matemáticas).
enum DustMap {
    /// Lado de la textura que usa la web.
    static let size: Int = 3072

    /// RGBA8, S×S×4 bytes, fila 0 = primera fila que escribe la web (y = 0). Mismos bytes que makeDustData(S, seed).
    static func make(size S: Int, seed: Int) -> [UInt8] {
        if S <= 0 { return [] }
        let count: Int = S * S * 4
        let out: [UInt8] = [UInt8](unsafeUninitializedCapacity: count) { buf, initializedCount in
            let base: UnsafeMutablePointer<UInt8> = buf.baseAddress!
            base.initialize(repeating: 0, count: count)
            var g: Gen = Gen(S: S, seedIn: seed, D: base)
            g.run()
            initializedCount = count
        }
        return out
    }

    // MARK: - Aritmética de JS

    /// Math.hypot de V8/JavaScriptCore: normaliza por el mayor y suma (Kahan; con dos términos la compensación es 0).
    fileprivate static func jsHypot(_ a: Double, _ b: Double) -> Double {
        if a.isNaN || b.isNaN { return Double.nan }
        let aa: Double = abs(a)
        let ab: Double = abs(b)
        if aa == Double.infinity || ab == Double.infinity { return Double.infinity }
        var m: Double = 0
        if aa > m { m = aa }
        if ab > m { m = ab }
        if m == 0 { return 0 }
        let na: Double = aa / m
        let nb: Double = ab / m
        let sa: Double = na * na
        let sb: Double = nb * nb
        let s: Double = sa + sb
        let r: Double = s.squareRoot()
        return r * m
    }

    /// `x | 0` (ToInt32): trunca hacia cero y envuelve a 32 bits con signo.
    fileprivate static func jsInt32(_ x: Double) -> Int {
        if !x.isFinite { return 0 }
        let t: Double = x.rounded(.towardZero)
        let two32: Double = 4294967296.0
        var m: Double = t.truncatingRemainder(dividingBy: two32)
        if m < 0 { m += two32 }
        if m >= 2147483648.0 { m -= two32 }
        return Int(m)
    }

    /// Math.round: entero más cercano, empates hacia +∞.
    fileprivate static func jsRound(_ x: Double) -> Double {
        if !x.isFinite { return x }
        let f: Double = x.rounded(.down)
        let d: Double = x - f
        if d >= 0.5 { return f + 1.0 }
        return f
    }

    // MARK: - Generador (traducción literal de makeDustData)

    fileprivate struct Gen {
        let S: Int
        let Sd: Double
        let seedIn: Int
        let D: UnsafeMutablePointer<UInt8>
        var seed: UInt32

        init(S: Int, seedIn: Int, D: UnsafeMutablePointer<UInt8>) {
            self.S = S
            self.Sd = Double(S)
            self.seedIn = seedIn
            self.D = D
            // semilla 0 = el patrón de siempre; otra semilla = otro patrón (y otra cantidad de cosas)
            if seedIn != 0 {
                let a: UInt32 = UInt32(truncatingIfNeeded: seedIn &+ 17)
                let m: UInt32 = a &* 2654435761
                var s: UInt32 = m ^ 0x5bd1e995
                var i: Int = 0
                while i < 4 {
                    s = s &* 1664525 &+ 1013904223
                    i += 1
                }
                self.seed = s
            } else {
                self.seed = 90210
            }
        }

        // LCG de 32 bits, como (Math.imul(seed, 1664525) + 1013904223) >>> 0
        mutating func rnd() -> Double {
            seed = seed &* 1664525 &+ 1013904223
            return Double(seed) / 4294967296.0
        }

        mutating func gauss() -> Double {
            var u1: Double = rnd()
            if u1 == 0 { u1 = 1e-9 }
            let u2: Double = rnd()
            let lg: Double = log(u1)
            let a: Double = (-2.0 * lg).squareRoot()
            let b: Double = cos(6.2831853 * u2)
            return a * b
        }

        // con semilla, la cantidad de cada cosa también varía
        mutating func jit(_ n: Int) -> Int {
            if seedIn == 0 { return n }
            let r: Double = rnd()
            let f: Double = 0.65 + 0.7 * r
            let v: Double = DustMap.jsRound(Double(n) * f)
            let iv: Int = Int(v)
            return iv > 1 ? iv : 1
        }

        func put(_ x: Int, _ y: Int, _ ch: Int, _ v: Double) {
            let i: Int = (y * S + x) * 4 + ch
            let b: Int = DustMap.jsInt32(v * 255.0 + 0.5)
            if b > Int(D[i]) { D[i] = UInt8(truncatingIfNeeded: b) }
        }

        func tier(_ r: Double) -> Int {
            return r < 0.4 ? 0 : 1
        }

        // mota irregular: elipse deformada por armónicos, borde suave de ~1 px
        mutating func blob(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double, _ rot: Double,
                           _ ch: Int, _ I: Double, _ soft: Double) {
            let mxr: Double = rx > ry ? rx : ry
            let R: Double = mxr * 1.5 + 2.0
            let cr: Double = cos(rot)
            let sr: Double = sin(rot)
            let a1: Double = 0.10 + 0.22 * rnd()
            let a2: Double = 0.08 + 0.18 * rnd()
            let a3: Double = 0.05 + 0.12 * rnd()
            let p1: Double = rnd() * 6.28
            let p2: Double = rnd() * 6.28
            let p3: Double = rnd() * 6.28
            let fx0: Double = (cx - R).rounded(.down)
            let fx1: Double = (cx + R).rounded(.up)
            let fy0: Double = (cy - R).rounded(.down)
            let fy1: Double = (cy + R).rounded(.up)
            let x0: Int = max(0, Int(fx0))
            let x1: Int = min(S - 1, Int(fx1))
            let y0: Int = max(0, Int(fy0))
            let y1: Int = min(S - 1, Int(fy1))
            let mr: Double = rx < ry ? rx : ry
            var y: Int = y0
            while y <= y1 {
                var x: Int = x0
                while x <= x1 {
                    let dx: Double = Double(x) + 0.5 - cx
                    let dy: Double = Double(y) + 0.5 - cy
                    let lxn: Double = dx * cr + dy * sr
                    let lyn: Double = -dx * sr + dy * cr
                    let lx: Double = lxn / rx
                    let ly: Double = lyn / ry
                    let r: Double = DustMap.jsHypot(lx, ly)
                    if !(r > 2.0) {
                        let th: Double = atan2(ly, lx)
                        let c1: Double = cos(2.0 * th + p1)
                        let c2: Double = cos(3.0 * th + p2)
                        let c3: Double = cos(5.0 * th + p3)
                        let e1: Double = 1.0 + a1 * c1
                        let e2: Double = e1 + a2 * c2
                        let edge: Double = e2 + a3 * c3
                        let q: Double = (edge - r) * mr / soft + 0.5
                        let q0: Double = q > 0.0 ? q : 0.0
                        let cov: Double = q0 < 1.0 ? q0 : 1.0
                        if cov > 0.0 { put(x, y, ch, I * cov) }
                    }
                    x += 1
                }
                y += 1
            }
        }

        // segmento con ancho variable (cápsula)
        func capsule(_ ax: Double, _ ay: Double, _ bx: Double, _ by: Double, _ w0: Double, _ w1: Double,
                     _ ch: Int, _ I0: Double, _ I1: Double) {
            let mw: Double = w0 > w1 ? w0 : w1
            let pad: Double = mw / 2.0 + 2.0
            let mnx: Double = ax < bx ? ax : bx
            let mxx: Double = ax > bx ? ax : bx
            let mny: Double = ay < by ? ay : by
            let mxy: Double = ay > by ? ay : by
            let fx0: Double = (mnx - pad).rounded(.down)
            let fx1: Double = (mxx + pad).rounded(.up)
            let fy0: Double = (mny - pad).rounded(.down)
            let fy1: Double = (mxy + pad).rounded(.up)
            let x0: Int = max(0, Int(fx0))
            let x1: Int = min(S - 1, Int(fx1))
            let y0: Int = max(0, Int(fy0))
            let y1: Int = min(S - 1, Int(fy1))
            let vx: Double = bx - ax
            let vy: Double = by - ay
            let l2: Double = vx * vx + vy * vy
            let L2: Double = (l2 == 0 || l2.isNaN) ? 1.0 : l2      // `|| 1`
            var y: Int = y0
            while y <= y1 {
                var x: Int = x0
                while x <= x1 {
                    let px: Double = Double(x) + 0.5 - ax
                    let py: Double = Double(y) + 0.5 - ay
                    let dot: Double = px * vx + py * vy
                    let tq: Double = dot / L2
                    let t0: Double = tq > 0.0 ? tq : 0.0
                    let t: Double = t0 < 1.0 ? t0 : 1.0
                    let ex: Double = px - t * vx
                    let ey: Double = py - t * vy
                    let dist: Double = DustMap.jsHypot(ex, ey)
                    let hw: Double = (w0 + (w1 - w0) * t) / 2.0
                    let q: Double = hw - dist + 0.5
                    let q0: Double = q > 0.0 ? q : 0.0
                    let cov: Double = q0 < 1.0 ? q0 : 1.0
                    if cov > 0.0 {
                        let iv: Double = I0 + (I1 - I0) * t
                        put(x, y, ch, iv * cov)
                    }
                    x += 1
                }
                y += 1
            }
        }

        // motas claras y oscuras: casi todas diminutas, pocas grandes
        mutating func specks(_ n: Int, _ chBase: Int, _ rMed: Double, _ iMin: Double) {
            let lm: Double = log(rMed)
            var k: Int = 0
            while k < n {
                let rk: Double = Double(k) / Double(n)
                let ch: Int = chBase + tier(rk)
                let gz: Double = gauss()
                let ex: Double = exp(lm + 0.65 * gz)
                let r: Double = 0.5 + ex
                let rr: Double = r < 11.0 ? r : 11.0
                let el: Double = 1.0 + rnd() * 1.4
                let cx: Double = rnd() * Sd
                let cy: Double = rnd() * Sd
                let rx: Double = rr * el
                let ry: Double = rr / el.squareRoot() * 1.0
                let rot: Double = rnd() * 3.14
                let pw: Double = pow(rnd(), 1.4)
                let I: Double = iMin + (1.0 - iMin) * pw
                let soft: Double = 1.0 + rr * 0.12
                blob(cx, cy, rx, ry, rot, ch, I, soft)
                k += 1
            }
        }

        // pelos y fibras: trazo curvo y fino, con una pequeña mota en un extremo
        mutating func hair(_ ch: Int, _ len: Double, _ wid: Double, _ I: Double) {
            var x: Double = rnd() * Sd
            var y: Double = rnd() * Sd
            var th: Double = rnd() * 6.2832
            var kappa: Double = (rnd() - 0.5) * 0.02
            let step: Double = 5.0
            let nq: Int = DustMap.jsInt32(len / step)
            let n: Int = nq > 4 ? nq : 4
            var px: Double = x
            var py: Double = y
            var i: Int = 0
            while i < n {
                let ks: Double = kappa * step
                let gz: Double = gauss()
                let dth: Double = ks + gz * 0.035
                th = th + dth
                if rnd() < 0.015 { kappa = (rnd() - 0.5) * 0.04 }
                x = x + cos(th) * step
                y = y + sin(th) * step
                let t0: Double = Double(i) / Double(n)
                let t1: Double = Double(i + 1) / Double(n)
                let tp0: Double = tp(t0)
                let tp1: Double = tp(t1)
                capsule(px, py, x, y, wid * tp0, wid * tp1, ch, I * tp0, I * tp1)
                px = x
                py = y
                i += 1
            }
            if rnd() < 0.7 {
                let rx: Double = wid * (1.1 + rnd())
                let ry: Double = wid * (1.1 + rnd())
                let rot: Double = rnd() * 3.0
                let i1: Double = I * 1.1
                let ib: Double = i1 < 1.0 ? i1 : 1.0
                blob(px, py, rx, ry, rot, ch, ib, 1.0)
            }
        }

        func tp(_ t: Double) -> Double {
            let m: Double = t < 1.0 - t ? t : 1.0 - t
            let v: Double = m * 6.0 + 0.25
            return v < 1.0 ? v : 1.0
        }

        // arañazos: casi verticales, con ligero balanceo, intensidad irregular y huecos
        mutating func scratch(_ ch: Int, _ len: Double, _ wid: Double, _ I: Double) {
            let x0: Double = (0.03 + 0.94 * rnd()) * Sd
            let y0: Double = rnd() * (Sd - len)
            let ph: Double = rnd() * 6.28
            let f1: Double = 0.004 + 0.006 * rnd()
            let f2: Double = 0.02 + 0.03 * rnd()
            let amp: Double = 2.0 + 5.0 * rnd()
            let lean: Double = (rnd() - 0.5) * 0.012
            let gp: Double = rnd() * 6.28
            let gf: Double = 0.006 + 0.012 * rnd()
            let g2: Double = rnd() * 6.28
            var px: Double = x0
            var py: Double = y0
            var y: Double = y0 + 4.0
            while y <= y0 + len {
                let s1: Double = sin(y * f1 + ph)
                let s2: Double = sin(y * f2)
                let xa: Double = x0 + lean * (y - y0)
                let xb: Double = xa + amp * s1
                let x: Double = xb + 0.8 * s2
                let sg1: Double = sin(y * gf + gp)
                let sg2: Double = sin(y * gf * 3.1 + g2)
                let ga: Double = 0.5 + 0.35 * sg1
                let g: Double = ga + 0.25 * sg2
                let gq: Double = (g - 0.18) * 2.2
                let gq0: Double = gq > 0.0 ? gq : 0.0
                let gc: Double = gq0 < 1.0 ? gq0 : 1.0
                let I1: Double = I * gc
                let da: Double = y - y0
                let db: Double = y0 + len - y
                let dm: Double = da < db ? da : db
                let eq: Double = dm / 30.0
                let edge: Double = eq < 1.0 ? eq : 1.0
                if I1 > 0.02 { capsule(px, py, x, y, wid, wid, ch, I1 * edge, I1 * edge) }
                px = x
                py = y
                y += 4.0
            }
        }

        mutating func run() {
            specks(jit(1100), 0, 0.95, 0.30)
            specks(jit(380), 2, 1.25, 0.28)

            // cúmulos de motas diminutas
            let nCl: Int = jit(9)
            var c: Int = 0
            while c < nCl {
                let cx: Double = rnd() * Sd
                let cy: Double = rnd() * Sd
                let n: Int = 14 + DustMap.jsInt32(rnd() * 40.0)
                let sp: Double = 14.0 + rnd() * 50.0
                let ch: Int = tier(Double(c) / Double(nCl))
                var k: Int = 0
                while k < n {
                    let gx: Double = gauss()
                    let bx: Double = cx + gx * sp
                    let gy: Double = gauss()
                    let by: Double = cy + gy * sp
                    let rx: Double = 0.55 + rnd() * 0.7
                    let ry: Double = 0.55 + rnd() * 0.7
                    let rot: Double = rnd() * 3.0
                    let I: Double = 0.3 + 0.6 * rnd()
                    blob(bx, by, rx, ry, rot, ch, I, 1.0)
                    k += 1
                }
                c += 1
            }

            // pelos
            let nH1: Int = jit(13)
            let nH2: Int = jit(5)
            var h: Int = 0
            while h < nH1 {
                let ch: Int = tier(Double(h) / Double(nH1))
                let len: Double = 70.0 + rnd() * 330.0
                let wid: Double = 1.5 + rnd() * 1.4
                let I: Double = 0.55 + 0.45 * rnd()
                hair(ch, len, wid, I)
                h += 1
            }
            h = 0
            while h < nH2 {
                let ch: Int = 2 + tier(Double(h) / Double(nH2))
                let len: Double = 60.0 + rnd() * 220.0
                let wid: Double = 1.7 + rnd() * 1.4
                let I: Double = 0.45 + 0.4 * rnd()
                hair(ch, len, wid, I)
                h += 1
            }

            // arañazos
            let nSc: Int = jit(9)
            var sk: Int = 0
            while sk < nSc {
                let len: Double = Sd * (0.22 + 0.78 * rnd())
                let ch: Int = tier(Double(sk) / Double(nSc))
                let wid: Double = 1.0 + 0.8 * rnd()
                let I: Double = 0.28 + 0.5 * rnd()
                scratch(ch, len, wid, I)
                if rnd() < 0.35 {
                    let len2: Double = len * (0.4 + 0.5 * rnd())
                    let wid2: Double = 0.9 + 0.5 * rnd()
                    let I2: Double = 0.2 + 0.35 * rnd()
                    scratch(ch, len2, wid2, I2)
                }
                sk += 1
            }
            var j: Int = 0
            while j < 2 {
                let len: Double = Sd * (0.2 + 0.5 * rnd())
                let I: Double = 0.35 + 0.3 * rnd()
                scratch(2 + j, len, 1.1, I)
                j += 1
            }
        }
    }
}
