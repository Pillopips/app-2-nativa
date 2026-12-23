import CoreImage
import Metal
import MetalPerformanceShaders
import Vision

/// Looks nuevos que van DESPUÉS del revelado: «Dream» (el estudiado con las referencias) e «Impreso 70» (r01/r02) con su
/// cielo. Se eligen como un filtro (`filterId` = "fx:…") y su intensidad es la del filtro. Los desenfoques y las estelas
/// se calculan a una resolución reducida (son más blandos que eso) y el grano se pone a tamaño completo.
enum StyleFXKind: Equatable {
    case dream                    // Dream y Dream · sujeto nítido: al usuario le gustan como están, no se tocan
    case dream2                   // Dream 2 (0.39): otro look, sacado de sus 14 ejemplos
    case impreso(sky: Int)        // 0 sin cielo, 1 rosa, 2 arcoíris

    var isDream: Bool { self == .dream || self == .dream2 }

    static func from(_ filterId: String?) -> StyleFXKind? {
        switch filterId {
        case "fx:dream", "fx:dream-sujeto": return .dream
        case "fx:dream2", "fx:dream2-sujeto": return .dream2
        case "fx:impreso": return .impreso(sky: 0)
        case "fx:impreso-rosa": return .impreso(sky: 1)
        case "fx:impreso-arcoiris": return .impreso(sky: 2)
        default: return nil
        }
    }

    /// Lo que se ve en la tira de Dream (id, nombre, colores de la ficha).
    static let entries: [(String, String, [String])] = [
        ("fx:dream", "Dream", ["#1b2a4a", "#c2443a", "#e7c39a"]),
        ("fx:dream-sujeto", "Dream · sujeto nítido", ["#1b2a4a", "#c2443a", "#f2e2c8"]),
        ("fx:dream2", "Dream 2", ["#26336a", "#b23b2b", "#e39640"]),
        ("fx:dream2-sujeto", "Dream 2 · sujeto nítido", ["#26336a", "#c2443a", "#f0c48a"]),
        ("fx:impreso", "Impreso 70", ["#2a2220", "#3f7f86", "#e9c98a"]),
        ("fx:impreso-rosa", "Impreso 70 · rosa", ["#2a2220", "#d9687a", "#f0b48c"]),
        ("fx:impreso-arcoiris", "Impreso 70 · arcoíris", ["#4f8c9c", "#c7a04a", "#f08a86"])
    ]
    static func name(_ fid: String) -> String? { entries.first { $0.0 == fid }?.1 }

    /// Paletas que se pueden elegir (nombre y colores de la ficha). El orden es el del sombreador.
    static let dreamPalettes: [(String, [String])] = [
        ("Original", ["#1b4a7a", "#b01c14", "#ffcc94"]), ("Petróleo", ["#125c58", "#b01c14", "#ffd699"]), ("Violeta", ["#3a1c8a", "#c22a50", "#ffc7b8"]),
        ("Brasa", ["#5a0f22", "#d0480e", "#ffc26b"]), ("Esmeralda", ["#0f5a34", "#b8300e", "#ffe08f"]), ("Térmico", ["#c8200e", "#f0c020", "#86e6d0"])
    ]
    static let dream2Palettes: [(String, [String])] = [
        ("Original", ["#3b4a86", "#b23b2b", "#e39640"]), ("Petróleo", ["#265474", "#b4382f", "#de924e"]), ("Violeta", ["#46488d", "#b53630", "#ec846a"]),
        ("Brasa", ["#3e4e5e", "#aa4224", "#d89248"]), ("Esmeralda", ["#2e5652", "#ba3419", "#c49a22"]), ("Térmico", ["#b83321", "#d88a2a", "#88ce96"])
    ]
    static let rainbowPalettes: [(String, [String])] = [
        ("Clásico", ["#4a86a2", "#809c52", "#e69642", "#fd8282"]), ("Petróleo", ["#185264", "#548082", "#da625c", "#face96"]),
        ("Violeta", ["#2c3e7a", "#a654a6", "#fa8484", "#ffb884"]), ("Brasa", ["#48264a", "#c83c40", "#fca642", "#ffd874"]),
        ("Esmeralda", ["#1e4e66", "#42a06c", "#ced268", "#fce28a"]), ("Térmico", ["#543674", "#f27432", "#deda54", "#80e2d6"]),
        ("Pastel", ["#acaad8", "#b8dcba", "#f4e6b0", "#ffb0b4"])
    ]
    static func palettes(_ filterId: String?) -> [(String, [String])] {
        switch from(filterId) {
        case .dream: return dreamPalettes
        case .dream2: return dream2Palettes
        case .impreso(let sky): return sky == 2 ? rainbowPalettes : []
        case nil: return []
        }
    }

    /// Con qué «Sujeto nítido» empieza cada look: en Impreso 70 el sujeto queda quieto mientras la escena se mueve.
    static func startSharp(_ filterId: String?) -> Float {
        switch from(filterId) {
        case .dream, .dream2: return filterId?.hasSuffix("-sujeto") == true ? 1 : 0
        case .impreso: return 1
        case nil: return 0
        }
    }
}

/// Mismo orden y tamaño que `FXU` en StyleFX.metal (todo Float).
struct FXUniforms {
    var workW: Float = 1, workH: Float = 1
    var anchor: Float = 1, lowKey: Float = 1
    var strength: Float = 1
    var sil: Float = 0, hasMask: Float = 0
    var m0: Float = 1, m1: Float = 0, m2: Float = 0, m3: Float = 1
    var offX: Float = 0, offY: Float = 0, outW: Float = 1, outH: Float = 1, srcW: Float = 1, srcH: Float = 1
    var pal: Float = 0
    var yh: Float = 0.5, skyOn: Float = 0
    var ghostY0: Float = 0, ghostY1: Float = 1
    var hdrGain: Float = 0
    var grainRef: Float = 1543, grainAmt: Float = 1, vig: Float = 0, ca: Float = 0
    var kind: Float = 0
    var dstW: Float = 1, dstH: Float = 1
    var blurAmt: Float = 1, sharp: Float = 0
    var ugAmt: Float = 0, ugColor: Float = 0, ugSh: Float = 1, ugMid: Float = 1, ugHi: Float = 1
    var ugLod: Float = 0, ugGain: Float = 1, ugScale: Float = 1, ugAmpL: Float = 1
    var wbR: Float = 1, wbG: Float = 1, wbB: Float = 1, warm0: Float = 0.1, lift: Float = 1
    var hair: Float = 0, sweep: Float = 0
}

/// Grano que ha puesto el usuario: se aplica encima del look (el look no lo desenfoca ni lo cambia).
struct FXUserGrain {
    var texture: MTLTexture
    var amt: Float, color: Float, sh: Float, mid: Float, hi: Float
    var lod: Float, gain: Float, scale: Float, ampL: Float
}

/// Datos de la foto para colocar la máscara de persona (los mismos del revelado).
struct FXPlace {
    var outW: Float, outH: Float, offX: Float, offY: Float, srcW: Float, srcH: Float
    var m: (Float, Float, Float, Float)
    var frame: Bool
}

