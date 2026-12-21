import CoreImage
import Metal
import MetalPerformanceShaders
import Vision

/// Looks nuevos que van DESPUÉS del revelado: «Dream» (el estudiado con las referencias) e «Impreso 70» (r01/r02) con su
/// cielo. Se eligen como un filtro (`filterId` = "fx:…") y su intensidad es la del filtro. Los desenfoques y las estelas
/// se calculan a una resolución reducida (son más blandos que eso) y el grano se pone a tamaño completo.
enum StyleFXKind: Equatable {
    case dream
    case impreso(sky: Int)        // 0 sin cielo, 1 rosa, 2 arcoíris

    static func from(_ filterId: String?) -> StyleFXKind? {
        switch filterId {
        case "fx:dream", "fx:dream-sujeto": return .dream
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
        ("fx:impreso", "Impreso 70", ["#2a2220", "#3f7f86", "#e9c98a"]),
        ("fx:impreso-rosa", "Impreso 70 · rosa", ["#2a2220", "#d9687a", "#f0b48c"]),
        ("fx:impreso-arcoiris", "Impreso 70 · arcoíris", ["#4f8c9c", "#c7a04a", "#f08a86"])
    ]
    static func name(_ fid: String) -> String? { entries.first { $0.0 == fid }?.1 }
}

/// Mismo orden y tamaño que `FXU` en StyleFX.metal (32 Float).
struct FXUniforms {
    var workW: Float = 1, workH: Float = 1
    var anchor: Float = 1, lowKey: Float = 1
    var strength: Float = 1
    var sil: Float = 0, hasMask: Float = 0
    var m0: Float = 1, m1: Float = 0, m2: Float = 0, m3: Float = 1
    var offX: Float = 0, offY: Float = 0, outW: Float = 1, outH: Float = 1, srcW: Float = 1, srcH: Float = 1
    var misreg: Float = 0
    var yh: Float = 0.5, skyOn: Float = 0, skyL: Float = 0.35, meanL: Float = 50
    var grainRef: Float = 1543, grainAmt: Float = 1, vig: Float = 0, ca: Float = 0
    var kind: Float = 0
    var dstW: Float = 1, dstH: Float = 1
    var blurAmt: Float = 1, sharp: Float = 0
    var hueShift: Float = 0
    var ugAmt: Float = 0, ugColor: Float = 0, ugSh: Float = 1, ugMid: Float = 1, ugHi: Float = 1
    var ugLod: Float = 0, ugGain: Float = 1, ugScale: Float = 1, ugAmpL: Float = 1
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
    private static var noiseTex: MTLTexture?
    private static let noiseLock = NSLock()
    private var gradTex: [Int: MTLTexture] = [:]
    private var dummy: MTLTexture?
    static let workLong = 1440
    static let anaLong = 256

    init(device: MTLDevice, queue: MTLCommandQueue) {
        self.device = device
        self.queue = queue
        if let lib = AppContent.library("stylefx", device: device) {
            for n in ["fxPrep", "dreamLight", "dreamTone", "dreamColor", "impPeakY", "impSmall", "impLights", "impCombine", "fxFinal",
                      "fxBoxRow", "fxBoxCol"] {
                if let f = lib.makeFunction(name: n), let p = try? device.makeComputePipelineState(function: f) { pipes[n] = p }
            }
        }
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba16Float, width: 1, height: 1, mipmapped: false)
        d.usage = [.shaderRead, .shaderWrite]
        dummy = device.makeTexture(descriptor: d)
    }

    var ready: Bool { pipes.count == 11 && MPSSupportsMTLDevice(device) }

    // MARK: texturas

