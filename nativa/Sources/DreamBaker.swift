import Metal

/// Dream: desenfoques horneados aparte, a baja resolución (port de dzBake / DZ_FS del editor web).
/// Devuelve una textura 2D array rgba16Float de 6 capas (lado largo ≤ 1024):
///   0, 1, 2 desenfoque a 1/3, 2/3 y todo el radio · 3 resplandor · 4 halación · 5 sangrado de color.
/// Solo se vuelve a hornear la capa cuya clave cambia; el mapa de luces aisladas se calcula una vez por foto.
/// La textura no depende del zoom ni de la salida: la misma sirve para la vista previa y para la exportación.
final class DreamBaker {
    static let res = 1024
    static let layers = 6
    /// modo (1…6) → tipo de núcleo del pre-pase: 1 Suave, 2 Sueño, 3 Inclinado, 4 Fantasma, 5 Lente, 6 Movimiento
    private static let kindOf: [Int] = [0, 0, 4, 0, 3, 1, 2]

    private struct Job {
        var layer: Int
        var key: String
        var kind: Int
        var rad: Double      // píxeles de la foto completa
        var bloom: Float
        var peak: Float
        var thr: Float
    }

    private let eng = ImageEngine.shared
    private var pBake: MTLComputePipelineState?
    private var pPeak: MTLComputePipelineState?
    private var tex: MTLTexture?
    private var pk: MTLTexture?
    private var w = 0
    private var h = 0
    private var tok = ""
    private var pkReady = false
    private weak var lastSrc: MTLTexture?
    private var lastSrcId: ObjectIdentifier?
    private var keys = [String](repeating: "", count: DreamBaker.layers)

    init() {
        guard let lib = AppContent.library("dreambake", device: eng.device) else { return }
        pBake = DreamBaker.pipe(lib, "dreamBake")
        pPeak = DreamBaker.pipe(lib, "dreamPeak")
    }

    private static func pipe(_ lib: MTLLibrary, _ name: String) -> MTLComputePipelineState? {
        guard let f = lib.makeFunction(name: name) else { return nil }
        return try? ImageEngine.shared.device.makeComputePipelineState(function: f)
    }

    /// Textura vacía (1×1, 6 capas, a cero) para el hueco `dz` del revelado cuando Dream no está activo:
    /// un argumento texture2d_array necesita una textura de tipo 2D array.
    static func makePlaceholder(device: MTLDevice) -> MTLTexture? {
        let d = MTLTextureDescriptor()
        d.textureType = .type2DArray
        d.pixelFormat = .rgba16Float
        d.width = 1
        d.height = 1
        d.arrayLength = DreamBaker.layers
        d.usage = [.shaderRead]
        guard let t = device.makeTexture(descriptor: d) else { return nil }
        let zero = [UInt16](repeating: 0, count: 4)
        for s in 0..<DreamBaker.layers {
            zero.withUnsafeBytes { raw in
                t.replace(region: MTLRegionMake2D(0, 0, 1, 1), mipmapLevel: 0, slice: s,
                          withBytes: raw.baseAddress!, bytesPerRow: 8, bytesPerImage: 8)
            }
        }
        return t
    }