final class StyleFX {
    private let device: MTLDevice
    private let queue: MTLCommandQueue
    private var pipes: [String: MTLComputePipelineState] = [:]
    private var pool: [String: MTLTexture] = [:]
    private var poolKey: [String: String] = [:]        // tamaño y look de la vista grande («g») y de las miniaturas («m»)
    private var poolClass = "g"
    private var skyCache: (px: [Float], sub: [Float], sky: SkyFinder.Sky?, alike: Float)?
    private static var noiseTex: [Int: MTLTexture] = [:]
    private static let noiseLock = NSLock()
    private var dummy: MTLTexture?
    static let workLong = 1440
    static let anaLong = 256
    private static let kernels = ["fxPhoto", "maskFit", "maskCoef", "maskFine", "impOwn", "hairLike", "hairEdge", "hairPut", "fxPrep", "fxMask", "ghostMask", "ghostCut", "ghostFill", "dreamLight", "dreamTone", "dreamColor", "ghostPut",
                                  "d2Light", "d2Bright", "d2Split", "d2Color",
                                  "impPeakY", "impSky", "impBright", "impSpeck", "impMoon", "impFar", "impInk", "impLights", "fxMean", "impCut", "impMove", "impJoin", "impPaper", "fxFinal",
                                  "fxBoxRow", "fxBoxCol"]