    private func tex(_ tag: String, _ w: Int, _ h: Int, _ fmt: MTLPixelFormat = .rgba16Float, shared: Bool = false) -> MTLTexture? {
        let w = max(1, w), h = max(1, h)
        let key = "\(tag)|\(w)x\(h)|\(fmt.rawValue)"
        if let t = pool[key] { return t }
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: fmt, width: w, height: h, mipmapped: false)
        d.usage = [.shaderRead, .shaderWrite]
        d.storageMode = shared ? .shared : .private
        guard let t = device.makeTexture(descriptor: d) else { return nil }
        pool[key] = t
        return t
    }

    /// Suelta las texturas de trabajo (al cerrar la foto o tras exportar).
    func trim() { pool.removeAll() }

    /// Grano: ruido gaussiano en mosaico de 2048 px, suavizado σ 0,65 px (como el medido) y con niveles mip
    /// (al reducir, se promedia: el grano se ve como en una foto de ese tamaño).
    private func noise() -> MTLTexture? {
        StyleFX.noiseLock.lock(); defer { StyleFX.noiseLock.unlock() }
        if let t = StyleFX.noiseTex { return t }
        let n = 2048
        var a = [Float](repeating: 0, count: n * n)
        var s: UInt64 = 0x9E3779B97F4A7C15
        func rnd() -> Float {
            s ^= s << 13; s ^= s >> 7; s ^= s << 17
            return Float(s >> 40) / Float(1 << 24) + 1e-7
        }
        var i = 0
        while i < n * n {
            let u1 = rnd(), u2 = rnd()
            let r = (-2 * log(u1)).squareRoot()
            a[i] = r * cos(2 * .pi * u2)
            if i + 1 < n * n { a[i + 1] = r * sin(2 * .pi * u2) }
            i += 2
        }
        // suavizado separable con vuelta (el mosaico no se nota al repetirse)
        let sg: Float = 0.65
        var k = [Float](repeating: 0, count: 5)
        for j in 0..<5 { let x = Float(j - 2); k[j] = exp(-x * x / (2 * sg * sg)) }
        let ks = k.reduce(0, +); for j in 0..<5 { k[j] /= ks }
        var b = [Float](repeating: 0, count: n * n)
        for y in 0..<n {
            let row = y * n
            for x in 0..<n {
                var v: Float = 0
                for j in 0..<5 { v += k[j] * a[row + ((x + j - 2 + n) & (n - 1))] }
                b[row + x] = v
            }
        }
        var sum: Float = 0, sq: Float = 0
        for y in 0..<n {
            for x in 0..<n {
                var v: Float = 0
                for j in 0..<5 { v += k[j] * b[((y + j - 2 + n) & (n - 1)) * n + x] }
                a[y * n + x] = v
                sum += v; sq += v * v
            }
        }
        let mean = sum / Float(n * n), sd = max(1e-6, (sq / Float(n * n) - mean * mean).squareRoot())
        var h = [UInt16](repeating: 0, count: n * n)
        for j in 0..<(n * n) { h[j] = Float16((a[j] - mean) / sd).bitPattern }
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
        StyleFX.noiseTex = t
        return t
    }

    /// Degradado del cielo en Lab (256 × 1): rosa en el horizonte → arriba (malva en «rosa»; salmón, naranja, ocre, oliva,
    /// verde y turquesa en «arcoíris»). Medido columna a columna en r01 y r02.
    private func gradient(_ sky: Int) -> MTLTexture? {
        if let t = gradTex[sky] { return t }
        let knots: [(Float, (Float, Float, Float))] = sky == 2
            ? [(0, (251, 132, 131)), (0.15, (246, 139, 109)), (0.3, (227, 148, 68)), (0.42, (191, 152, 68)),
               (0.55, (133, 154, 86)), (0.68, (101, 150, 101)), (0.82, (89, 141, 132)), (1, (79, 134, 157))]
            : [(0, (223, 100, 120)), (0.35, (217, 105, 122)), (0.6, (193, 116, 126)), (1, (160, 124, 130))]
        var px = [UInt16](repeating: 0, count: 256 * 4)
        for i in 0..<256 {
            let t = Float(i) / 255
            var j = 0
            while j < knots.count - 2 && t > knots[j + 1].0 { j += 1 }
            let a = knots[j], b = knots[j + 1]
            let f = min(1, max(0, (t - a.0) / max(b.0 - a.0, 1e-6)))
            let r = (a.1.0 + (b.1.0 - a.1.0) * f) / 255, g = (a.1.1 + (b.1.1 - a.1.1) * f) / 255, bl = (a.1.2 + (b.1.2 - a.1.2) * f) / 255
            let lab = StyleFX.lab(r, g, bl)
            px[i * 4] = Float16(lab.0).bitPattern; px[i * 4 + 1] = Float16(lab.1).bitPattern
            px[i * 4 + 2] = Float16(lab.2).bitPattern; px[i * 4 + 3] = Float16(1).bitPattern
        }
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba16Float, width: 256, height: 1, mipmapped: false)
        d.usage = [.shaderRead]
        d.storageMode = .shared
        guard let t = device.makeTexture(descriptor: d) else { return nil }
        px.withUnsafeBytes { t.replace(region: MTLRegionMake2D(0, 0, 256, 1), mipmapLevel: 0, withBytes: $0.baseAddress!, bytesPerRow: 256 * 8) }
        gradTex[sky] = t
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
    private static func sstep(_ a: Float, _ b: Float, _ x: Float) -> Float {
        let t = min(1, max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
    }

    /// Desenfoque gaussiano separable en la CPU (imagen pequeña, borde repetido).
    private static func blur(_ a: [Float], _ w: Int, _ h: Int, _ sigma: Float) -> [Float] {
        guard sigma > 0.3 else { return a }
        let r = max(1, Int((sigma * 3).rounded(.up)))
        var k = [Float](repeating: 0, count: 2 * r + 1)
        for j in -r...r { k[j + r] = exp(-Float(j * j) / (2 * sigma * sigma)) }
        let ks = k.reduce(0, +); for j in 0..<k.count { k[j] /= ks }
        var t = [Float](repeating: 0, count: w * h), o = [Float](repeating: 0, count: w * h)
        for y in 0..<h {
            for x in 0..<w {
                var v: Float = 0
                for j in -r...r { v += k[j + r] * a[y * w + min(w - 1, max(0, x + j))] }
                t[y * w + x] = v
            }
        }
        for y in 0..<h {
            for x in 0..<w {
                var v: Float = 0
                for j in -r...r { v += k[j + r] * t[min(h - 1, max(0, y + j)) * w + x] }
                o[y * w + x] = v
            }
        }
        return o
    }
    private static func morph(_ a: [Float], _ w: Int, _ h: Int, _ r: Int, max useMax: Bool) -> [Float] {
        var t = a, o = a
        for y in 0..<h {
            for x in 0..<w {
                var v = a[y * w + x]
                for j in max(0, x - r)...min(w - 1, x + r) { v = useMax ? Swift.max(v, a[y * w + j]) : Swift.min(v, a[y * w + j]) }
                t[y * w + x] = v
            }
        }
        for y in 0..<h {
            for x in 0..<w {
                var v = t[y * w + x]
                for j in max(0, y - r)...min(h - 1, y + r) { v = useMax ? Swift.max(v, t[j * w + x]) : Swift.min(v, t[j * w + x]) }
                o[y * w + x] = v
            }
        }
        return o
    }

    struct Analysis {
        var anchor: Float = 1
        var sky: [Float]? = nil       // peso del cielo (w × h de la imagen pequeña)
        var yh: Float = 0.5
        var meanL: Float = 50
    }

    /// Análisis de la imagen pequeña (sRGB 0…1, RGBA): exposición anclada en las luces y, en Impreso con cielo, dónde está
    /// el cielo (zona clara o azul, lisa, sin tonos cálidos y unida al borde de arriba) y su horizonte.
    static func analyze(_ px: [Float], _ w: Int, _ h: Int, kind: StyleFXKind) -> Analysis {
        var out = Analysis()
        let n = w * h
        var ys = [Float](repeating: 0, count: n)
        for i in 0..<n {
            ys[i] = 0.2126 * s2l(min(1, max(0, px[i * 4]))) + 0.7152 * s2l(min(1, max(0, px[i * 4 + 1]))) + 0.0722 * s2l(min(1, max(0, px[i * 4 + 2])))
        }
        let sorted = ys.sorted()
        func pct(_ q: Float) -> Float { sorted[min(n - 1, max(0, Int(q * Float(n - 1))))] }
        switch kind {
        case .dream:
            out.anchor = 0.62 / max(pct(0.99), 1e-3)
            return out
        case .impreso(let sky):
            out.anchor = 0.92 / max(pct(0.995), 1e-3)
            guard sky > 0 else { return out }
            let W = Float(w)
            var L = [Float](repeating: 0, count: n), A = [Float](repeating: 0, count: n), B = [Float](repeating: 0, count: n)
            // la foto (suavizada) en Lab
            var ch = [[Float]](repeating: [Float](repeating: 0, count: n), count: 3)
            for c in 0..<3 { for i in 0..<n { ch[c][i] = px[i * 4 + c] } }
            for c in 0..<3 { ch[c] = blur(ch[c], w, h, 0.004 * W) }
            for i in 0..<n { let l = lab(ch[0][i], ch[1][i], ch[2][i]); L[i] = l.0; A[i] = l.1; B[i] = l.2 }
            let big = blur(L, w, h, 0.01 * W)
            let fine = blur(L, w, h, 0.003 * W)
            var dif = [Float](repeating: 0, count: n)
            for i in 0..<n { dif[i] = abs(L[i] - fine[i]) }
            let tex = blur(dif, w, h, 0.012 * W)
            let bB = blur(B, w, h, 0.01 * W)
            var wa = [Float](repeating: 0, count: n)
            for i in 0..<n { wa[i] = B[i] + 0.5 * A[i] }
            let warm = blur(wa, w, h, 0.006 * W)
            var m = [Float](repeating: 0, count: n)
            for i in 0..<n {
                let blue = sstep(-4, -14, bB[i])
                var v = Swift.max(sstep(40, 55, big[i]), blue * sstep(25, 40, big[i])) * sstep(2.0, 0.8, tex[i])
                v *= 1 - sstep(7, 14, warm[i])
                m[i] = v
            }
            // cierre (tapa cables y ramas finas)
            let r = Swift.max(1, Int(0.0125 * W))
            m = morph(morph(m, w, h, r, max: true), w, h, r, max: false)
            // solo lo unido al borde de arriba
            var conn = [Float](repeating: 0, count: n)
            var stack: [Int] = []
            for x in 0..<w where m[x] > 0.5 { stack.append(x); conn[x] = 1 }
            while let p = stack.popLast() {
                let x = p % w, y = p / w
                for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                    let nx = x + dx, ny = y + dy
                    guard nx >= 0, nx < w, ny >= 0, ny < h else { continue }
                    let q = ny * w + nx
                    if conn[q] == 0 && m[q] > 0.5 { conn[q] = 1; stack.append(q) }
                }
            }
            conn = blur(conn, w, h, 0.008 * W)
            for i in 0..<n { m[i] *= conn[i] }
            var topMean: Float = 0
            for i in 0..<(w * Swift.max(1, h / 3)) { topMean += m[i] }
            topMean /= Float(w * Swift.max(1, h / 3))
            guard topMean > 0.12 else { return out }
            var f = [Float](repeating: 0, count: h)
            for y in 0..<h { var s: Float = 0; for x in 0..<w { s += m[y * w + x] }; f[y] = s / W }
            let top = f.prefix(Swift.max(2, h / 10)).reduce(0, +) / Float(Swift.max(2, h / 10))
            var yh = 0
            for y in 0..<h where f[y] > 0.5 * top { yh = y }
            guard Float(yh) < 0.75 * Float(h) else { return out }
            yh = Swift.max(yh, Int(0.2 * Float(h)))
            out.yh = (Float(yh) + 0.5) / Float(h)
            // brillo medio del cielo ya revelado (para conservar las nubes)
            var sL: Float = 0, sm: Float = 0
            for i in 0..<n {
                let a = out.anchor
                var r0 = s2l(min(1, max(0, px[i * 4]))) * a, g0 = s2l(min(1, max(0, px[i * 4 + 1]))) * a, b0 = s2l(min(1, max(0, px[i * 4 + 2]))) * a
                let yy = Swift.max(1e-6, 0.2126 * r0 + 0.7152 * g0 + 0.0722 * b0)
                let g = pow(yy, 1.7) / yy
                let k: Float = 0.7
                r0 *= g; g0 *= g; b0 *= g
                r0 = l2s(min(1, r0 / (r0 + k) * (1 + k))); g0 = l2s(min(1, g0 / (g0 + k) * (1 + k))); b0 = l2s(min(1, b0 / (b0 + k) * (1 + k)))
                sL += lab(r0, g0, b0).0 * m[i]; sm += m[i]
            }
            out.meanL = sm > 0 ? sL / sm : 50
            let mb = blur(m, w, h, 0.006 * W)
            var ws = [Float](repeating: 0, count: n)
            for i in 0..<n { ws[i] = mb[i] * 0.8 * sstep(25, 55, big[i]) }
            out.sky = ws
            return out
        }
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

    private static func odd(_ x: Float) -> Int { max(1, Int(x.rounded())) | 1 }

    /// Aplica el look. `pre` = revelado sin el look (tamaño de salida); escribe en `dst` (y en `hdr`, lineal, si se pasa).
    func apply(kind: StyleFXKind, strength: Float, sil: Float, blurAmt: Float, sharp: Float, hue: Float, person: MTLTexture?, place: FXPlace,
               pre: MTLTexture, dst: MTLTexture, hdr: MTLTexture?, userGrain: FXUserGrain? = nil) throws {
        guard ready, let nz = noise() else { throw EngineError.msg("Este iPhone no puede aplicar este look") }
        let W = dst.width, H = dst.height
        let k = min(1, Float(StyleFX.workLong) / Float(max(W, H)))
        let ww = max(8, Int((Float(W) * k).rounded())), wh = max(8, Int((Float(H) * k).rounded()))
        let ak = min(1, Float(StyleFX.anaLong) / Float(max(W, H)))
        let aw = max(8, Int((Float(W) * ak).rounded())), ah = max(8, Int((Float(H) * ak).rounded()))
        guard let work = tex("work", ww, wh), let ana = tex("ana", aw, ah, shared: true),
              let cb1 = queue.makeCommandBuffer() else { throw EngineError.msg("Sin memoria para el look") }
        let lz = MPSImageLanczosScale(device: device)
        lz.encode(commandBuffer: cb1, sourceTexture: pre, destinationTexture: work)
        lz.encode(commandBuffer: cb1, sourceTexture: pre, destinationTexture: ana)
        cb1.commit()
        cb1.waitUntilCompleted()
        var raw = [UInt16](repeating: 0, count: aw * ah * 4)
        raw.withUnsafeMutableBytes { ana.getBytes($0.baseAddress!, bytesPerRow: aw * 8, from: MTLRegionMake2D(0, 0, aw, ah), mipmapLevel: 0) }
        let px = raw.map { v -> Float in
            let f = Float(Float16(bitPattern: v))
            return f.isFinite ? f : (f == .infinity ? 1 : 0)     // píxeles rotos del revelado
        }
        let an = StyleFX.analyze(px, aw, ah, kind: kind)

        var u = FXUniforms()
        u.workW = Float(ww); u.workH = Float(wh)
        u.anchor = an.anchor
        u.strength = strength
        u.m0 = place.m.0; u.m1 = place.m.1; u.m2 = place.m.2; u.m3 = place.m.3
        u.offX = place.offX; u.offY = place.offY; u.outW = place.outW; u.outH = place.outH; u.srcW = place.srcW; u.srcH = place.srcH
        u.dstW = Float(W); u.dstH = Float(H)
        let mask: MTLTexture? = place.frame ? nil : person
        u.hasMask = mask != nil ? 1 : 0
        u.blurAmt = min(1, max(0, blurAmt))
        u.hueShift = hue
        u.sharp = mask != nil ? min(1, max(0, sharp)) : 0
        if let g = userGrain {
            u.ugAmt = g.amt; u.ugColor = g.color; u.ugSh = g.sh; u.ugMid = g.mid; u.ugHi = g.hi
            u.ugLod = g.lod; u.ugGain = g.gain; u.ugScale = g.scale; u.ugAmpL = g.ampL
        }
        let bk = u.blurAmt                 // los desenfoques de la imagen se escalan con «Desenfoque»
        let fw = Float(ww)
        guard let cb = queue.makeCommandBuffer(), let lin = tex("lin", ww, wh), let T = tex("T", ww, wh) else { throw EngineError.msg("Sin memoria para el look") }

        switch kind {
        case .dream:
            u.lowKey = 1.75
            u.sil = mask != nil ? sil : 0
            u.kind = 0; u.grainRef = 1100; u.grainAmt = 1; u.vig = 0.5; u.ca = 0.003
            kernel(cb, "fxPrep", tex: [work, mask, lin], u: u, w: ww, h: wh)
            guard let light = tex("light", ww, wh) else { throw EngineError.msg("Sin memoria para el look") }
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
            guard let S = tex("S", ww, wh) else { throw EngineError.msg("Sin memoria para el look") }
            kernel(cb, "dreamTone", tex: [base, lv2, lv3a, lv3b, l01, streak, g10, g045, g028, g016, g008, S, lin, mask], u: u, w: ww, h: wh)
            let Sb = blur(cb, S, sigma: 0.008 * fw, tag: "Sb")
            kernel(cb, "dreamColor", tex: [S, Sb, T, mask], u: u, w: ww, h: wh)
        case .impreso(let sky):
            u.lowKey = 1.7
            u.kind = 1; u.grainRef = 1543; u.grainAmt = 1
            u.misreg = 0.004
            kernel(cb, "fxPrep", tex: [work, mask, lin], u: u, w: ww, h: wh)
            guard let pk = blur(cb, lin, sigma: 0.0012 * fw, tag: "pk", same: true) else { throw EngineError.msg("Sin memoria para el look") }
            guard let yp = tex("yp", ww, wh, .r16Float), let er = tex("er", ww, wh, .r16Float), let op = tex("open", ww, wh, .r16Float),
                  let small = tex("small", ww, wh) else { throw EngineError.msg("Sin memoria para el look") }
            kernel(cb, "impPeakY", tex: [pk, yp], w: ww, h: wh)
            let r = StyleFX.odd(0.02 * fw)
            MPSImageAreaMin(device: device, kernelWidth: r, kernelHeight: r).encode(commandBuffer: cb, sourceTexture: yp, destinationTexture: er)
            MPSImageAreaMax(device: device, kernelWidth: r, kernelHeight: r).encode(commandBuffer: cb, sourceTexture: er, destinationTexture: op)
            kernel(cb, "impSmall", tex: [pk, yp, op, small], w: ww, h: wh)
            // las texturas se reutilizan en cuanto dejan de hacer falta (la GPU hace las pasadas en orden)
            let kx = StyleFX.odd(0.11 * fw)
            let a1 = box(cb, small, kw: kx, kh: 1, tag: "tmpA")
            let a2 = a1.flatMap { box(cb, $0, kw: (kx / 2) | 1, kh: 1, tag: "tmpB") }
            let b1 = box(cb, small, kw: (2 * kx) | 1, kh: 1, tag: "tmpA")
            let b2 = b1.flatMap { box(cb, $0, kw: kx, kh: 1, tag: "tmpC") }
            guard let lt = tex("tmpA", ww, wh) else { throw EngineError.msg("Sin memoria para el look") }
            kernel(cb, "impLights", tex: [a2, b2, small, lt], w: ww, h: wh)
            let lt2 = blur(cb, lt, sigma: 0.002 * fw + 0.5, tag: "pk", same: true)
            let sv = u.misreg * Float(wh) * 1.4
            let nv = StyleFX.odd((6 * sv * sv + 1).squareRoot())
            let lt3 = lt2.flatMap { box(cb, $0, kw: 1, kh: nv, tag: "tmpB") }
            let lights = lt3.flatMap { box(cb, $0, kw: 1, kh: nv, tag: "tmpC") }
            let sbT = blur(cb, lin, sigma: 0.0028 * fw * bk, tag: "small", same: true)
            let mbT = sbT.flatMap { box(cb, $0, kw: StyleFX.odd(0.012 * fw * bk), kh: 1, tag: "tmpA") }
            var skyT: MTLTexture? = nil
            if sky > 0, let ws = an.sky, let st = tex("sky", aw, ah, .r16Float, shared: true) {
                let hb = ws.map { Float16(min(1, max(0, $0))).bitPattern }
                hb.withUnsafeBytes { st.replace(region: MTLRegionMake2D(0, 0, aw, ah), mipmapLevel: 0, withBytes: $0.baseAddress!, bytesPerRow: aw * 2) }
                skyT = st
                u.skyOn = 1; u.yh = an.yh; u.meanL = an.meanL; u.skyL = 0.35
            }
            kernel(cb, "impCombine", tex: [sbT, mbT, lights, skyT, gradient(max(sky, 1)), T, lin, mask], u: u, w: ww, h: wh)
        }
        var isH: Float = hdr != nil ? 1 : 0
        kernel(cb, "fxFinal", tex: [T, pre, nz, dst, hdr, work, mask, userGrain?.texture], u: u, w: W, h: H) { enc in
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
        if #available(iOS 17.0, *), let t = subject(cg, device: device) { return t }
        let req = VNGeneratePersonSegmentationRequest()
        req.qualityLevel = .balanced
        req.outputPixelFormat = kCVPixelFormatType_OneComponent8
        let h = VNImageRequestHandler(cgImage: cg, options: [:])
        guard (try? h.perform([req])) != nil, let pb = req.results?.first?.pixelBuffer else { return nil }
        return texture8(pb, device: device)
    }

    @available(iOS 17.0, *)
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