    private func alloc(_ dw: Int, _ dh: Int) -> Bool {
        let d = MTLTextureDescriptor()
        d.textureType = .type2DArray
        d.pixelFormat = .rgba16Float
        d.width = dw
        d.height = dh
        d.arrayLength = DreamBaker.layers
        d.usage = [.shaderRead, .shaderWrite]
        d.storageMode = .private
        let pd = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: dw, height: dh, mipmapped: true)
        pd.usage = [.shaderRead, .shaderWrite, .renderTarget]
        pd.storageMode = .private
        tex = eng.device.makeTexture(descriptor: d)
        pk = eng.device.makeTexture(descriptor: pd)
        w = dw
        h = dh
        keys = [String](repeating: "", count: DreamBaker.layers)
        pkReady = false
        return tex != nil && pk != nil
    }

    private func fmt(_ v: Double, _ decimals: Int) -> String {
        return String(format: "%.\(decimals)f", v)
    }

    /// Trabajos y claves como dzBake. `long` = lado largo de la foto completa (los radios salen en sus píxeles).
    private func makeJobs(_ e: Edit, long: Double) -> [Job] {
        var jobs: [Job] = []
        let mdRaw = e[P.dzMode]
        let md: Int = mdRaw < 0.5 ? 1 : Int(mdRaw.rounded())
        let kind: Int = (md >= 0 && md < DreamBaker.kindOf.count) ? DreamBaker.kindOf[md] : 0
        let blur = Double(e[P.dzBlur])
        if blur > 0 {
            let R = 0.10 * long * blur
            var key = "b|\(md)|" + fmt(R, 2)
            key += "|" + fmt(Double(e[P.dzAngle]), 3)
            key += "|" + fmt(Double(e[P.dzBloom]), 3)
            for i in 0..<3 {
                let r = R * Double(i + 1) / 3
                jobs.append(Job(layer: i, key: key + "|\(i)", kind: kind, rad: r, bloom: e[P.dzBloom], peak: 0, thr: 0))
            }
        }
        if e[P.dzGlow] > 0 {
            let gs = Double(e[P.dzGlowSize])
            let r = long * (0.015 + 0.08 * gs)
            jobs.append(Job(layer: 3, key: "g|" + fmt(gs, 3), kind: 0, rad: r, bloom: 0.35, peak: 0, thr: 0))
        }
        if e[P.dzHal] > 0 {
            let hs = Double(e[P.dzHalSize])
            let ht = Double(e[P.dzHalThr])
            let r = long * (0.018 + 0.11 * hs)
            let key = "h|" + fmt(hs, 3) + "|" + fmt(ht, 3)
            jobs.append(Job(layer: 4, key: key, kind: 0, rad: r, bloom: 0.6, peak: 1, thr: Float(ht)))
        }
        if e[P.dzBleed] > 0 {
            // el color sangra MÁS lejos que el desenfoque (si no, devuelve nitidez de color a lo desenfocado)
            let r = long * (0.025 + 0.12 * blur)
            jobs.append(Job(layer: 5, key: "c|" + fmt(blur, 2), kind: 0, rad: r, bloom: 0, peak: 0, thr: 0))
        }
        return jobs
    }

    /// DzBakeP de DreamBake.metal: 12 Float en este orden.
    private func params(_ src: MTLTexture, rad: Float, kind: Int, dir: (Float, Float), bloom: Float, peak: Float,
                        thr: Float, slice: Int) -> [Float] {
        var f = [Float](repeating: 0, count: 12)
        f[0] = Float(src.width)
        f[1] = Float(src.height)
        f[2] = Float(w)
        f[3] = Float(h)
        f[4] = rad
        f[5] = Float(kind)
        f[6] = dir.0
        f[7] = dir.1
        f[8] = bloom
        f[9] = peak
        f[10] = thr
        f[11] = Float(slice)
        return f
    }

    private func setParams(_ enc: MTLComputeCommandEncoder, _ f: [Float]) {
        f.withUnsafeBufferPointer { buf in
            enc.setBytes(buf.baseAddress!, length: buf.count * MemoryLayout<Float>.stride, index: 0)
        }
    }

    private func dispatch(_ enc: MTLComputeCommandEncoder, _ p: MTLComputePipelineState) {
        let tw = max(1, p.threadExecutionWidth)
        let th = max(1, min(16, p.maxTotalThreadsPerThreadgroup / tw))
        enc.dispatchThreads(MTLSize(width: w, height: h, depth: 1), threadsPerThreadgroup: MTLSize(width: tw, height: th, depth: 1))
    }

    /// Hornea lo que haga falta y devuelve la textura de 6 capas, o nil si ningún ajuste de Dream que la use está activo
    /// (Desenfoque, Sangrado, Resplandor, Halación). `source` = DevelopSession.blurTex (sRGB, con mipmaps);
    /// `fullW`/`fullH` = tamaño de la foto completa.
    func ensure(edit e: Edit, source: MTLTexture, fullW: Int, fullH: Int) -> MTLTexture? {
        let on = e[P.dzBlur] > 0 || e[P.dzBleed] > 0 || e[P.dzGlow] > 0 || e[P.dzHal] > 0
        if !on { return nil }
        guard let pb = pBake, let pp = pPeak, fullW > 0, fullH > 0 else { return nil }
        let long = Double(max(fullW, fullH))
        let sc = min(1.0, Double(DreamBaker.res) / long)
        let dw = max(2, Int((Double(fullW) * sc).rounded()))
        let dh = max(2, Int((Double(fullH) * sc).rounded()))
        let sid = ObjectIdentifier(source)
        let sameSrc = lastSrc != nil && lastSrcId == sid
        let t = "\(fullW)x\(fullH)|\(source.width)x\(source.height)"
        if tex == nil || pk == nil || dw != w || dh != h || t != tok || !sameSrc {
            if !alloc(dw, dh) { return nil }
            tok = t
            lastSrc = source
            lastSrcId = sid
        }
        guard let out = tex, let pkT = pk else { return nil }
        let jobs = makeJobs(e, long: long)
        let todo = jobs.filter { keys[$0.layer] != $0.key }
        if todo.isEmpty { return out }
        guard let cb = eng.queue.makeCommandBuffer() else { return nil }

        // radios: píxeles de la foto completa → píxeles de `source`
        let k = Double(max(source.width, source.height)) / long
        let ang = Double(e[P.dzAngle]) * Double.pi / 180
        let dir: (Float, Float) = (Float(cos(ang)), Float(sin(ang)))   // como en la web (y hacia arriba); el kernel voltea al leer

        let bakePk = !pkReady
        if bakePk {
            // el mapa de luces aisladas se calcula una vez por foto (no depende de los ajustes)
            if let enc = cb.makeComputeCommandEncoder() {
                enc.setComputePipelineState(pp)
                enc.setTexture(source, index: 0)
                enc.setTexture(pkT, index: 1)
                setParams(enc, params(source, rad: 0, kind: 5, dir: (1, 0), bloom: 0, peak: 0, thr: 0, slice: 0))
                dispatch(enc, pp)
                enc.endEncoding()
            }
            if let bl = cb.makeBlitCommandEncoder() {
                bl.generateMipmaps(for: pkT)
                bl.endEncoding()
            }
        }
        if let enc = cb.makeComputeCommandEncoder() {
            enc.setComputePipelineState(pb)
            enc.setTexture(source, index: 0)
            enc.setTexture(pkT, index: 1)
            enc.setTexture(out, index: 2)
            for j in todo {
                let rad = Float(j.rad * k)
                let f = params(source, rad: rad, kind: j.kind, dir: dir, bloom: j.bloom, peak: j.peak, thr: j.thr, slice: j.layer)
                setParams(enc, f)
                dispatch(enc, pb)
            }
            enc.endEncoding()
        }
        cb.commit()
        cb.waitUntilCompleted()
        if cb.error != nil { return nil }     // las claves no se marcan: se repite la próxima vez
        if bakePk { pkReady = true }
        for j in todo { keys[j.layer] = j.key }
        return out
    }
}
