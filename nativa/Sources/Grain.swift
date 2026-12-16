import Metal

/// Parámetros que el sombreador necesita para leer el grano.
struct GrainParams {
    var texture: MTLTexture
    var lod: Float
    var gain: Float
}

/// Genera la textura de grano (1024², periódica) como el editor web: ruido blanco → diferencia de gaussianas anisótropas
/// (+ aglomerados, granos sueltos, platicúrtica) y mipmaps para la vista reducida. Modelo medido en exportaciones de VSCO.
final class GrainBaker {
    static let T = 1024
    static let ref: Double = 4032
    private let eng = ImageEngine.shared
    private var pNoise: MTLComputePipelineState?
    private var pBlur: MTLComputePipelineState?
    private var pFinal: MTLComputePipelineState?
    private var w0: MTLTexture?, w1: MTLTexture?, h1: MTLTexture?, h2: MTLTexture?, cl: MTLTexture?, clT: MTLTexture?
    private(set) var out: MTLTexture?
    private var key = ""
    private var sd = [Float](repeating: 1, count: 12)
    private let levels = 11
    private let seed: UInt32
    private let mMin: Double

    /// `seed` = patrón propio; `mMin` = tamaño mínimo relativo (el grano de Dream es casi blanco: 0,12).
    init(seed: UInt32 = 1, mMin: Double = 0.45) {
        self.seed = seed
        self.mMin = mMin
        guard let lib = AppContent.library("develop", device: eng.device) else { return }
        func mk(_ n: String) -> MTLComputePipelineState? {
            guard let f = lib.makeFunction(name: n) else { return nil }
            return try? eng.device.makeComputePipelineState(function: f)
        }
        pNoise = mk("grainNoise"); pBlur = mk("grainBlur"); pFinal = mk("grainFinal")
    }