    init(device: MTLDevice, queue: MTLCommandQueue) {
        self.device = device
        self.queue = queue
        if let lib = AppContent.library("stylefx", device: device) {
            for n in Self.kernels {
                if let f = lib.makeFunction(name: n), let p = try? device.makeComputePipelineState(function: f) { pipes[n] = p }
            }
        }
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba16Float, width: 1, height: 1, mipmapped: false)
        d.usage = [.shaderRead, .shaderWrite]
        dummy = device.makeTexture(descriptor: d)
    }

    var ready: Bool { pipes.count == Self.kernels.count && MPSSupportsMTLDevice(device) }

    // MARK: texturas

    private func tex(_ tag: String, _ w: Int, _ h: Int, _ fmt: MTLPixelFormat = .rgba16Float, shared: Bool = false) -> MTLTexture? {
        let w = max(1, w), h = max(1, h)
        let key = "\(poolClass)|\(tag)|\(w)x\(h)|\(fmt.rawValue)"
        if let t = pool[key] { return t }
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: fmt, width: w, height: h, mipmapped: false)
        d.usage = [.shaderRead, .shaderWrite]
        d.storageMode = shared ? .shared : .private
        guard let t = device.makeTexture(descriptor: d) else { return nil }
        pool[key] = t
        return t
    }

    /// Suelta las texturas de trabajo (tras exportar). Al cerrar la foto se van con ella.
    func trim() { pool.removeAll(); poolKey = [:] }

    /// Al cambiar de tamaño (otro recorte) o de look se sueltan las texturas del anterior: si no, cada recorte dejaba las suyas.
    private func freshen(_ w: Int, _ h: Int, _ look: String) {
        let key = "\(w)x\(h)|\(look)"
        poolClass = max(w, h) < 400 ? "m" : "g"
        if poolKey[poolClass] != key {
            pool = pool.filter { !$0.key.hasPrefix(poolClass + "|") }
            poolKey[poolClass] = key
        }
    }

    /// Grano en mosaico de 2048 px con niveles mip (al reducir se promedia: se ve como en una foto de ese tamaño).
    /// 0, el Dream antiguo: ruido gaussiano σ 0,65 px. 2, Dream: más fino, σ 0,5 px a 2000 px de ancho. 1, Impreso: papel con relieve, algo alargado en horizontal y con realce de
    /// arriba abajo (medido en las referencias: parecido con el vecino de al lado 0,45, con el de abajo 0,2 y a dos píxeles −0,25).
    private func grainTile(_ type: Int) -> MTLTexture? {
        let print = type == 1
        StyleFX.noiseLock.lock(); defer { StyleFX.noiseLock.unlock() }
        if let t = StyleFX.noiseTex[type] { return t }
        let n = 2048
        var s: UInt64 = print ? 0xD1B54A32D192ED03 : 0x9E3779B97F4A7C15
        func rnd() -> Float {
            s ^= s << 13; s ^= s >> 7; s ^= s << 17
            return Float(s >> 40) / Float(1 << 24) + 1e-7
        }
        func white(_ m: Int) -> [Float] {
            var a = [Float](repeating: 0, count: m * m)
            var i = 0
            while i < m * m {
                let u1 = rnd(), u2 = rnd()
                let r = (-2 * log(u1)).squareRoot()
                a[i] = r * cos(2 * .pi * u2)
                if i + 1 < m * m { a[i + 1] = r * sin(2 * .pi * u2) }
                i += 2
            }
            return a
        }
        // suavizado separable con vuelta (el mosaico no se nota al repetirse)
        func smooth(_ a: [Float], _ m: Int, _ sx: Float, _ sy: Float) -> [Float] {
            func ker(_ sg: Float) -> [Float] {
                let r = max(2, Int((sg * 3).rounded(.up)))
                let k = (-r...r).map { exp(-Float($0 * $0) / (2 * sg * sg)) }
                let t = k.reduce(0, +)
                return k.map { $0 / t }
            }
            let kx = ker(sx), ky = ker(sy), rx = kx.count / 2, ry = ky.count / 2
            var b = a, c = a
            a.withUnsafeBufferPointer { p in b.withUnsafeMutableBufferPointer { q in
                for y in 0..<m { for x in 0..<m {
                    var v: Float = 0
                    for j in 0..<kx.count { v += kx[j] * p[y * m + ((x + j - rx + m) & (m - 1))] }
                    q[y * m + x] = v
                } }
            } }
            b.withUnsafeBufferPointer { p in c.withUnsafeMutableBufferPointer { q in
                for y in 0..<m { for x in 0..<m {
                    var v: Float = 0
                    for j in 0..<ky.count { v += ky[j] * p[((y + j - ry + m) & (m - 1)) * m + x] }
                    q[y * m + x] = v
                } }
            } }
            return c
        }
        func unit(_ a: [Float]) -> [Float] {
            var sum: Double = 0, sq: Double = 0
            for v in a { sum += Double(v); sq += Double(v) * Double(v) }
            let mean = sum / Double(a.count), sd = max(1e-6, (sq / Double(a.count) - mean * mean).squareRoot())
            return a.map { ($0 - Float(mean)) / Float(sd) }
        }
        var a = white(n)
        if print {
            let f = smooth(a, n, 0.85, 0.62), g = smooth(a, n, 1.5, 1.25)
            for i in 0..<(n * n) { a[i] = f[i] - 0.95 * g[i] }
            a = unit(a)
            let m = 512, lo = unit(smooth(white(m), m, 1.25, 1.25))      // manchas suaves del papel (a un cuarto de tamaño)
            for y in 0..<n { for x in 0..<n {
                let fx = Float(x) / 4, fy = Float(y) / 4, x0 = Int(fx), y0 = Int(fy), tx = fx - Float(x0), ty = fy - Float(y0)
                let x1 = (x0 + 1) & (m - 1), y1 = (y0 + 1) & (m - 1)
                let p = lo[y0 * m + x0] * (1 - tx) + lo[y0 * m + x1] * tx, q = lo[y1 * m + x0] * (1 - tx) + lo[y1 * m + x1] * tx
                a[y * n + x] += 0.18 * (p * (1 - ty) + q * ty)
            } }
        } else {
            let sg: Float = type == 2 ? 0.5 : 0.65
            a = smooth(a, n, sg, sg)
        }
        a = unit(a)
        let h = a.map { Float16($0).bitPattern }
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r16Float, width: n, height: n, mipmapped: true)
        d.usage = [.shaderRead]
        d.storageMode = .shared
        guard let t = device.makeTexture(descriptor: d) else { return nil }
        h.withUnsafeBytes { t.replace(region: MTLRegionMake2D(0, 0, n, n), mipmapLevel: 0, withBytes: $0.baseAddress!, bytesPerRow: n * 2) }
        if let cb = queue.makeCommandBuffer(), let bl = cb.makeBlitCommandEncoder() {
            bl.generateMipmaps(for: t)
            bl.endEncoding()
            cb.commit()
            cb.waitUntilCompleted()
        }
        StyleFX.noiseTex[type] = t
        return t
    }

    // MARK: color en la CPU (para el análisis de la foto pequeña)

    static func s2l(_ c: Float) -> Float { c <= 0.04045 ? c / 12.92 : pow((max(c, 0) + 0.055) / 1.055, 2.4) }
    static func l2s(_ v: Float) -> Float { let v = max(v, 0); return v <= 0.0031308 ? v * 12.92 : 1.055 * pow(v, 1 / 2.4) - 0.055 }
    static func lab(_ r: Float, _ g: Float, _ b: Float) -> (Float, Float, Float) {
        let lr = s2l(min(1, max(0, r))), lg = s2l(min(1, max(0, g))), lb = s2l(min(1, max(0, b)))
        let X = (0.412453 * lr + 0.357580 * lg + 0.180423 * lb) / 0.950456
        let Y = 0.212671 * lr + 0.715160 * lg + 0.072169 * lb
        let Z = (0.019334 * lr + 0.119193 * lg + 0.950227 * lb) / 1.088754
        func f(_ t: Float) -> Float { t > 0.008856 ? pow(t, 1 / 3) : 7.787 * t + 16 / 116 }
        let L: Float = Y > 0.008856 ? 116 * f(Y) - 16 : 903.3 * Y
        return (L, 500 * (f(X) - f(Y)), 200 * (f(Y) - f(Z)))
    }
    /// Exposición anclada en las luces de la foto pequeña (sRGB 0…1, RGBA): el percentil `q` del brillo queda en `v`.
    static func anchor(_ px: [Float], q: Float, v: Float) -> Float {
        let n = px.count / 4
        guard n > 0 else { return 1 }
        var ys = [Float](repeating: 0, count: n)
        for i in 0..<n {
            ys[i] = 0.2126 * s2l(min(1, max(0, px[i * 4]))) + 0.7152 * s2l(min(1, max(0, px[i * 4 + 1]))) + 0.0722 * s2l(min(1, max(0, px[i * 4 + 2])))
        }
        ys.sort()
        return v / max(ys[min(n - 1, max(0, Int(q * Float(n - 1))))], 1e-3)
    }

    /// Lo que Dream necesita saber de la foto (mirándola en pequeño): exposición (sus luces, a su sitio), balance (lo que domina en los medios
    /// se acerca al gris: así lo cálido destaca), desde dónde un color cuenta como cálido y cuánto se levanta el ambiente si es muy oscuro.
    static func sense(_ px: [Float]) -> (k: Float, wb: (Float, Float, Float), warm0: Float, lift: Float) {
        let n = px.count / 4
        guard n > 0 else { return (1, (1, 1, 1), 0.1, 1) }
        func pct(_ v: [Float], _ q: Float) -> Float { let s = v.sorted(); return s.isEmpty ? 0 : s[Int(q * Float(s.count - 1))] }
        func step(_ a: Float, _ b: Float, _ x: Float) -> Float { let t = min(1, max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t) }
        func luma(_ c: SIMD3<Float>) -> Float { 0.2126 * c.x + 0.7152 * c.y + 0.0722 * c.z }
        var c = (0..<n).map { i in SIMD3<Float>(s2l(min(1, max(0, px[i * 4]))), s2l(min(1, max(0, px[i * 4 + 1]))), s2l(min(1, max(0, px[i * 4 + 2])))) }
        var y = c.map(luma)
        let k = 1 / max(pct(y, 0.985), 0.02)
        for i in 0..<n { c[i] *= k; y[i] *= k }
        let lo = pct(y, 0.15), hi = pct(y, 0.85)
        var mid = (0..<n).filter { y[$0] > lo && y[$0] < hi }
        if mid.count < 9 { mid = Array(0..<n) }
        func flat(_ v: SIMD3<Float>) -> SIMD3<Float> { v - SIMD3<Float>(repeating: 0.3 * v.x + 0.5 * v.y + 0.2 * v.z) }
        func cast(_ ids: [Int]) -> SIMD3<Float> {
            let r = log(pct(ids.map { c[$0].x }, 0.5) + 1e-4), g = log(pct(ids.map { c[$0].y }, 0.5) + 1e-4), b = log(pct(ids.map { c[$0].z }, 0.5) + 1e-4)
            return flat(SIMD3<Float>(r, g, b))
        }
        func most(_ v: SIMD3<Float>) -> Float { max(abs(v.x), abs(v.y), abs(v.z)) }
        var g = cast(mid)
        // si domina lo cálido pero lo menos teñido de la foto es casi gris, es el color de las cosas (una pared, una roca), no el de la luz: se
        // corrige menos, y la piel no se vuelve azul
        if g.x > 0 {
            let lit = (0..<n).filter { y[$0] > 0.12 && y[$0] < 1.5 }
            if lit.count > 8 {
                let tint = lit.map { i in most(flat(SIMD3<Float>(log(c[i].x + 1e-3), log(c[i].y + 1e-3), log(c[i].z + 1e-3)))) }
                let lim = pct(tint, 0.12)
                let g2 = cast(zip(lit, tint).filter { $0.1 <= lim }.map { $0.0 })
                if most(g2) < most(g) { g = g2 }
            }
        }
        var wb = SIMD3<Float>(exp(-0.42 * min(0.9, max(-0.9, g.x))), exp(-0.42 * min(0.9, max(-0.9, g.y))), exp(-0.42 * min(0.9, max(-0.9, g.z))))
        wb /= luma(wb)
        var rb = [Float](repeating: 0, count: n), rg = rb, v = rb
        for i in 0..<n {
            let q = c[i] * wb, mx = max(q.x, q.y, q.z, 1e-4)
            rb[i] = (q.x - q.z) / mx
            rg[i] = (q.x - q.y) / mx
            v[i] = 0.6 * luma(q) + 0.4 * mx
        }
        let t0 = 0.10 + 0.26 * min(0.5, max(0, pct(rb, 0.5) - 0.05))
        let amb = (0..<n).filter { max(step(t0, t0 + 0.5, rb[$0]), 0.85 * step(0.22, 0.75, rg[$0])) < 0.5 }.map { v[$0] }
        let lift: Float = Float(amb.count) < 0.08 * Float(n) ? 1 : min(2.7, max(1, pow(0.40 / max(pct(amb, 0.75), 1e-3), 0.62)))
        return (k, (wb.x, wb.y, wb.z), t0, lift)
    }

    // MARK: pasadas

    private func run(_ name: String, _ enc: MTLComputeCommandEncoder, w: Int, h: Int) {
        guard let p = pipes[name] else { return }
        enc.setComputePipelineState(p)
        enc.dispatchThreads(MTLSize(width: w, height: h, depth: 1), threadsPerThreadgroup: MTLSize(width: 16, height: 16, depth: 1))
    }

    private func kernel(_ cb: MTLCommandBuffer, _ name: String, tex ts: [MTLTexture?], u: FXUniforms? = nil, w: Int, h: Int,
                        extra: ((MTLComputeCommandEncoder) -> Void)? = nil) {
        guard let enc = cb.makeComputeCommandEncoder() else { return }
        for (i, t) in ts.enumerated() { enc.setTexture(t ?? dummy, index: i) }
        if var uu = u { enc.setBytes(&uu, length: MemoryLayout<FXUniforms>.stride, index: 0) }
        extra?(enc)
        run(name, enc, w: w, h: h)
        enc.endEncoding()
    }

    private func gauss(_ cb: MTLCommandBuffer, _ src: MTLTexture, _ dst: MTLTexture, _ sigma: Float) {
        if sigma < 0.35 {
            if let bl = cb.makeBlitCommandEncoder(), src.width == dst.width, src.height == dst.height {
                bl.copy(from: src, to: dst); bl.endEncoding()
            } else { MPSImageLanczosScale(device: device).encode(commandBuffer: cb, sourceTexture: src, destinationTexture: dst) }
            return
        }
        let g = MPSImageGaussianBlur(device: device, sigma: sigma)
        g.edgeMode = .clamp
        g.encode(commandBuffer: cb, sourceTexture: src, destinationTexture: dst)
    }

    /// Desenfoque con σ en píxeles de trabajo. Si es grande, se hace sobre una copia reducida (se lee con coordenadas
    /// normalizadas, así que da igual el tamaño). `same` = devolverlo al tamaño de trabajo.
    private func blur(_ cb: MTLCommandBuffer, _ src: MTLTexture, sigma: Float, tag: String, same: Bool = false) -> MTLTexture? {
        let w = src.width, h = src.height
        if same || sigma <= 10 {
            guard let d = tex(tag, w, h, src.pixelFormat) else { return nil }
            gauss(cb, src, d, sigma)
            return d
        }
        let f = Int((sigma / 10).rounded(.up))
        guard let small = tex(tag + "-s", (w + f - 1) / f, (h + f - 1) / f, src.pixelFormat),
              let d = tex(tag, small.width, small.height, src.pixelFormat) else { return nil }
        MPSImageLanczosScale(device: device).encode(commandBuffer: cb, sourceTexture: src, destinationTexture: small)
        gauss(cb, small, d, sigma / Float(f))
        return d
    }

    /// Caja (media) horizontal o vertical, con suma en 32 bits: un hilo por fila o columna.
    private func box(_ cb: MTLCommandBuffer, _ src: MTLTexture, kw: Int, kh: Int, tag: String) -> MTLTexture? {
        guard let d = tex(tag, src.width, src.height, src.pixelFormat), let enc = cb.makeComputeCommandEncoder() else { return nil }
        let rows = kw > 1
        var r = Int32(((rows ? kw : kh) | 1) / 2)
        guard let p = pipes[rows ? "fxBoxRow" : "fxBoxCol"] else { enc.endEncoding(); return nil }
        enc.setComputePipelineState(p)
        enc.setTexture(src, index: 0)
        enc.setTexture(d, index: 1)
        enc.setBytes(&r, length: 4, index: 0)
        let n = rows ? src.height : src.width
        enc.dispatchThreads(MTLSize(width: n, height: 1, depth: 1), threadsPerThreadgroup: MTLSize(width: min(64, n), height: 1, depth: 1))
        enc.endEncoding()
        return d
    }

    /// Media de una textura (en una de 1 × 1).
    private func mean(_ cb: MTLCommandBuffer, _ src: MTLTexture) -> MTLTexture? {
        guard let s = tex("mean32", 32, 32), let o = tex("mean1", 1, 1) else { return nil }
        MPSImageLanczosScale(device: device).encode(commandBuffer: cb, sourceTexture: src, destinationTexture: s)
        kernel(cb, "fxMean", tex: [s, o], w: 1, h: 1)
        return o
    }

    /// Lee en la CPU una textura pequeña compartida de coma flotante de 16 bits.
    private func read(_ t: MTLTexture, channels c: Int) -> [Float] {
        var raw = [UInt16](repeating: 0, count: t.width * t.height * c)
        raw.withUnsafeMutableBytes { t.getBytes($0.baseAddress!, bytesPerRow: t.width * 2 * c, from: MTLRegionMake2D(0, 0, t.width, t.height), mipmapLevel: 0) }
        return raw.map { v -> Float in
            let f = Float(Float16(bitPattern: v))
            return f.isFinite ? f : (f == .infinity ? 1 : 0)     // píxeles rotos del revelado
        }
    }
    private func write(_ a: [Float], _ t: MTLTexture, channels c: Int) {
        let h = a.map { Float16(max(-1000, min(1000, $0))).bitPattern }
        h.withUnsafeBytes { t.replace(region: MTLRegionMake2D(0, 0, t.width, t.height), mipmapLevel: 0, withBytes: $0.baseAddress!, bytesPerRow: t.width * 2 * c) }
    }

    private static func odd(_ x: Float) -> Int { max(1, Int(x.rounded())) | 1 }

    /// Silueta: quita a la persona de la escena (se rellena con lo que la rodea) y prepara su sombra, de borde deshecho.
    private func ghost(_ cb: MTLCommandBuffer, _ lin0: MTLTexture, mask: MTLTexture?, sub: [Float], aw: Int, ah: Int, u: inout FXUniforms) throws
        -> (scene: MTLTexture, soft: MTLTexture?, softer: MTLTexture?, back: MTLTexture?) {
        guard u.sil > 0 else { return (lin0, nil, nil, nil) }
        let ww = lin0.width, wh = lin0.height, fw = Float(ww), noMem = EngineError.msg("Sin memoria para el look")
        // de la cabeza a los pies
        var y0 = 0, y1 = ah - 1
        let on = (0..<ah).filter { y in sub[(y * aw)..<((y + 1) * aw)].contains { $0 > 0.5 } }
        if let a = on.first, let b = on.last { y0 = a; y1 = b }
        u.ghostY0 = Float(y0) / Float(ah); u.ghostY1 = Float(y1 + 1) / Float(ah)
        guard let a = tex("ghA", ww, wh, .r16Float), let b = tex("ghB", ww, wh, .r16Float), let m = tex("ghM", ww, wh, .r16Float),
              let cut = tex("ghCut", ww, wh), let filled = tex("lin2", ww, wh) else { throw noMem }
        let r = StyleFX.odd(0.006 * fw)
        let grow = MPSImageAreaMax(device: device, kernelWidth: r, kernelHeight: r)
        MPSImageLanczosScale(device: device).encode(commandBuffer: cb, sourceTexture: mask ?? m, destinationTexture: a)
        grow.encode(commandBuffer: cb, sourceTexture: a, destinationTexture: b)
        MPSImageAreaMin(device: device, kernelWidth: r, kernelHeight: r).encode(commandBuffer: cb, sourceTexture: b, destinationTexture: a)
        kernel(cb, "ghostMask", tex: [a, m], w: ww, h: wh)
        grow.encode(commandBuffer: cb, sourceTexture: m, destinationTexture: b)       // b = el sujeto con margen
        kernel(cb, "ghostCut", tex: [lin0, b, cut], w: ww, h: wh)
        let f1 = blur(cb, cut, sigma: 0.03 * fw, tag: "ghF1"), f2 = blur(cb, cut, sigma: 0.08 * fw, tag: "ghF2"), f3 = blur(cb, cut, sigma: 0.2 * fw, tag: "ghF3")
        kernel(cb, "ghostFill", tex: [lin0, b, f1, f2, f3, filled], u: u, w: ww, h: wh)
        // el borde se deshace en proporción al tamaño de la persona (si es pequeña, no se borra entera)
        let gs = min(1, max(0.25, (u.ghostY1 - u.ghostY0) / 0.55))
        let gh1 = blur(cb, m, sigma: 0.010 * gs * fw, tag: "ghD1", same: true)
        let gh2 = blur(cb, m, sigma: 0.030 * gs * fw, tag: "ghA", same: true).flatMap { box(cb, $0, kw: StyleFX.odd(0.03 * fw), kh: 1, tag: "ghD2") }
        let gh3 = u.kind > 1.5 ? blur(cb, m, sigma: 0.13 * gs * fw, tag: "ghD3") : nil       // la luz de detrás (solo en Dream 2)
        return (filled, gh1, gh2, gh3)
    }

    /// `photo` = la foto original sin ajustes; `softened` = cuánto la ha desenfocado ya el revelado (σ en fracción del ancho).
    /// Aplica el look. `pre` = revelado sin el look (tamaño de salida); escribe en `dst` (y en `hdr`, lineal, si se pasa).
    func apply(kind: StyleFXKind, strength: Float, sil: Float, blurAmt: Float, sharp: Float, pal: Int, noise: Float = 1, person: MTLTexture?, photo: MTLTexture, softened: Float, indoor: Bool, place: FXPlace,
               pre: MTLTexture, dst: MTLTexture, hdr: MTLTexture?, userGrain: FXUserGrain? = nil, hdrK: Float = 1) throws {
        let noMem = EngineError.msg("Sin memoria para el look")
        var isPrint = false
        if case .impreso = kind { isPrint = true }
        guard ready, let nz = grainTile(isPrint ? 1 : (kind == .dream2 ? 2 : 0)) else { throw EngineError.msg("Este iPhone no puede aplicar este look") }
        let W = dst.width, H = dst.height
        let k = min(1, Float(StyleFX.workLong) / Float(max(W, H)))
        let ww = max(8, Int((Float(W) * k).rounded())), wh = max(8, Int((Float(H) * k).rounded()))
        let ak = min(1, Float(StyleFX.anaLong) / Float(isPrint ? W : max(W, H)))        // el cielo se busca con 256 px de ancho
        let aw = max(8, Int((Float(W) * ak).rounded())), ah = max(8, Int((Float(H) * ak).rounded()))
        freshen(ww, wh, "\(kind)|\(sil > 0)")

        var u = FXUniforms()
        u.workW = Float(ww); u.workH = Float(wh)
        u.strength = strength
        u.m0 = place.m.0; u.m1 = place.m.1; u.m2 = place.m.2; u.m3 = place.m.3
        u.offX = place.offX; u.offY = place.offY; u.outW = place.outW; u.outH = place.outH; u.srcW = place.srcW; u.srcH = place.srcH
        u.dstW = Float(W); u.dstH = Float(H)
        let mask0: MTLTexture? = place.frame ? nil : person
        u.hasMask = mask0 != nil ? 1 : 0
        u.blurAmt = min(kind == .dream2 ? 2 : 1, max(0, blurAmt))       // en Dream 2 se puede subir hasta el doble
        u.sharp = mask0 != nil ? min(1, max(0, sharp)) : 0
        u.pal = Float(pal)
        u.grainAmt = min(2, max(0, noise))           // el ruido del look (se puede quitar o subir)
        if let g = userGrain {
            u.ugAmt = g.amt; u.ugColor = g.color; u.ugSh = g.sh; u.ugMid = g.mid; u.ugHi = g.hi
            u.ugLod = g.lod; u.ugGain = g.gain; u.ugScale = g.scale; u.ugAmpL = g.ampL
        }

        guard let work = tex("work", ww, wh), let ana = tex("ana", aw, ah, shared: true), let anaM = tex("anaM", aw, ah, .r16Float, shared: true),
              let cb1 = queue.makeCommandBuffer() else { throw noMem }
        let lz = MPSImageLanczosScale(device: device)
        lz.encode(commandBuffer: cb1, sourceTexture: pre, destinationTexture: work)
        lz.encode(commandBuffer: cb1, sourceTexture: pre, destinationTexture: ana)
        // la foto original en el mismo encuadre (con marco no se puede colocar: vale el revelado)
        guard let photoW = tex("photo", ww, wh), let anaP = tex("anaP", aw, ah, shared: true) else { throw noMem }
        if place.frame { lz.encode(commandBuffer: cb1, sourceTexture: pre, destinationTexture: photoW) }
        else { kernel(cb1, "fxPhoto", tex: [photo, photoW], u: u, w: ww, h: wh) }
        lz.encode(commandBuffer: cb1, sourceTexture: photoW, destinationTexture: anaP)
        // el sujeto: colocado, con el borde afinado sobre la foto y desenfocado lo mismo que ella
        var mask: MTLTexture?
        if mask0 != nil {
            guard let m0 = tex("mk0", ww, wh, .r16Float), let fit = tex("mkFit", ww, wh), let coef = tex("mkCoef", ww, wh),
                  let fine = tex("mkFine", ww, wh, .r16Float) else { throw noMem }
            kernel(cb1, "fxMask", tex: [mask0, m0], u: u, w: ww, h: wh)
            kernel(cb1, "maskFit", tex: [m0, photoW, fit], w: ww, h: wh)
            let r = StyleFX.odd(0.016 * Float(ww))
            let b1 = box(cb1, fit, kw: r, kh: 1, tag: "mkA").flatMap { box(cb1, $0, kw: 1, kh: r, tag: "mkB") }
            kernel(cb1, "maskCoef", tex: [b1, coef], w: ww, h: wh)
            let b2 = box(cb1, coef, kw: r, kh: 1, tag: "mkA").flatMap { box(cb1, $0, kw: 1, kh: r, tag: "mkB") }
            let near = blur(cb1, m0, sigma: 0.008 * Float(ww), tag: "mkNear", same: true)
            kernel(cb1, "maskFine", tex: [b2, photoW, m0, near, fine], w: ww, h: wh)
            mask = softened > 0.0005 ? blur(cb1, fine, sigma: softened * Float(ww), tag: "mkSoft", same: true) : fine
            lz.encode(commandBuffer: cb1, sourceTexture: m0, destinationTexture: anaM)
        }
        cb1.commit()
        cb1.waitUntilCompleted()
        let px = read(ana, channels: 4)
        let sub = mask0 != nil ? read(anaM, channels: 1) : []

        let bk = u.blurAmt                 // los desenfoques de la imagen se escalan con «Desenfoque»
        let fw = Float(ww)
        guard let cb = queue.makeCommandBuffer(), let lin0 = tex("lin", ww, wh), let T = tex("T", ww, wh) else { throw noMem }
        var result = T

        switch kind {
        case .dream2:
            let sn = StyleFX.sense(px)
            u.anchor = sn.k; u.wbR = sn.wb.0; u.wbG = sn.wb.1; u.wbB = sn.wb.2; u.warm0 = sn.warm0; u.lift = sn.lift
            u.sil = mask != nil ? min(1, max(0, sil)) : 0
            u.kind = 2; u.grainRef = 2000; u.ca = -0.002
            u.hdrGain = place.frame ? 0 : 1.1
            kernel(cb, "d2Light", tex: [work, lin0], u: u, w: ww, h: wh)
            let (lin, gh1, gh2, gh3) = try ghost(cb, lin0, mask: mask, sub: sub, aw: aw, ah: ah, u: &u)
            guard let br = tex("d2V", ww, wh), let X = tex("d2X", ww, wh), let Y = tex("d2Y", ww, wh), let Z = tex("d2Z", ww, wh) else { throw noMem }
            kernel(cb, "d2Bright", tex: [lin, br], u: u, w: ww, h: wh)
            let around = blur(cb, br, sigma: 0.05 * fw, tag: "d2S")
            kernel(cb, "d2Split", tex: [lin, around, X, Y, Z], u: u, w: ww, h: wh)
            let a = blur(cb, X, sigma: 0.0085 * fw * bk, tag: "d2A"), b = blur(cb, Y, sigma: 0.0190 * fw * bk, tag: "d2B")
            let n1 = blur(cb, Z, sigma: 0.030 * fw, tag: "d2N1"), n2 = blur(cb, Z, sigma: 0.070 * fw, tag: "d2N2"), n3 = blur(cb, Z, sigma: 0.17 * fw, tag: "d2N3")
            let near = u.sharp > 0 ? blur(cb, X, sigma: 0.0016 * fw, tag: "d2K", same: true) : nil
            kernel(cb, "d2Color", tex: [a, b, n1, n2, n3, near, mask, T], u: u, w: ww, h: wh)
            if u.sil > 0, let d1 = gh1, let d2 = gh2, let S = tex("S", ww, wh) {
                let wrap = blur(cb, T, sigma: 0.05 * fw, tag: "wrap")
                let hue = blur(cb, T, sigma: 0.17 * fw, tag: "d2N3")
                kernel(cb, "ghostPut", tex: [T, wrap, d1, d2, S, gh3, hue], u: u, w: ww, h: wh)
                result = S
            }
        case .dream:
            u.anchor = StyleFX.anchor(px, q: 0.99, v: 0.62)
            u.lowKey = 1.75
            u.sil = mask != nil ? min(1, max(0, sil)) : 0
            u.kind = 0; u.grainRef = 1100; u.vig = 0.5; u.ca = 0.003
            u.hdrGain = place.frame ? 0 : 1.1
            kernel(cb, "fxPrep", tex: [work, lin0], u: u, w: ww, h: wh)
            let (lin, gh1, gh2, _) = try ghost(cb, lin0, mask: mask, sub: sub, aw: aw, ah: ah, u: &u)
            guard let light = tex("light", ww, wh) else { throw noMem }
            kernel(cb, "dreamLight", tex: [lin, light], w: ww, h: wh)
            let sb = box(cb, light, kw: StyleFX.odd(0.14 * fw), kh: 1, tag: "sbox")
            let streak = sb.flatMap { blur(cb, $0, sigma: 0.010 * fw, tag: "streak") }
            let g10 = blur(cb, light, sigma: 0.10 * fw, tag: "g10")
            let g045 = blur(cb, light, sigma: 0.045 * fw, tag: "g045")
            let g028 = blur(cb, light, sigma: 0.028 * fw, tag: "g028")
            let g016 = blur(cb, light, sigma: 0.016 * fw, tag: "g016")
            let g008 = blur(cb, light, sigma: 0.008 * fw, tag: "g008")
            let base = blur(cb, lin, sigma: 0.0068 * fw * bk, tag: "base")
            let lv2 = blur(cb, lin, sigma: 0.017 * fw * bk, tag: "lv2")
            let lv3a = blur(cb, lin, sigma: 0.015 * fw * bk, tag: "lv3a")
            let lv3b = blur(cb, lin, sigma: 0.03 * fw * bk, tag: "lv3b")
            let l01 = blur(cb, lin, sigma: 0.01 * fw, tag: "l01")
            guard let S = tex("S", ww, wh) else { throw noMem }
            kernel(cb, "dreamTone", tex: [base, lv2, lv3a, lv3b, l01, streak, g10, g045, g028, g016, g008, S, lin, mask], u: u, w: ww, h: wh)
            let Sb = blur(cb, S, sigma: 0.008 * fw, tag: "Sb")
            kernel(cb, "dreamColor", tex: [S, Sb, T], u: u, w: ww, h: wh)
            if u.sil > 0, let d1 = gh1, let d2 = gh2 {
                let wrap = blur(cb, T, sigma: 0.05 * fw, tag: "wrap")
                kernel(cb, "ghostPut", tex: [T, wrap, d1, d2, S], u: u, w: ww, h: wh)
                result = S
            }
        case .impreso(let sky):
            u.anchor = StyleFX.anchor(px, q: 0.99, v: 0.80)
            u.lowKey = 1.65
            u.kind = 1; u.grainRef = 1543
            u.hdrGain = place.frame ? 0 : 0.8
            u.pal = sky == 2 ? Float(pal + 1) : 0
            // cielo (se guarda: al mover un deslizador del look la foto de debajo es la misma)
            var skyLoc: MTLTexture?, skyReach: MTLTexture?, skyMoon: MTLTexture?
            if sky > 0 {
                let found: SkyFinder.Sky?, alike: Float
                let pp = read(anaP, channels: 4)
                if let c = skyCache, c.px == pp, c.sub == sub { found = c.sky; alike = c.alike } else {
                    found = SkyFinder.find(pp, aw, ah, subject: sub, indoor: indoor)
                    alike = found.map { SkyFinder.shared(pp, aw, ah, sky: $0, subject: sub) } ?? 1
                    skyCache = (pp, sub, found, alike)
                }
                if let f = found, let a = tex("skyLoc", aw, ah, shared: true), let b = tex("skyReach", aw, ah, .r16Float, shared: true),
                   let c = tex("skyMoon", aw, ah, shared: true) {
                    write(f.loc, a, channels: 4); write(f.reach, b, channels: 1); write(f.moon, c, channels: 4)
                    skyLoc = a; skyReach = b; skyMoon = c
                    u.skyOn = 1; u.yh = f.horizon
                    if mask != nil, sharp > 0 { u.hair = 1 - alike }
                }
            }
            // la pared que se ve entre los pelos se quita de la máscara del sujeto
            var gone: MTLTexture?
            if u.hair > 0.01, let m0 = mask, let loc = skyLoc, let far = blur(cb, m0, sigma: 0.035 * fw, tag: "hrF"), let near = blur(cb, m0, sigma: 0.010 * fw, tag: "hrN", same: true),
               let like = tex("hrL", ww, wh), let wall = tex("hrW", ww, wh, .r16Float), let ed = tex("hrE", ww, wh), let t0 = tex("hrA", ww, wh, .r16Float),
               let t1 = tex("hrB", ww, wh, .r16Float), let t2 = tex("hrC", ww, wh, .r16Float), let out = tex("hrO", ww, wh, .r16Float), let g = tex("hrX", ww, wh, .r16Float) {
                kernel(cb, "hairLike", tex: [photoW, loc, m0, far, like, wall, blur(cb, m0, sigma: 0.07 * fw, tag: "hrF2")], u: u, w: ww, h: wh)
                kernel(cb, "hairEdge", tex: [like, blur(cb, like, sigma: 0.004 * fw, tag: "hrS", same: true), ed], w: ww, h: wh)
                let edges = blur(cb, ed, sigma: 0.014 * fw, tag: "hrG", same: true)
                let size = min(1, max(0.3, (sub.reduce(0) { $0 + ($1 > 0.5 ? 1 : 0) } / Float(max(1, sub.count))).squareRoot() / 0.35))
                for (part, o) in [(Float(0.02), t1), (Float(0.06), t2)] {
                    let r = StyleFX.odd(part * fw * size)
                    MPSImageAreaMin(device: device, kernelWidth: r, kernelHeight: r).encode(commandBuffer: cb, sourceTexture: wall, destinationTexture: t0)
                    MPSImageAreaMax(device: device, kernelWidth: r, kernelHeight: r).encode(commandBuffer: cb, sourceTexture: t0, destinationTexture: o)
                }
                kernel(cb, "hairPut", tex: [m0, wall, t1, t2, near, edges, out, g, like], w: ww, h: wh)
                mask = out; gone = g
            }
            kernel(cb, "fxPrep", tex: [work, lin0], u: u, w: ww, h: wh)
            guard let sky0 = tex("sky0", ww, wh), let G = tex("G", ww, wh), let S = tex("S", ww, wh), let E = tex("E", ww, wh), let cut = tex("cut", ww, wh),
                  let yp = tex("yp", ww, wh, .r16Float), let er = tex("er", ww, wh, .r16Float), let op = tex("open", ww, wh, .r16Float),
                  let M = tex("M", ww, wh) else { throw noMem }
            kernel(cb, "impSky", tex: [photoW, skyLoc, skyReach, sky0, gone], u: u, w: ww, h: wh)
            // la luna, el sol y las estrellas se apartan del cielo que se va a pintar
            var sky1 = sky0
            var far: MTLTexture?, s022: MTLTexture?, s006: MTLTexture?
            if u.skyOn > 0.5 {
                guard let l = tex("skL", ww, wh, .r16Float), let lo = tex("skE", ww, wh, .r16Float), let hi = tex("skO", ww, wh, .r16Float),
                      let sm = tex("skM", ww, wh), let fa = tex("skF", ww, wh) else { throw noMem }
                kernel(cb, "impBright", tex: [sky0, l], w: ww, h: wh)
                let r = StyleFX.odd(0.012 * fw)
                MPSImageAreaMin(device: device, kernelWidth: r, kernelHeight: r).encode(commandBuffer: cb, sourceTexture: l, destinationTexture: lo)
                MPSImageAreaMax(device: device, kernelWidth: r, kernelHeight: r).encode(commandBuffer: cb, sourceTexture: lo, destinationTexture: hi)
                kernel(cb, "impSpeck", tex: [l, hi, lo], w: ww, h: wh)
                let fuzz = blur(cb, lo, sigma: 0.02 * fw, tag: "skN"), near = blur(cb, sky0, sigma: 0.012 * fw, tag: "skB")
                kernel(cb, "impMoon", tex: [sky0, lo, fuzz, near, skyLoc, skyMoon, sm], u: u, w: ww, h: wh)
                sky1 = sm
                let a012 = blur(cb, sky1, sigma: 0.012 * fw, tag: "skA")
                kernel(cb, "impFar", tex: [sky1, a012, fa], w: ww, h: wh)
                far = fa
                s022 = blur(cb, sky1, sigma: 0.022 * fw, tag: "s022")
                s006 = blur(cb, sky1, sigma: 0.006 * fw, tag: "s006")
            }
            guard let skyS = blur(cb, sky1, sigma: max(0.0009, softened) * fw, tag: "sky", same: true) else { throw noMem }
            let s004 = blur(cb, sky1, sigma: max(0.004, softened) * fw, tag: "s004"), s012 = blur(cb, skyS, sigma: 0.012 * fw, tag: "s012")
            let s09 = blur(cb, far ?? sky1, sigma: 0.09 * fw, tag: "s09"), s12 = blur(cb, sky1, sigma: 0.12 * fw, tag: "s12")
            kernel(cb, "impInk", tex: [lin0, skyS, s004, s09, s12, S, G, far], u: u, w: ww, h: wh)
            // luces pequeñas
            guard let pk = blur(cb, lin0, sigma: 0.0012 * fw, tag: "pk", same: true) else { throw noMem }
            kernel(cb, "impPeakY", tex: [pk, yp], w: ww, h: wh)
            let r = StyleFX.odd(0.03 * fw)
            MPSImageAreaMin(device: device, kernelWidth: r, kernelHeight: r).encode(commandBuffer: cb, sourceTexture: yp, destinationTexture: er)
            MPSImageAreaMax(device: device, kernelWidth: r, kernelHeight: r).encode(commandBuffer: cb, sourceTexture: er, destinationTexture: op)
            let workB = blur(cb, work, sigma: 0.004 * fw, tag: "workB")
            kernel(cb, "impLights", tex: [pk, yp, op, workB, skyS, s012, E], w: ww, h: wh)
            let avg = mean(cb, E)
            // movimiento de cámara
            let motion: Float = sky == 1 ? 0.02 : (sky == 2 ? 0.065 : 0.04)
            let mv = StyleFX.odd(motion * fw * bk)
            u.sweep = 0.5 * motion * bk
            guard let Gs = blur(cb, G, sigma: 0.0016 * fw, tag: "Gs", same: true) else { throw noMem }
            kernel(cb, "impCut", tex: [Gs, mask, cut], u: u, w: ww, h: wh)
            let moved = box(cb, cut, kw: max(3, mv), kh: 1, tag: "moved")
            let wide = blur(cb, cut, sigma: 0.05 * fw, tag: "wide")
            let litM = box(cb, E, kw: max(3, mv), kh: 1, tag: "litM")
            kernel(cb, "impMove", tex: [Gs, moved, wide, E, litM, avg, skyS, mask, M], u: u, w: ww, h: wh)
            var own: MTLTexture?
            if let m = mask {
                kernel(cb, "impOwn", tex: [S, m, cut], w: ww, h: wh)
                own = blur(cb, cut, sigma: 0.008 * fw, tag: "wide")
            }
            let h1 = blur(cb, M, sigma: 0.006 * fw, tag: "h1"), h2 = blur(cb, M, sigma: 0.022 * fw, tag: "h2")
            kernel(cb, "impJoin", tex: [M, S, h1, h2, mask, G, own, skyS, s022, s006], u: u, w: ww, h: wh)
            kernel(cb, "impPaper", tex: [G, T], w: ww, h: wh)
        }
        u.hdrGain *= hdrK                // en pantalla, solo el brillo extra que ella puede dar
        var isH: Float = hdr != nil ? 1 : 0
        kernel(cb, "fxFinal", tex: [result, pre, nz, dst, hdr, work, mask, userGrain?.texture], u: u, w: W, h: H) { enc in
            enc.setBytes(&isH, length: MemoryLayout<Float>.stride, index: 1)
        }
        cb.commit()
        cb.waitUntilCompleted()
        if let e = cb.error { throw EngineError.msg("Metal: \(e.localizedDescription)") }
    }
}