    private func tex(mips: Bool) -> MTLTexture? {
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba16Float, width: GrainBaker.T, height: GrainBaker.T, mipmapped: mips)
        d.usage = [.shaderRead, .shaderWrite, .renderTarget]
        return eng.device.makeTexture(descriptor: d)
    }

    private func gk(_ sig: Double, _ R: Int) -> [Double] {
        var a = [Double](repeating: 0, count: 2 * R + 1)
        var s = 0.0
        for k in -R...R { let w = exp(-Double(k * k) / (2 * sig * sig)); a[k + R] = w; s += w }
        return a.map { $0 / s }
    }
    private func gdot(_ a: [Double], _ b: [Double]) -> Double {
        let ra = (a.count - 1) / 2, rb = (b.count - 1) / 2, R = min(ra, rb)
        var s = 0.0
        for k in -R...R { s += a[k + ra] * b[k + rb] }
        return s
    }

    /// Desviación típica del grano tras promediar 2^k × 2^k píxeles (k = 0…11), para dar la ganancia justa al reducir.
    private func stdTable(s1x: Double, s2x: Double, s1y: Double, s2y: Double, w2: Double, sc: Double, wc: Double) -> [Float] {
        func Rc(_ sa: Double, _ sb: Double, _ d: Double) -> Double {
            let v = sa * sa + sb * sb
            return exp(-d * d / (2 * v)) / (2 * Double.pi * v).squareRoot()
        }
        func blk(_ sa: Double, _ sb: Double, _ n: Int) -> Double {
            var acc = Double(n) * Rc(sa, sb, 0)
            if n > 1 { for d in 1..<n { acc += 2 * Double(n - d) * Rc(sa, sb, Double(d)) } }
            return acc
        }
        let sx = [s1x, s2x], sy = [s1y, s2y]
        let cs: [(Int, Int, Double)] = [(0, 0, 1), (1, 1, w2 * w2), (0, 1, w2), (1, 0, w2)]
        var den = 0.0
        for (p, q, c) in cs { den += c * Rc(sx[p], sx[q], 0) * Rc(sy[p], sy[q], 0) }
        let denC = pow(Rc(sc, sc, 0), 2)
        var out = [Float]()
        for k in 0...11 {
            let n = 1 << k
            var num = 0.0
            for (p, q, c) in cs { num += c * blk(sx[p], sx[q], n) * blk(sy[p], sy[q], n) }
            let n4 = Double(n) * Double(n) * Double(n) * Double(n)
            var v = num / n4 / den
            if wc > 0.001 {
                let vc = pow(blk(sc, sc, n), 2) / n4 / denC
                v = (v + wc * wc * vc) / (1 + wc * wc)
            }
            out.append(Float(v.squareRoot()))
        }
        return out
    }

    private func dispatch(_ enc: MTLComputeCommandEncoder) {
        let T = GrainBaker.T
        enc.dispatchThreads(MTLSize(width: T, height: T, depth: 1), threadsPerThreadgroup: MTLSize(width: 16, height: 16, depth: 1))
    }

    private func noise(_ cb: MTLCommandBuffer, into t: MTLTexture, seed: UInt32) {
        guard let p = pNoise, let e = cb.makeComputeCommandEncoder() else { return }
        var s = seed
        e.setComputePipelineState(p); e.setTexture(t, index: 0); e.setBytes(&s, length: 4, index: 0)
        dispatch(e); e.endEncoding()
    }

    private func blur(_ cb: MTLCommandBuffer, _ src: MTLTexture, _ dst: MTLTexture, dx: Int32, dy: Int32, sig: Double, R: Int, scale: Double) {
        guard let p = pBlur, let e = cb.makeComputeCommandEncoder() else { return }
        // BlurP: Int32 T, dx, dy, R; Float sig, scale, p0, p1
        var raw = [UInt32](repeating: 0, count: 8)
        raw[0] = UInt32(GrainBaker.T); raw[1] = UInt32(bitPattern: dx); raw[2] = UInt32(bitPattern: dy); raw[3] = UInt32(R)
        raw[4] = Float(sig).bitPattern; raw[5] = Float(scale).bitPattern
        e.setComputePipelineState(p); e.setTexture(src, index: 0); e.setTexture(dst, index: 1)
        raw.withUnsafeBytes { e.setBytes($0.baseAddress!, length: 32, index: 0) }
        dispatch(e); e.endEncoding()
    }

    /// Vuelve a generar la textura solo si cambian los parámetros del propio grano. `L` = lado largo de la foto completa.
    func ensure(size: Float, rough: Float, soft: Float, clump: Float, outlier: Float, long L: Float) -> MTLTexture? {
        guard pNoise != nil, pBlur != nil, pFinal != nil else { return nil }
        let T = GrainBaker.T
        let sg = 2.3e-4 * Double(L) * Double(size) * (1.45 - 0.9 * Double(rough)) * (0.85 + 0.5 * Double(soft))
        let m = min(12.0, max(mMin, sg / (2.3e-4 * GrainBaker.ref)))
        let wc = Double(clump) * 0.9, outl = Double(outlier)
        let k = String(format: "%.3f|%.3f|%.3f", m, wc, outl)
        if k == key, let o = out { return o }
        if w0 == nil {
            w0 = tex(mips: false); h1 = tex(mips: false); h2 = tex(mips: false); out = tex(mips: true)
            guard let w = w0, let cb = eng.queue.makeCommandBuffer() else { return nil }
            noise(cb, into: w, seed: seed)
            cb.commit(); cb.waitUntilCompleted()
        }
        guard let w0 = w0, let h1 = h1, let h2 = h2, let out = out, let cb = eng.queue.makeCommandBuffer(), let pf = pFinal else { return nil }
        let D = (s1: 0.853, s2: 2.308, w2: -0.343, qy: 0.915, platy: 0.015, clumpS: 3.8)
        let s1x = D.s1 * m, s2x = D.s2 * m, s1y = s1x * D.qy, s2y = s2x * D.qy, sc = D.clumpS * m
        func Rf(_ s: Double) -> Int { min(110, max(1, Int((3.6 * s).rounded(.up)))) }
        let R1x = Rf(s1x), R2x = Rf(s2x), R1y = Rf(s1y), R2y = Rf(s2y), Rc = Rf(sc)
        let a1x = gk(s1x, R1x), a2x = gk(s2x, R2x), a1y = gk(s1y, R1y), a2y = gk(s2y, R2y), w2 = D.w2
        let N = gdot(a1x, a1x) * gdot(a1y, a1y) + 2 * w2 * gdot(a1x, a2x) * gdot(a1y, a2y) + w2 * w2 * gdot(a2x, a2x) * gdot(a2y, a2y)
        blur(cb, w0, h1, dx: 1, dy: 0, sig: s1x, R: R1x, scale: 1)
        blur(cb, w0, h2, dx: 1, dy: 0, sig: s2x, R: R2x, scale: 1)
        if wc > 0.001 {
            if w1 == nil { w1 = tex(mips: false); cl = tex(mips: false); clT = tex(mips: false); if let t = w1 { noise(cb, into: t, seed: seed &+ 1) } }
            if let w1 = w1, let cl = cl, let clT = clT {
                let ac = gk(sc, Rc), invC = 1 / gdot(ac, ac)   // 1 / sqrt(gdot² ) = 1 / gdot
                blur(cb, w1, clT, dx: 1, dy: 0, sig: sc, R: Rc, scale: 1)
                blur(cb, clT, cl, dx: 0, dy: 1, sig: sc, R: Rc, scale: invC)
            }
        }
        let pl = D.platy * (1 - min(1, outl * 2))
        if let e = cb.makeComputeCommandEncoder() {
            var raw = [UInt32](repeating: 0, count: 16)
            raw[0] = UInt32(T); raw[1] = UInt32(R1y); raw[2] = UInt32(R2y)
            let invSdN: Float = Float(1 / N.squareRoot())
            let clumpV: Float = wc > 0.001 ? Float(wc) : 0
            let clumpN: Float = Float(1 / (1 + wc * wc).squareRoot())
            let outlV: Float = Float(outl)
            let outlN: Float = Float(1 / (1 + outl * outl * 0.375).squareRoot())
            let platV: Float = Float(pl)
            let platN: Float = Float(1 / (1 - 6 * pl + 15 * pl * pl).squareRoot())
            var f = [Float]()
            f.append(Float(s1y)); f.append(Float(s2y)); f.append(Float(w2)); f.append(invSdN)
            f.append(clumpV); f.append(clumpN); f.append(outlV); f.append(outlN)
            f.append(platV); f.append(platN); f.append(0); f.append(0)
            for (i, v) in f.enumerated() { raw[4 + i] = v.bitPattern }
            e.setComputePipelineState(pf)
            e.setTexture(h1, index: 0); e.setTexture(h2, index: 1); e.setTexture(wc > 0.001 ? (cl ?? h1) : h1, index: 2); e.setTexture(out, index: 3)
            raw.withUnsafeBytes { e.setBytes($0.baseAddress!, length: 64, index: 0) }
            dispatch(e); e.endEncoding()
        }
        if let bl = cb.makeBlitCommandEncoder() { bl.generateMipmaps(for: out); bl.endEncoding() }
        cb.commit(); cb.waitUntilCompleted()
        if cb.error != nil { return nil }
        sd = stdTable(s1x: s1x, s2x: s2x, s1y: s1y, s2y: s2y, w2: w2, sc: sc, wc: wc)
        key = k
        return out
    }

    /// Nivel de mipmap y ganancia para una vista reducida (zs = tamaño de la vista / tamaño de la foto completa).
    func lodGain(scale zs: Double) -> (lod: Float, gain: Float) {
        let top = Double(levels - 1)
        let lodF = min(log2(max(1 / zs, 1)), top)
        let k = Int(lodF.rounded(.down)), fr = Float(lodF - Double(k))
        let sdAt = sd[k] * (1 - fr) + sd[min(k + 1, 11)] * fr
        let gain = min(4, sdAt / sd[k] * max(1, 0.4 / sdAt))
        return (Float(k), gain)
    }
}