/// Máscara del sujeto de la foto (Vision), en el sistema de la foto original. Se calcula una vez por foto.
/// Con iOS 17 es el «sujeto» de Fotos (personas, animales u objetos en primer plano); si no hay o es un iOS anterior,
/// la de personas.
enum PersonMask {
    static func make(from image: CIImage, context: CIContext, device: MTLDevice) -> MTLTexture? {
        let e = image.extent
        let k = min(1, 1024 / max(e.width, e.height))
        let small = image.transformed(by: CGAffineTransform(scaleX: k, y: k))
        guard let cg = context.createCGImage(small, from: small.extent) else { return nil }
        guard #available(iOS 17.0, macOS 14.0, *), let sub = subject(cg, device: device) else { return people(cg, device: device) }
        // En una calle sin nadie delante, el «sujeto» de Fotos pueden ser edificios enteros: entonces se usan solo las personas (y si
        // tampoco hay, la foto se queda sin sujeto). Un animal, un coche o un objeto de cerca sí valen.
        let area = share(sub)
        guard area > 0.22 else { return sub }
        let ppl = people(cg, device: device)
        let pa = ppl.map(share) ?? 0
        if pa > 0.35 * area || !isCity(cg) { return sub }
        return pa > 0.002 ? ppl : nil
    }

    /// ¿Es un interior? (en un interior, lo que hay bajo la persona es mesa o suelo, no cielo)
    static func isIndoor(_ image: CIImage, context: CIContext) -> Bool {
        let k = min(1, 512 / max(image.extent.width, image.extent.height))
        let small = image.transformed(by: CGAffineTransform(scaleX: k, y: k))
        let req = VNClassifyImageRequest()
        guard let cg = context.createCGImage(small, from: small.extent),
              (try? VNImageRequestHandler(cgImage: cg, options: [:]).perform([req])) != nil else { return false }
        func c(_ n: String) -> Float { req.results?.first { $0.identifier == n }?.confidence ?? 0 }
        return max(c("outdoor"), c("sky")) < 0.3
    }

    /// ¿Es una foto de edificios o de una calle (y no de un animal o un coche)?
    static func isCity(_ cg: CGImage) -> Bool {
        let req = VNClassifyImageRequest()
        guard (try? VNImageRequestHandler(cgImage: cg, options: [:]).perform([req])) != nil else { return false }
        var c: [String: Float] = [:]
        for o in req.results ?? [] { c[o.identifier] = o.confidence }
        func top(_ k: [String]) -> Float { k.map { c[$0] ?? 0 }.max() ?? 0 }
        return top(["building", "skyscraper", "cityscape", "street", "storefront", "house", "billboards", "crowd"])
            > max(0.35, top(["animal", "car", "motorcycle", "bicycle"]))      // las personas ya se han mirado aparte
    }

    /// Qué parte de la foto ocupa una máscara (0…1).
    private static func share(_ t: MTLTexture) -> Float {
        var b = [UInt8](repeating: 0, count: t.width * t.height)
        b.withUnsafeMutableBytes { t.getBytes($0.baseAddress!, bytesPerRow: t.width, from: MTLRegionMake2D(0, 0, t.width, t.height), mipmapLevel: 0) }
        return Float(b.reduce(0) { $0 + ($1 > 127 ? 1 : 0) }) / Float(max(1, b.count))
    }

    /// Solo las personas de la foto.
    private static func people(_ cg: CGImage, device: MTLDevice) -> MTLTexture? {
        let req = VNGeneratePersonSegmentationRequest()
        req.qualityLevel = .balanced
        req.outputPixelFormat = kCVPixelFormatType_OneComponent8
        let h = VNImageRequestHandler(cgImage: cg, options: [:])
        guard (try? h.perform([req])) != nil, let pb = req.results?.first?.pixelBuffer else { return nil }
        return texture8(pb, device: device)
    }

    @available(iOS 17.0, macOS 14.0, *)
    private static func subject(_ cg: CGImage, device: MTLDevice) -> MTLTexture? {
        let req = VNGenerateForegroundInstanceMaskRequest()
        let h = VNImageRequestHandler(cgImage: cg, options: [:])
        guard (try? h.perform([req])) != nil, let obs = req.results?.first, !obs.allInstances.isEmpty,
              let pb = try? obs.generateScaledMaskForImage(forInstances: obs.allInstances, from: h) else { return nil }
        CVPixelBufferLockBaseAddress(pb, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pb, .readOnly) }
        let w = CVPixelBufferGetWidth(pb), hh = CVPixelBufferGetHeight(pb), rb = CVPixelBufferGetBytesPerRow(pb)
        guard let base = CVPixelBufferGetBaseAddress(pb) else { return nil }
        var out = [UInt8](repeating: 0, count: w * hh)
        let fmt = CVPixelBufferGetPixelFormatType(pb)
        for y in 0..<hh {
            let row = base.advanced(by: y * rb)
            for x in 0..<w {
                let v: Float = fmt == kCVPixelFormatType_OneComponent8
                    ? Float(row.load(fromByteOffset: x, as: UInt8.self)) / 255
                    : row.load(fromByteOffset: x * 4, as: Float.self)
                out[y * w + x] = UInt8(max(0, min(255, (v * 255).rounded())))
            }
        }
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r8Unorm, width: w, height: hh, mipmapped: false)
        d.usage = [.shaderRead]
        d.storageMode = .shared
        guard let t = device.makeTexture(descriptor: d) else { return nil }
        out.withUnsafeBytes { t.replace(region: MTLRegionMake2D(0, 0, w, hh), mipmapLevel: 0, withBytes: $0.baseAddress!, bytesPerRow: w) }
        return t
    }

    private static func texture8(_ pb: CVPixelBuffer, device: MTLDevice) -> MTLTexture? {
        CVPixelBufferLockBaseAddress(pb, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pb, .readOnly) }
        let w = CVPixelBufferGetWidth(pb), hh = CVPixelBufferGetHeight(pb), rb = CVPixelBufferGetBytesPerRow(pb)
        guard let base = CVPixelBufferGetBaseAddress(pb) else { return nil }
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r8Unorm, width: w, height: hh, mipmapped: false)
        d.usage = [.shaderRead]
        d.storageMode = .shared
        guard let t = device.makeTexture(descriptor: d) else { return nil }
        t.replace(region: MTLRegionMake2D(0, 0, w, hh), mipmapLevel: 0, withBytes: base, bytesPerRow: rb)
        return t
    }
}
