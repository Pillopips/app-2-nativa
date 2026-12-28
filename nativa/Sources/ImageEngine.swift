import CoreImage
import CoreImage.CIFilterBuiltins
import CoreVideo
import ImageIO
import Metal

/// Parámetros extra del sombreador (el orden y el tamaño coinciden con `struct Extra` de Develop.metal: 16 Float).
struct Extra {
    var lutAmt: Float = 0
    var capOn: Float = 0
    var capY: Float = 1
    var capZ: Float = 1
    var imgMean: Float = 0.5
    var imgBlack: Float = 0.02
    var imgWhite: Float = 0.98
    var imgChroma: Float = 0.1
    var hslAny: Float = 0
    var hdr: Float = 0
    var bodyK: Float = 1
    var hdrAmt: Float = 1
    var curveOn: Float = 0
    var blurScale: Float = 0
    var grainLod: Float = 0
    var grainGain: Float = 1
    var grainScale: Float = 1
    var refLong: Float = 4032
    var outW: Float = 1, outH: Float = 1
    var m0: Float = 1, m1: Float = 0, m2: Float = 0, m3: Float = 1
    var offX: Float = 0, offY: Float = 0
    var skinGain: Float = 1
    var dzGrainLod: Float = 0, dzGrainGain: Float = 1
    var dustLod: Float = 0
    var canvasW: Float = 0, canvasH: Float = 0
    var ftw0: Float = 1, ftw1: Float = 1, ftw2: Float = 1, frOn: Float = 0
    var frEdge: Float = 0, ftc0: Float = 1, ftc1: Float = 0.6, ftc2: Float = 0.15
    var r0: Float = 0
    var r1: Float = 0, r2: Float = 0, r3: Float = 0, r4: Float = 0, r5: Float = 0, r6: Float = 0, r7: Float = 0
    var mnX: Float = 0, mnY: Float = 0, mnR: Float = 0, mnT: Float = 0, mnK: Float = 1, mnMid: Float = 1, mnLow: Float = 0, mnHalo: Float = 0      // la luna (Moon.numbers)
    var mnDim: Float = 0, mnZone: Float = 0
    var mnA0: Float = 0, mnA1: Float = 0, mnA2: Float = 0, mnB0: Float = 0, mnB1: Float = 0, mnB2: Float = 0, mnC0: Float = 0, mnC1: Float = 0, mnC2: Float = 0
    var mnD0: Float = 0, mnD1: Float = 0, mnD2: Float = 0, mnE0: Float = 0, mnE1: Float = 0, mnE2: Float = 0
    var mnG0: Float = 0, mnG1: Float = 0, mnG2: Float = 0, mnGR: Float = 0, mnGG: Float = 0, mnGB: Float = 0
    var mnOut: Float = 0, mnAdd: Float = 0, mnWide: Float = 1, mnHR: Float = 0, mnHG: Float = 0, mnHB: Float = 0
    var mnLitX: Float = 0, mnLitY: Float = 0, mnLitR: Float = 1
}

struct ImageStats {
    var mean: Float = 0.5
    var black: Float = 0.02
    var white: Float = 0.98
    var chroma: Float = 0.1

    static func compute(rgba: [UInt8]) -> ImageStats {
        let n = rgba.count / 4
        guard n > 0 else { return ImageStats() }
        var hist = [Int](repeating: 0, count: 256)
        var sum: Float = 0, chr: Float = 0
        for i in 0..<n {
            let r = Float(rgba[i * 4]) / 255, g = Float(rgba[i * 4 + 1]) / 255, b = Float(rgba[i * 4 + 2]) / 255
            let l = 0.2126 * r + 0.7152 * g + 0.0722 * b
            sum += l
            hist[min(255, Int((l * 255).rounded()))] += 1
            chr += ((r - l) * (r - l) + (g - l) * (g - l) + (b - l) * (b - l)).squareRoot()
        }
        func pct(_ q: Float) -> Float {
            var a = 0
            for i in 0..<256 { a += hist[i]; if Float(a) >= q * Float(n) { return Float(i) / 255 } }
            return 1
        }
        return ImageStats(mean: sum / Float(n), black: pct(0.02), white: pct(0.98), chroma: chr / Float(n))
    }
}

enum EngineError: LocalizedError {
    case msg(String)
    var errorDescription: String? { if case .msg(let m) = self { return m }; return nil }
}

/// Texturas y valores opcionales del revelado (Dream, piel, marco).
struct RunExtras {
    var dzGrain: GrainParams? = nil
    var skinGain: Float = 1
    var dream: MTLTexture? = nil
    var frameText: FrameTextInfo? = nil
    var frameOn = false
    var frameEdge = false
    var layers: LayerRun? = nil
    var mask: MTLTexture? = nil       // pincel (aclarar / oscurecer / piel)
    var maskOn: Float = 0             // 1 = aplica la máscara; 2 = enseña las zonas pintadas (solo en pantalla)
    var skinReg: Float = 0            // 1 = la piel está marcada a mano: el tono de piel solo actúa ahí
    var person: MTLTexture? = nil     // máscara de persona de la foto (doble exposición «Relleno»)
    var wide = false                  // colores vivos (P3): devuelve al final la parte del color que no cabe en sRGB
    var baseP3 = false                // la base del HEIC HDR sale ya en P3 (8 bits)
    var moon: [Float]? = nil          // la luna de la foto y cómo dejarla con este filtro (Moon.numbers)
    var hdrK: Float = 1               // cuánto del brillo extra del HDR se aplica (en pantalla, lo que ella puede dar; al guardar, todo)
}

/// Dónde cae la salida dentro de la foto: tamaño del recorte y matriz de giro/volteo (en píxeles de la textura de entrada).
struct Placement {
    var w: Int
    var h: Int
    var cw: Int = 0      // lienzo (con marco «Bordes iguales» es mayor que el recorte)
    var ch: Int = 0
    var refLong: Float = 0   // lado largo del recorte en píxeles de la foto completa (tamaño y fuerza del grano)
    var m: (Float, Float, Float, Float)
    var ox: Float
    var oy: Float
}

/// Motor: Core Image para abrir y escribir archivos, un sombreador Metal propio para el revelado.
final class ImageEngine {
    static let shared = ImageEngine()

    let device: MTLDevice
    let queue: MTLCommandQueue
    let context: CIContext
    let displayP3 = CGColorSpace(name: CGColorSpace.displayP3)!
    let extSRGB = CGColorSpace(name: CGColorSpace.extendedSRGB)!
    let srgb = CGColorSpace(name: CGColorSpace.sRGB)!
    let extLinearSRGB = CGColorSpace(name: CGColorSpace.extendedLinearSRGB)!
    private(set) var cache: CVMetalTextureCache?
    private(set) var pipeline: MTLComputePipelineState?
    private(set) var stackPipe: MTLComputePipelineState?      // capas (nil con un contenido descargado anterior a la 0.39: no se pintan)
    private(set) var initError: String?
    fileprivate var dummy2D: MTLTexture?
    private var dummy3D: MTLTexture?
    private var dummyArr: MTLTexture?
    private(set) var identityCurve = [Float](repeating: 0, count: 768)

    private init() {
        let dev = MTLCreateSystemDefaultDevice()!
        device = dev
        queue = dev.makeCommandQueue()!
        context = CIContext(mtlCommandQueue: queue, options: [
            .workingColorSpace: CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)!,
            .workingFormat: CIFormat.RGBAh,
            .cacheIntermediates: false
        ])
        var c: CVMetalTextureCache?
        CVMetalTextureCacheCreate(kCFAllocatorDefault, nil, dev, nil, &c)
        cache = c
        if cache == nil { initError = "No se pudo crear la caché de texturas" }
        if let lib = AppContent.library("develop", device: dev), let fn = lib.makeFunction(name: "develop") {
            do { pipeline = try dev.makeComputePipelineState(function: fn) }
            catch { initError = "Sombreador: \(error.localizedDescription)" }
            if let f2 = lib.makeFunction(name: "capas") { stackPipe = try? dev.makeComputePipelineState(function: f2) }
        } else { initError = "No se encontró el sombreador Metal" }
        let d2 = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba16Float, width: 1, height: 1, mipmapped: false)
        d2.usage = [.shaderRead, .shaderWrite]
        dummy2D = dev.makeTexture(descriptor: d2)
        let d3 = MTLTextureDescriptor()
        d3.textureType = .type3D; d3.pixelFormat = .rgba8Unorm; d3.width = 1; d3.height = 1; d3.depth = 1; d3.usage = .shaderRead
        dummy3D = dev.makeTexture(descriptor: d3)
        dummyArr = DreamBaker.makePlaceholder(device: dev)
        for ch in 0..<3 { for i in 0..<256 { identityCurve[ch * 256 + i] = Float(i) / 255 } }
    }

    func makeImage(_ w: Int, _ h: Int, eightBit: Bool = false) -> GPUImage? {
        guard let c = cache else { return nil }
        return GPUImage(width: w, height: h, cache: c, eightBit: eightBit)
    }

    /// Suelta cachés de Core Image y de texturas tras un trabajo grande (exportar, miniaturas de la galería).
    func trim() {
        context.clearCaches()
        if let c = cache { CVMetalTextureCacheFlush(c, 0) }
    }

    /// Pinta una imagen de Core Image (reescalada si hace falta) dentro de una GPUImage, en sRGB extendido.
    func render(_ img: CIImage, into g: GPUImage) {
        let e = img.extent
        var im = img.transformed(by: CGAffineTransform(translationX: -e.minX, y: -e.minY))
        if Int(e.width.rounded()) != g.width || Int(e.height.rounded()) != g.height {
            let f = CIFilter.lanczosScaleTransform()
            f.inputImage = im
            f.scale = Float(Double(g.height) / Double(e.height))
            f.aspectRatio = Float((Double(g.width) / Double(e.width)) / (Double(g.height) / Double(e.height)))
            im = f.outputImage ?? im
        }
        context.render(im, to: g.pixelBuffer, bounds: CGRect(x: 0, y: 0, width: g.width, height: g.height), colorSpace: extSRGB)
    }

    /// La imagen reducida a w × h en RGBA de 8 bits (sRGB), con la fila 0 arriba, como las texturas del sombreador.
    func pixels(_ img: CIImage, _ w: Int, _ h: Int) -> [UInt8]? {
        guard let g = makeImage(w, h, eightBit: true) else { return nil }
        render(img, into: g)
        CVPixelBufferLockBaseAddress(g.pixelBuffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(g.pixelBuffer, .readOnly) }
        guard let p = CVPixelBufferGetBaseAddress(g.pixelBuffer)?.assumingMemoryBound(to: UInt8.self) else { return nil }
        let row = CVPixelBufferGetBytesPerRow(g.pixelBuffer)
        var o = [UInt8](repeating: 255, count: w * h * 4)
        for y in 0..<h {
            for x in 0..<w {
                let i = y * row + x * 4, k = (y * w + x) * 4
                o[k] = p[i + 2]; o[k + 1] = p[i + 1]; o[k + 2] = p[i]      // BGRA
            }
        }
        return o
    }

    /// Ejecuta el revelado. Con `hdr` escribe `base` y `hdrOut`; si no, `out`.
    func run(src: GPUImage, blur: MTLTexture, lut: MTLTexture?, edit: Edit, stats: ImageStats,
             out: GPUImage?, base: GPUImage?, hdrOut: GPUImage?, hdr: Bool, grain: GrainParams?, fullLong: Float, place: Placement,
             cap: (Float, Float, Float) = (0, 1, 1), extras: RunExtras = RunExtras()) throws {
        guard let pipe = pipeline, let cb = queue.makeCommandBuffer(), let enc = cb.makeComputeCommandEncoder(),
              let d2 = dummy2D, let d3 = dummy3D else { throw EngineError.msg(initError ?? "Motor no disponible") }
        var x = Extra()
        x.lutAmt = lut != nil ? edit.strength : 0
        x.capOn = cap.0; x.capY = cap.1; x.capZ = cap.2
        x.imgMean = stats.mean; x.imgBlack = stats.black; x.imgWhite = stats.white; x.imgChroma = stats.chroma
        x.hslAny = edit.hslAny ? 1 : 0
        x.hdr = hdr ? 1 : 0
        let longSide = Float(max(src.width, src.height)), blurLong = Float(max(blur.width, blur.height))
        x.blurScale = log2(longSide / blurLong)      // puede ser negativo (miniaturas): el sombreador ya acota el nivel
        x.outW = Float(place.w); x.outH = Float(place.h)
        x.m0 = place.m.0; x.m1 = place.m.1; x.m2 = place.m.2; x.m3 = place.m.3
        x.offX = place.ox; x.offY = place.oy
        x.refLong = place.refLong > 0 ? place.refLong : fullLong
        x.grainScale = fullLong / longSide
        if let g = grain { x.grainLod = g.lod; x.grainGain = g.gain }
        var curve = identityCurve
        if !edit.curves.isIdentity { curve = edit.curves.table(); x.curveOn = 1 }
        enc.setComputePipelineState(pipe)
        enc.setTexture(grain?.texture ?? d2, index: 6)
        var dust: MTLTexture? = nil
        if edit[P.dust] > 0 { dust = DustTexture.shared.texture(seed: edit[P.dustSeed], device: device, queue: queue) }
        enc.setTexture(dust ?? d2, index: 7)
        x.dustLod = max(0, log2(Float(DustMap.size) / Float(max(place.w, place.h))))       // también para las capas de polvo
        enc.setTexture(extras.dzGrain?.texture ?? d2, index: 8)
        if let g = extras.dzGrain { x.dzGrainLod = g.lod; x.dzGrainGain = g.gain }
        x.skinGain = extras.skinGain
        enc.setTexture(extras.dream ?? dummyArr, index: 9)
        enc.setTexture(extras.frameText?.texture ?? d2, index: 10)
        if extras.frameOn {
            x.frOn = 1
            x.canvasW = Float(place.cw); x.canvasH = Float(place.ch)
            x.frEdge = extras.frameEdge ? 1 : 0
            if let ft = extras.frameText {
                x.ftw0 = ft.widths.x; x.ftw1 = ft.widths.y; x.ftw2 = ft.widths.z
                x.ftc0 = ft.color.x; x.ftc1 = ft.color.y; x.ftc2 = ft.color.z
            }
        }
        x.r0 = extras.dream != nil ? 1 : 0
        x.r1 = extras.maskOn; x.r2 = extras.skinReg
        x.r4 = extras.wide ? 1 : 0; x.r5 = extras.baseP3 ? 1 : 0; x.r6 = 1 - extras.hdrK
        if let m = extras.moon, m.count == Moon.count {
            // los números de la luna van seguidos, en el mismo orden que los da Moon.numbers, al final de la estructura
            withUnsafeMutableBytes(of: &x) { raw in
                let at = MemoryLayout<Extra>.offset(of: \Extra.mnX)!
                m.withUnsafeBytes { raw.baseAddress!.advanced(by: at).copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
            }
        }
        enc.setTexture(extras.mask ?? d2, index: 15)
        enc.setTexture(extras.person ?? d2, index: 16)
        x.r3 = extras.person != nil ? 1 : 0
        enc.setTexture(src.texture, index: 0)
        enc.setTexture(blur, index: 1)
        enc.setTexture(lut ?? d3, index: 2)
        enc.setTexture(out?.texture ?? d2, index: 3)
        enc.setTexture(base?.texture ?? d2, index: 4)
        enc.setTexture(hdrOut?.texture ?? d2, index: 5)
        edit.v.withUnsafeBufferPointer { enc.setBytes($0.baseAddress!, length: $0.count * MemoryLayout<Float>.stride, index: 0) }
        enc.setBytes(&x, length: MemoryLayout<Extra>.stride, index: 1)
        curve.withUnsafeBufferPointer { enc.setBytes($0.baseAddress!, length: $0.count * MemoryLayout<Float>.stride, index: 2) }
        // capas: 68 números (ver LayerRun) y hasta 4 texturas
        let ly = extras.layers ?? LayerRun()
        ly.u.withUnsafeBufferPointer { enc.setBytes($0.baseAddress!, length: $0.count * MemoryLayout<Float>.stride, index: 3) }
        for i in 0..<4 { enc.setTexture(ly.tex[i] ?? d2, index: 11 + i) }
        // curva de la base del HDR según el filtro (medida en VSCO)
        let hb = HdrBase.knots(for: edit)
        hb.withUnsafeBufferPointer { enc.setBytes($0.baseAddress!, length: $0.count * MemoryLayout<Float>.stride, index: 4) }
        let tg = MTLSize(width: 16, height: 16, depth: 1)
        enc.dispatchThreads(MTLSize(width: max(place.cw, place.w), height: max(place.ch, place.h), depth: 1), threadsPerThreadgroup: tg)
        enc.endEncoding()
        cb.commit()
        cb.waitUntilCompleted()
        if let e = cb.error { throw EngineError.msg("Metal: \(e.localizedDescription)") }
    }
}

/// Mismo orden que `Stack` en Develop.metal (todo Float).
struct StackUniforms {
    var outW: Float = 1, outH: Float = 1, canvasW: Float = 1, canvasH: Float = 1
    var frOn: Float = 0, frEdge: Float = 0, hdr: Float = 0, p3: Float = 0
    var ftw0: Float = 0, ftw1: Float = 0, ftw2: Float = 0, dustLod: Float = 0
    var ftc0: Float = 0, ftc1: Float = 0, ftc2: Float = 0, r0: Float = 0
}

extension ImageEngine {
    /// Pone las capas encima de un resultado ya terminado (`inp`, y `hdrIn` si es HDR). `p3`: la salida va en P3 (la base del HEIC).
    func stack(_ run: LayerRun, edit: Edit, place: Placement, extras: RunExtras, inp: GPUImage, hdrIn: GPUImage?, out: GPUImage, hdrOut: GPUImage?, p3: Bool) throws {
        guard let pipe = stackPipe, let cb = queue.makeCommandBuffer(), let enc = cb.makeComputeCommandEncoder() else { throw EngineError.msg("Motor no disponible") }
        var x = StackUniforms()
        x.outW = Float(place.w); x.outH = Float(place.h)
        x.canvasW = Float(place.cw); x.canvasH = Float(place.ch)
        x.hdr = hdrIn != nil && hdrOut != nil ? 1 : 0
        x.p3 = p3 ? 1 : 0
        x.dustLod = max(0, log2(Float(DustMap.size) / Float(max(place.w, place.h))))
        if extras.frameOn {
            x.frOn = 1
            if let ft = extras.frameText {
                x.ftw0 = ft.widths.x; x.ftw1 = ft.widths.y; x.ftw2 = ft.widths.z
                x.ftc0 = ft.color.x; x.ftc1 = ft.color.y; x.ftc2 = ft.color.z
            }
        }
        enc.setComputePipelineState(pipe)
        let ts: [MTLTexture?] = [inp.texture, hdrIn?.texture, out.texture, hdrOut?.texture, run.tex[0], run.tex[1], run.tex[2], run.tex[3], extras.frameText?.texture]
        for (i, t) in ts.enumerated() { enc.setTexture(t ?? dummy2D, index: i) }
        edit.v.withUnsafeBufferPointer { enc.setBytes($0.baseAddress!, length: $0.count * MemoryLayout<Float>.stride, index: 0) }
        enc.setBytes(&x, length: MemoryLayout<StackUniforms>.stride, index: 1)
        run.u.withUnsafeBufferPointer { enc.setBytes($0.baseAddress!, length: $0.count * MemoryLayout<Float>.stride, index: 2) }
        enc.dispatchThreads(MTLSize(width: out.width, height: out.height, depth: 1), threadsPerThreadgroup: MTLSize(width: 16, height: 16, depth: 1))
        enc.endEncoding()
        cb.commit()
        cb.waitUntilCompleted()
        if let e = cb.error { throw EngineError.msg("Metal: \(e.localizedDescription)") }
    }
}

/// Una foto abierta: original de Core Image, copia reducida para la vista previa y textura de desenfoque.
final class DevelopSession {
    let engine = ImageEngine.shared
    let source: CIImage
    let width: Int
    let height: Int
    let stats: ImageStats
    private let proxyIn: GPUImage
    private let blurTex: MTLTexture
    private var outs: [GPUImage] = []
    private var outKey = ""
    private var outIdx = 0
    private let grainBaker = GrainBaker()
    private let capGrainBaker = GrainBaker()        // el grano de las capas de filtro (no pisa el de la foto)
    private var capLooks: [UUID: (edit: Edit, w: Int, h: Int, img: GPUImage)] = [:]      // capas de filtro ya reveladas (vista previa)
    private var capTemps: [GPUImage?] = [nil, nil]                                       // lo que hay debajo de las capas (vista previa)
    private let lock = NSRecursiveLock()          // la vista previa, las miniaturas y la exportación no se pisan
    private var thumbIn: GPUImage?
    private let dzGrainBaker = GrainBaker(seed: 7, mMin: 0.12)
    private let dreamBaker = DreamBaker()
    private let thumbDreamBaker = DreamBaker()      // las miniaturas no pisan las capas de Dream de la vista previa
    var skinGain: Float = 1
    var mask: BrushMask?                          // pincel de la foto (en el sistema de la foto original)
    var maskView = false                          // pantalla: enseñar las zonas pintadas
    var previewNoFrame = false                    // pantalla: sin marco (con el pincel abierto, como en la web)
    var fileName: String?                         // IMG_1234: número de fotograma en los marcos de película
    private lazy var styleFX = StyleFX(device: engine.device, queue: engine.queue)
    private var fxPre: GPUImage?                  // revelado sin el look nuevo (vista previa)
    private var personTex: MTLTexture?
    private var personDone = false
    private var indoor = false                    // interior: lo de debajo del sujeto no es cielo

    /// Máscara de persona de la foto (Vision), una vez por foto.
    func personMask() -> MTLTexture? {
        if !personDone {
            personDone = true
            let img = CIImage(cvPixelBuffer: proxyIn.pixelBuffer, options: [.colorSpace: engine.extSRGB])
            personTex = PersonMask.make(from: img, context: engine.context, device: engine.device)
            indoor = PersonMask.isIndoor(img, context: engine.context)
        }
        return personTex
    }

    /// Look nuevo (Dream, Impreso 70) si está elegido y este iPhone puede aplicarlo.
    private func fxKind(_ edit: Edit) -> StyleFXKind? {
        guard let k = StyleFXKind.from(edit.filterId), styleFX.ready else { return nil }
        return k
    }

    private func fxPlace(_ pl: Placement, src: GPUImage, edit: Edit, frame: Bool) -> FXPlace {
        FXPlace(outW: Float(pl.w), outH: Float(pl.h), offX: pl.ox, offY: pl.oy, srcW: Float(src.width), srcH: Float(src.height),
                m: pl.m, frame: frame)
    }

    /// Aplica el look nuevo sobre `pre` (el revelado) y lo escribe en `dst` (y en `hdr`, en lineal).
    private func applyFX(_ kind: StyleFXKind, edit: Edit, pre: GPUImage, dst: MTLTexture, hdr: MTLTexture?, place: FXPlace,
                         scale: Double, hdrK: Float = 1) throws {
        let sil: Float = kind.isDream ? edit.fxSil : 0
        let person: MTLTexture? = (!kind.isDream || sil > 0 || edit.fxSharp > 0) ? personMask() : nil       // Impreso lo usa para no pintar cielo encima de nadie
        var ug: FXUserGrain?
        if let g = grain(for: edit, scale: scale) {
            ug = FXUserGrain(texture: g.texture, amt: edit[P.grain], color: edit[P.grainColor], sh: edit[P.grainShadow], mid: edit[P.grainMid],
                             hi: edit[P.grainHigh], lod: g.lod, gain: g.gain, scale: Float(1 / max(scale, 1e-6)),
                             ampL: min(2.5, max(0.5, pow(cropLong(edit) / 4032, -0.33))))
        }
        try styleFX.apply(kind: kind, strength: edit.strength, sil: sil, blurAmt: edit.fxBlur, sharp: edit.fxSharp, pal: edit.fxPal, noise: edit.fxGrain, person: person, photo: proxyIn.texture, softened: softened(edit), indoor: indoor,
                          place: place, pre: pre.texture, dst: dst, hdr: hdr, userGrain: ug, hdrK: hdrK)
    }

    /// Cuánto desenfoca ya el «Desenfoque» de Dream antes del look (σ en fracción del ancho): el cielo y el borde del sujeto se
    /// desenfocan lo mismo, para que nada quede recortado.
    private func softened(_ e: Edit) -> Float {
        guard e[P.dzBlur] > 0 else { return 0 }
        let r = e.geo.resolved(Float(width), Float(height), showAll: false)
        return min(0.08, 0.045 * e[P.dzBlur] * fullLong / max(1, r.w))
    }

    /// Con los looks nuevos el grano del usuario no entra en el revelado previo: se pone después, encima del look.
    private func noGrain(_ e: Edit) -> Edit {
        var x = e
        x[P.grain] = 0
        return x
    }

    private func previewPre(_ w: Int, _ h: Int) -> GPUImage? {
        if let p = fxPre, p.width == w, p.height == h { return p }
        fxPre = engine.makeImage(w, h)
        return fxPre
    }

    init?(image: CIImage) {
        let e = image.extent
        guard e.width >= 1, e.height >= 1, e.width.isFinite, e.height.isFinite else { return nil }
        let eng = ImageEngine.shared
        let moved = image.transformed(by: CGAffineTransform(translationX: -e.minX, y: -e.minY))
        let w0 = Int(e.width.rounded()), h0 = Int(e.height.rounded())
        source = moved
        width = w0; height = h0
        let long = Double(max(w0, h0))
        func size(_ maxSide: Double) -> (Int, Int) {
            let k = min(1.0, maxSide / long)
            return (max(1, Int((Double(w0) * k).rounded())), max(1, Int((Double(h0) * k).rounded())))
        }
        let (pw, ph) = size(2048)
        guard let pin = eng.makeImage(pw, ph) else { return nil }
        eng.render(moved, into: pin)
        proxyIn = pin
        let (bw, bh) = size(1024)
        guard let small = eng.makeImage(bw, bh) else { return nil }
        let proxyCI = CIImage(cvPixelBuffer: pin.pixelBuffer, options: [.colorSpace: eng.extSRGB])
        eng.render(proxyCI, into: small)
        let desc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba16Float, width: bw, height: bh, mipmapped: true)
        desc.usage = [.shaderRead, .shaderWrite, .renderTarget]
        guard let bt = eng.device.makeTexture(descriptor: desc), let cb = eng.queue.makeCommandBuffer(),
              let blit = cb.makeBlitCommandEncoder() else { return nil }
        blit.copy(from: small.texture, sourceSlice: 0, sourceLevel: 0, sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
                  sourceSize: MTLSize(width: bw, height: bh, depth: 1), to: bt, destinationSlice: 0, destinationLevel: 0,
                  destinationOrigin: MTLOrigin(x: 0, y: 0, z: 0))
        blit.generateMipmaps(for: bt)
        blit.endEncoding()
        cb.commit()
        cb.waitUntilCompleted()
        blurTex = bt
        // estadísticas de la foto original (96 px de lado largo)
        let k = 96.0 / long
        let sw = max(1, Int((Double(w0) * k).rounded())), sh = max(1, Int((Double(h0) * k).rounded()))
        var buf = [UInt8](repeating: 0, count: sw * sh * 4)
        let f = CIFilter.lanczosScaleTransform()
        let pe = proxyCI.extent
        f.inputImage = proxyCI
        f.scale = Float(Double(sh) / Double(pe.height))
        f.aspectRatio = Float((Double(sw) / Double(pe.width)) / (Double(sh) / Double(pe.height)))
        let tiny = f.outputImage ?? proxyCI
        eng.context.render(tiny, toBitmap: &buf, rowBytes: sw * 4, bounds: CGRect(x: 0, y: 0, width: sw, height: sh),
                           format: .RGBA8, colorSpace: eng.srgb)
        stats = ImageStats.compute(rgba: buf)
        skinGain = SkinStats.gain(rgba: buf, width: sw, height: sh)
        _ = pw; _ = ph
    }

    private func lut(for edit: Edit) -> MTLTexture? {
        guard let id = edit.filterId else { return nil }
        return FilterLibrary.shared.texture(for: id, char: edit.fChar, warm: edit.fWarm, device: engine.device)
    }

    // MARK: la luna

    private var moon: Moon?
    private var moonDone = false
    private var tapped: (at: [Float], moon: Moon?)?    // la que ha señalado el usuario
    private var moonFits: [String: Moon.Fit] = [:]     // por filtro, con su intensidad, su Carácter y su Calidez

    private func moonPixels(_ side: Int) -> (px: [UInt8], w: Int, h: Int)? {
        let k = min(1, Double(side) / Double(max(width, height)))
        let w = max(1, Int((Double(width) * k).rounded())), h = max(1, Int((Double(height) * k).rounded()))
        guard let px = engine.pixels(CIImage(cvPixelBuffer: proxyIn.pixelBuffer, options: [.colorSpace: engine.extSRGB]), w, h) else { return nil }
        return (px, w, h)
    }

    /// La luna que encuentra la app (si hay): se busca una vez por foto.
    func findMoon() -> Moon? {
        if moonDone { return moon }
        moonDone = true
        guard let p = moonPixels(Moon.side) else { return nil }
        moon = Moon.find(rgba: p.px, width: p.w, height: p.h)
        return moon
    }

    /// La que hay donde se toca. Si es la misma que ya veía la app, no hace falta apuntar el sitio (`at` vacío).
    func tapMoon(_ x: Float, _ y: Float) -> (moon: Moon, at: [Float])? {
        lock.lock(); defer { lock.unlock() }
        let at = [(x * 10_000).rounded() / 10_000, (y * 10_000).rounded() / 10_000]
        if let f = findMoon(), covers(f, at[0], at[1]) { return (f, []) }
        var e = Edit()
        e.moonAt = at
        return moon(for: e).map { ($0, at) }
    }

    private func covers(_ m: Moon, _ x: Float, _ y: Float) -> Bool {
        let dx = (m.x - x) * Float(width), dy = (m.y - y) * Float(height)
        return (dx * dx + dy * dy).squareRoot() < 1.25 * m.r * fullLong
    }

    /// La luna de esta edición: la que ha señalado el usuario o, si no ha señalado ninguna, la que encuentra la app.
    private func moon(for edit: Edit) -> Moon? {
        guard edit.moonAt.count == 2 else { return findMoon() }
        if let t = tapped, t.at == edit.moonAt { return t.moon }
        let m = moonPixels(Moon.tapSide).flatMap { Moon.at(rgba: $0.px, width: $0.w, height: $0.h, tx: edit.moonAt[0], ty: edit.moonAt[1]) }
        tapped = (edit.moonAt, m)
        moonFits = [:]
        return m
    }

    /// Para la herramienta «Luna» (fuera del hilo principal): dónde está la luna de esta edición, si hay.
    func whereMoon(_ edit: Edit) -> Moon? {
        lock.lock(); defer { lock.unlock() }
        return moon(for: edit)
    }

    /// Los números de la luna para el sombreador (nil si no hay luna, si sus controles están a 0 o si es una doble exposición).
    private func moonFit(_ edit: Edit) -> [Float]? {
        let value = edit.moonValue
        guard value > 0 || edit.moonGlow > 0, !edit.layers.contains(where: { $0.isTake && $0.vis }), let m = moon(for: edit) else { return nil }
        var table: [UInt8]?
        let mix = min(max(edit.strength, 0), 1)
        if mix > 0, let t = lut(for: edit), t.width == 25 {
            var px = [UInt8](repeating: 0, count: 25 * 25 * 25 * 4)
            t.getBytes(&px, bytesPerRow: 25 * 4, bytesPerImage: 25 * 25 * 4, from: MTLRegionMake3D(0, 0, 0, 25, 25, 25), mipmapLevel: 0, slice: 0)
            table = px
        }
        let own = edit.moonAt.map { "\($0)" }.joined(separator: ",")
        let key = table == nil ? own : "\(edit.filterId ?? "")|\((mix * 120).rounded())|\((edit.fChar * 10).rounded())|\((edit.fWarm * 10).rounded())|\(own)"
        let f: Moon.Fit
        if let k = moonFits[key] { f = k } else {
            f = m.fit(table: table, mix: mix)
            if moonFits.count > 300 { moonFits = [:] }
            moonFits[key] = f
        }
        return m.numbers(f, value: value, size: edit.moonSize, glow: edit.moonGlow, table: table, mix: mix)
    }

    private var fullLong: Float { Float(max(width, height)) }

    /// Lado largo del recorte a tamaño completo: el grano se mide sobre la foto que sale, como en la web.
    private func cropLong(_ edit: Edit) -> Float {
        let r = edit.geo.resolved(Float(width), Float(height), showAll: false)
        return max(1, max(r.w, r.h))
    }

    /// Textura de grano para esta edición (nil si no hay grano). `scale` = tamaño de la vista / tamaño de la foto.
    private func grain(for edit: Edit, scale: Double, cap: Bool = false) -> GrainParams? {
        let baker = cap ? capGrainBaker : grainBaker
        guard edit[P.grain] > 0, let t = baker.ensure(size: edit[P.grainSize], rough: edit[P.grainRough], soft: edit[P.grainSoft],
                                                      clump: edit[P.grainClump], outlier: edit[P.grainOutlier], long: cropLong(edit)) else { return nil }
        let lg = baker.lodGain(scale: scale)
        return GrainParams(texture: t, lod: lg.lod, gain: lg.gain)
    }

    /// Tamaño y colocación de la salida para una textura de entrada `scale` veces la foto completa.
    /// Texturas extra para esta edición (grano de Dream, piel…). `scale` = tamaño de la vista / tamaño de la foto.
    private func extras(for edit: Edit, scale: Double, props: [String: Any] = [:], showAll: Bool = false, preview: Bool = false,
                        forThumb: Bool = false, wide: Bool = false, baseP3: Bool = false) -> RunExtras {
        var r = RunExtras()
        r.wide = wide; r.baseP3 = baseP3
        r.moon = moonFit(edit)
        r.frameOn = FrameCanvas.isOn(edit, enabled: !showAll && !(preview && previewNoFrame))
        if Features.brush, !forThumb, let m = mask, m.any || (preview && maskView) {      // las miniaturas de filtros no llevan el pincel
            r.mask = m.texture(device: engine.device)
            r.maskOn = preview && maskView ? 2 : 1
            r.skinReg = m.anyS ? 1 : 0
        }
        r.frameEdge = preview
        if r.frameOn {
            r.frameText = FrameText.make(edit: edit, props: props, fileName: fileName, fileDate: nil, device: engine.device, queue: engine.queue)
        }
        r.skinGain = skinGain
        if edit.layers.contains(where: { $0.isTake && $0.blend == 22 && $0.vis }) { r.person = personMask() }
        // aquí entran solo las tomas de la doble exposición: las capas se ponen después, encima del resultado (`addCaps`)
        let lys = edit.layers.filter { $0.isTake }
        if !lys.isEmpty && !showAll { r.layers = LayerRun.make(lys, device: engine.device, queue: engine.queue) }
        r.dream = (forThumb ? thumbDreamBaker : dreamBaker).ensure(edit: edit, source: blurTex, fullW: width, fullH: height)
        if edit[P.dzGrain] > 0 {
            let gm = edit[P.dzGrainMode] < 0.5 ? 2 : Int(edit[P.dzGrainMode].rounded())
            let k: Float = gm == 3 ? 1.1 : (gm == 1 ? 0.9 : 1)
            if let t = dzGrainBaker.ensure(size: edit[P.dzGrainSize] * k * 3.06, rough: 0.75, soft: 0, clump: 0, outlier: 0, long: cropLong(edit)) {
                let lg = dzGrainBaker.lodGain(scale: scale)
                r.dzGrain = GrainParams(texture: t, lod: lg.lod, gain: lg.gain)
            }
        }
        return r
    }

    func placement(_ edit: Edit, scale sc: Float, showAll: Bool, noFrame: Bool = false) -> Placement {
        let r = edit.geo.resolved(Float(width), Float(height), showAll: showAll)
        let w = max(1, Int((r.w * sc).rounded())), h = max(1, Int((r.h * sc).rounded()))
        let cv = FrameCanvas.size(edit: edit, outW: w, outH: h, enabled: !showAll && !noFrame)
        var pl = Placement(w: w, h: h, cw: cv.w, ch: cv.h, m: edit.geo.matrix, ox: r.ox * sc, oy: r.oy * sc)
        pl.refLong = cropLong(edit)
        return pl
    }

    /// Tamaño de la foto con el encuadre y el recorte aplicados (para la información de la pantalla).
    func outputSize(_ edit: Edit) -> (Int, Int) {
        let p = placement(edit, scale: 1, showAll: false)
        return (p.cw, p.ch)
    }

    /// Pool de salidas de la vista previa (6 = 3 pares base/HDR), se rehace si cambia el tamaño.
    /// Salidas de la vista previa: 4 en rotación (el lienzo puede estar pintando la anterior); en HDR, pares base/HDR.
    private func previewOuts(_ w: Int, _ h: Int, hdr: Bool) -> (GPUImage, GPUImage?)? {
        let key = "\(w)x\(h)x\(hdr)"
        if key != outKey {
            outs = []
            outKey = ""
            let n = hdr ? 6 : 4
            for _ in 0..<n { if let o = engine.makeImage(w, h) { outs.append(o) } }
            guard outs.count == n else { outs = []; return nil }     // sin memoria: se vuelve a intentar la próxima vez
            outKey = key
        }
        if hdr {
            let k = outIdx % 3
            outIdx += 1
            return (outs[k * 2], outs[k * 2 + 1])
        }
        let o = outs[outIdx % outs.count]
        outIdx += 1
        return (o, nil)
    }

    /// Vista previa rápida (sobre la copia reducida). `showAll` = encuadre completo (Recortar); `hdr` = imagen HDR (lineal extendida).
    /// `hdrK`: cuánto del brillo extra puede dar la pantalla ahora mismo (0…1), como hace Fotos.
    func preview(_ edit0: Edit, showAll: Bool = false, hdr: Bool = false, props: [String: Any] = [:], hdrBase: Bool = false, hdrK: Float = 1) throws -> CIImage {
        lock.lock(); defer { lock.unlock() }
        let ef = LookLibrary.render(edit0)
        let edit = ef.edit
        let sc = Float(proxyIn.width) / Float(width)
        let pl = placement(edit, scale: sc, showAll: showAll, noFrame: previewNoFrame)
        guard let (o1, o2opt) = previewOuts(pl.cw, pl.ch, hdr: hdr) else { throw EngineError.msg("Sin memoria para la vista previa") }
        let zs = Double(max(proxyIn.width, proxyIn.height)) / Double(max(width, height))
        let caps = showAll || engine.stackPipe == nil ? [] : edit0.layers.filter { $0.shows }
        let framed = FrameCanvas.isOn(edit, enabled: !showAll && !previewNoFrame)
        // con capas, lo de debajo se revela aparte y ellas lo escriben en la salida
        let d1 = caps.isEmpty ? o1 : (capTemp(0, pl.cw, pl.ch) ?? o1), d2 = hdr ? (caps.isEmpty ? o2opt : (capTemp(1, pl.cw, pl.ch) ?? o2opt)) : nil
        var ex = extras(for: edit, scale: zs, props: props, showAll: showAll, preview: true, wide: fxKind(edit) == nil)
        ex.hdrK = hdrK
        if let kind = fxKind(edit), let pre = previewPre(pl.cw, pl.ch) {
            try engine.run(src: proxyIn, blur: blurTex, lut: lut(for: edit), edit: noGrain(edit), stats: stats, out: pre, base: nil, hdrOut: nil, hdr: false,
                           grain: nil, fullLong: fullLong, place: pl, cap: ef.cap, extras: ex)
            try applyFX(kind, edit: edit, pre: pre, dst: d1.texture, hdr: d2?.texture, place: fxPlace(pl, src: proxyIn, edit: edit, frame: framed), scale: zs, hdrK: hdrK)
        } else {
            try engine.run(src: proxyIn, blur: blurTex, lut: lut(for: edit), edit: edit, stats: stats, out: hdr ? nil : d1, base: hdr ? d1 : nil, hdrOut: d2, hdr: hdr,
                           grain: grain(for: edit, scale: zs), fullLong: fullLong, place: pl, cap: ef.cap, extras: ex)
        }
        if d1 !== o1 {
            try addCaps(caps, over: edit0, effective: edit, src: proxyIn, scale: zs, place: pl, extras: ex, inp: d1, hdrIn: d2, out: o1, hdrOut: hdr ? o2opt : nil, p3: false, keep: true)
        } else if capLooks.count > 0 && caps.isEmpty { capLooks = [:] }
        if hdr && !hdrBase, let h = o2opt { return CIImage(cvPixelBuffer: h.pixelBuffer, options: [.colorSpace: engine.extLinearSRGB]) }
        return CIImage(cvPixelBuffer: o1.pixelBuffer, options: [.colorSpace: engine.extSRGB])
    }

    // MARK: capas

    /// Imagen de paso de la vista previa (se reutiliza mientras no cambie el tamaño).
    private func capTemp(_ k: Int, _ w: Int, _ h: Int) -> GPUImage? {
        if let t = capTemps[k], t.width == w, t.height == h { return t }
        capTemps[k] = engine.makeImage(w, h)
        return capTemps[k]
    }

    /// Lo que se ve en una capa de filtro: la misma foto, con tus ajustes, tu recorte y otro preajuste. Sin marco ni capas.
    private func capEdit(_ L: Layer, _ e: Edit) -> Edit {
        var x = e
        x.filterId = L.look
        x.strength = 1; x.fChar = 0; x.fWarm = 0
        x.fxSil = 0; x.fxBlur = 1; x.fxPal = 0; x.fxGrain = 1; x.fxSharp = StyleFXKind.startSharp(L.look)
        if LookLibrary.lookHasGrain(x) { x.fGrain = x[P.grain] > 0 ? 0 : 1 }
        x.layers = e.layers.filter { $0.isTake }
        x[P.frStyle] = 0
        return x
    }

    /// Pone las capas encima de un resultado ya terminado. `keep`: guarda las capas de filtro ya reveladas (mover la opacidad o la mezcla no
    /// las vuelve a revelar).
    private func addCaps(_ caps: [Layer], over e0: Edit, effective: Edit, src: GPUImage, scale: Double, place: Placement, extras ex: RunExtras,
                         inp: GPUImage, hdrIn: GPUImage?, out: GPUImage, hdrOut: GPUImage?, p3: Bool, keep: Bool) throws {
        var looks: [UUID: MTLTexture] = [:]
        var used: [UUID: (edit: Edit, w: Int, h: Int, img: GPUImage)] = [:]
        for L in caps where L.kind == .look {
            let e = capEdit(L, e0)
            if keep, let c = capLooks[L.id], c.edit == e, c.w == place.w, c.h == place.h {
                looks[L.id] = c.img.texture
                used[L.id] = c
                continue
            }
            // a tamaño completo, en 8 bits si la foto es enorme (una de 48 MP son 390 MB por imagen)
            guard let img = engine.makeImage(place.w, place.h, eightBit: place.w * place.h > 30_000_000) else { throw EngineError.msg("Sin memoria para las capas") }
            try renderCap(e, src: src, scale: scale, out: img, preview: keep)
            looks[L.id] = img.texture
            used[L.id] = (e, place.w, place.h, img)
        }
        capLooks = keep ? used : [:]
        let run = LayerRun.make(caps, device: engine.device, queue: engine.queue, looks: looks) ?? LayerRun()
        try engine.stack(run, edit: effective, place: place, extras: ex, inp: inp, hdrIn: hdrIn, out: out, hdrOut: hdrOut, p3: p3)
        withExtendedLifetime(used) {}
    }

    /// Revela una capa de filtro.
    private func renderCap(_ e0: Edit, src: GPUImage, scale: Double, out: GPUImage, preview: Bool) throws {
        let ef = LookLibrary.render(e0)
        let e = ef.edit
        let pl = placement(e, scale: Float(src.width) / Float(width), showAll: false, noFrame: true)
        let ex = extras(for: e, scale: scale, preview: preview, wide: fxKind(e) == nil)
        if let kind = fxKind(e) {
            guard let pre = engine.makeImage(pl.w, pl.h) else { throw EngineError.msg("Sin memoria para las capas") }
            try engine.run(src: src, blur: blurTex, lut: lut(for: e), edit: noGrain(e), stats: stats, out: pre, base: nil, hdrOut: nil, hdr: false,
                           grain: nil, fullLong: fullLong, place: pl, cap: ef.cap, extras: ex)
            try applyFX(kind, edit: e, pre: pre, dst: out.texture, hdr: nil, place: fxPlace(pl, src: src, edit: e, frame: false), scale: scale)
        } else {
            try engine.run(src: src, blur: blurTex, lut: lut(for: e), edit: e, stats: stats, out: out, base: nil, hdrOut: nil, hdr: false,
                           grain: grain(for: e, scale: scale, cap: true), fullLong: fullLong, place: pl, cap: ef.cap, extras: ex)
        }
    }

    /// Miniatura de un filtro o look sobre esta foto (lado largo 200 px) para la tira de filtros.
    func filterThumb(_ filterId: String?) -> CGImage? {
        lock.lock(); defer { lock.unlock() }
        if thumbIn == nil {
            let long = Double(max(width, height)), k = 200.0 / long
            let w = max(1, Int((Double(width) * k).rounded())), h = max(1, Int((Double(height) * k).rounded()))
            if let t = engine.makeImage(w, h) {
                engine.render(CIImage(cvPixelBuffer: proxyIn.pixelBuffer, options: [.colorSpace: engine.extSRGB]), into: t)
                thumbIn = t
            }
        }
        guard let tin = thumbIn, let out = engine.makeImage(tin.width, tin.height) else { return nil }
        var e0 = Edit()
        e0.filterId = filterId
        e0.fxSharp = StyleFXKind.startSharp(filterId)
        let ef = LookLibrary.render(e0)
        var edit = ef.edit
        edit[P.grain] = 0; edit[P.dzGrain] = 0; edit[P.frStyle] = 0     // a 66 px el grano no se ve y el marco sobra
        let pl = Placement(w: tin.width, h: tin.height, cw: tin.width, ch: tin.height, m: (1, 0, 0, 1), ox: 0, oy: 0)
        let zs = Double(max(tin.width, tin.height)) / Double(max(width, height))
        do {
            if let kind = fxKind(edit), let pre = engine.makeImage(tin.width, tin.height) {
                try engine.run(src: tin, blur: blurTex, lut: lut(for: edit), edit: noGrain(edit), stats: stats, out: pre, base: nil, hdrOut: nil, hdr: false,
                               grain: nil, fullLong: fullLong, place: pl, cap: ef.cap,
                               extras: extras(for: edit, scale: zs, forThumb: true))
                try applyFX(kind, edit: edit, pre: pre, dst: out.texture, hdr: nil, place: fxPlace(pl, src: tin, edit: edit, frame: false), scale: zs)
            } else {
                try engine.run(src: tin, blur: blurTex, lut: lut(for: edit), edit: edit, stats: stats, out: out, base: nil, hdrOut: nil, hdr: false,
                               grain: grain(for: edit, scale: zs), fullLong: fullLong, place: pl, cap: ef.cap,
                               extras: extras(for: edit, scale: zs, forThumb: true))
            }
        } catch { return nil }
        let ci = CIImage(cvPixelBuffer: out.pixelBuffer, options: [.colorSpace: engine.extSRGB])
        return engine.context.createCGImage(ci, from: ci.extent, format: .RGBA8, colorSpace: engine.srgb)
    }

    /// Miniatura JPEG (lado largo `side`: 720 para la rejilla, 2048 para la vista previa a pantalla completa).
    /// `hdrBase`: la foto se editó en HDR → la miniatura es la base SDR del HEIC (los colores que se ven en la galería de Fotos).
    func thumbnail(_ edit: Edit, props: [String: Any] = [:], hdrBase: Bool = false, side: CGFloat = 720) -> Data? {
        lock.lock(); defer { lock.unlock() }
        guard let img = try? preview(edit, hdr: hdrBase, props: props, hdrBase: hdrBase) else { return nil }
        let e = img.extent
        let k = min(1, side / max(e.width, e.height))
        let small = img.transformed(by: CGAffineTransform(scaleX: k, y: k))
        let q = CIImageRepresentationOption(rawValue: kCGImageDestinationLossyCompressionQuality as String)
        return engine.context.jpegRepresentation(of: small, colorSpace: engine.srgb, options: [q: side > 1000 ? 0.88 : 0.8])
    }

    /// Exportación SDR a resolución completa (JPEG Display P3).
    func exportSDR(_ edit0: Edit, props: [String: Any] = [:], png: Bool = false, quality: Double = 0.95) throws -> Data {
        lock.lock(); defer { lock.unlock() }
        let ef = LookLibrary.render(edit0)
        let edit = ef.edit
        let pl = placement(edit, scale: 1, showAll: false)
        let caps = engine.stackPipe == nil ? [] : edit0.layers.filter { $0.shows }
        guard var out = engine.makeImage(pl.cw, pl.ch) else { throw EngineError.msg("No hay memoria para procesar la foto a tamaño completo") }
        do {
            guard var full = engine.makeImage(width, height) else { throw EngineError.msg("No hay memoria para procesar la foto a tamaño completo") }
            engine.render(source, into: full)
            if let kind = fxKind(edit) {
                guard let pre = engine.makeImage(pl.cw, pl.ch) else { throw EngineError.msg("No hay memoria para procesar la foto a tamaño completo") }
                defer { styleFX.trim() }
                try engine.run(src: full, blur: blurTex, lut: lut(for: edit), edit: noGrain(edit), stats: stats, out: pre, base: nil, hdrOut: nil, hdr: false,
                               grain: nil, fullLong: fullLong, place: pl, cap: ef.cap,
                               extras: extras(for: edit, scale: 1, props: props))
                let place = fxPlace(pl, src: full, edit: edit, frame: FrameCanvas.isOn(edit))
                // el original a tamaño completo ya no hace falta (48 MP ≈ 390 MB), salvo para una capa de filtro
                if !caps.contains(where: { $0.kind == .look }), let one = engine.makeImage(1, 1) { full = one }
                try applyFX(kind, edit: edit, pre: pre, dst: out.texture, hdr: nil, place: place, scale: 1)
            } else {
                try engine.run(src: full, blur: blurTex, lut: lut(for: edit), edit: edit, stats: stats, out: out, base: nil, hdrOut: nil, hdr: false,
                               grain: grain(for: edit, scale: 1), fullLong: fullLong, place: pl, cap: ef.cap,
                               extras: extras(for: edit, scale: 1, props: props, wide: true))
            }
            if !caps.isEmpty {
                guard let done = engine.makeImage(pl.cw, pl.ch) else { throw EngineError.msg("No hay memoria para procesar la foto a tamaño completo") }
                try addCaps(caps, over: edit0, effective: edit, src: full, scale: 1, place: pl, extras: extras(for: edit, scale: 1, props: props),
                            inp: out, hdrIn: nil, out: done, hdrOut: nil, p3: false, keep: false)
                out = done
            }
        }
        let ci = CIImage(cvPixelBuffer: out.pixelBuffer, options: [.colorSpace: engine.extSRGB])
        if png {
            guard let d = engine.context.pngRepresentation(of: ci, format: .RGBA8, colorSpace: engine.displayP3) else {
                throw EngineError.msg("Core Image no pudo crear el PNG")
            }
            return d
        }
        let q = CIImageRepresentationOption(rawValue: kCGImageDestinationLossyCompressionQuality as String)
        guard let d = engine.context.jpegRepresentation(of: ci, colorSpace: engine.displayP3, options: [q: quality]) else {
            throw EngineError.msg("Core Image no pudo crear el JPEG")
        }
        return d
    }

    /// Calidad real del HEIC HDR. Media (0,68) y Alta (0,77) van más comprimidas que el JPG para que una foto de 48 MP no pese una barbaridad;
    /// Máxima es máxima: 0,95 (hasta la 0.40 se quedaba en 0,82 y se comía parte del grano fino).
    static func hdrQuality(_ q: Double) -> Double { q >= 0.999 ? 0.95 : min(0.82, max(0.5, 0.82 - (1 - q) * 0.93)) }

    /// Exportación HDR: base SDR con la curva de VSCO + versión HDR; Core Image deriva el mapa de ganancia (HEIC Display P3).
    func exportHDR(_ edit0: Edit, props: [String: Any] = [:], quality: Double = 0.95) throws -> Data {
        lock.lock(); defer { lock.unlock() }
        let ef = LookLibrary.render(edit0)
        let edit = ef.edit
        guard #available(iOS 18.0, *) else { throw EngineError.msg("El HDR en HEIC necesita iOS 18 o superior") }
        let pl = placement(edit, scale: 1, showAll: false)
        let caps = engine.stackPipe == nil ? [] : edit0.layers.filter { $0.shows }
        // con capas, la base se revela primero en sRGB de 16 bits y pasa a su formato final (P3 de 8 bits) al ponerlas
        guard var base = engine.makeImage(pl.cw, pl.ch, eightBit: caps.isEmpty), var hdr = engine.makeImage(pl.cw, pl.ch) else {
            throw EngineError.msg("No hay memoria para procesar la foto a tamaño completo")
        }
        var baseSpace = engine.srgb          // los looks nuevos escriben la base en sRGB; el revelado normal, en P3
        do {   // la copia a tamaño completo del original se libera al salir de este bloque
            guard var src = engine.makeImage(width, height) else {
                throw EngineError.msg("No hay memoria para procesar la foto a tamaño completo")
            }
            engine.render(source, into: src)
            if let kind = fxKind(edit) {
                guard let pre = engine.makeImage(pl.cw, pl.ch) else { throw EngineError.msg("No hay memoria para procesar la foto a tamaño completo") }
                defer { styleFX.trim() }
                try engine.run(src: src, blur: blurTex, lut: lut(for: edit), edit: noGrain(edit), stats: stats, out: pre, base: nil, hdrOut: nil, hdr: false,
                               grain: nil, fullLong: fullLong, place: pl, cap: ef.cap,
                               extras: extras(for: edit, scale: 1, props: props))
                let place = fxPlace(pl, src: src, edit: edit, frame: FrameCanvas.isOn(edit))
                if !caps.contains(where: { $0.kind == .look }), let one = engine.makeImage(1, 1) { src = one }
                try applyFX(kind, edit: edit, pre: pre, dst: base.texture, hdr: hdr.texture, place: place, scale: 1)
            } else {
                baseSpace = engine.displayP3
                try engine.run(src: src, blur: blurTex, lut: lut(for: edit), edit: edit, stats: stats, out: nil, base: base, hdrOut: hdr, hdr: true,
                               grain: grain(for: edit, scale: 1), fullLong: fullLong, place: pl, cap: ef.cap,
                               extras: extras(for: edit, scale: 1, props: props, wide: true, baseP3: caps.isEmpty))
            }
            if !caps.isEmpty {
                guard let b2 = engine.makeImage(pl.cw, pl.ch, eightBit: true), let h2 = engine.makeImage(pl.cw, pl.ch) else {
                    throw EngineError.msg("No hay memoria para procesar la foto a tamaño completo")
                }
                try addCaps(caps, over: edit0, effective: edit, src: src, scale: 1, place: pl, extras: extras(for: edit, scale: 1, props: props),
                            inp: base, hdrIn: hdr, out: b2, hdrOut: h2, p3: true, keep: false)
                base = b2; hdr = h2
                baseSpace = engine.displayP3
            }
        }
        let baseCI = CIImage(cvPixelBuffer: base.pixelBuffer, options: [.colorSpace: baseSpace])
        let hdrCI = CIImage(cvPixelBuffer: hdr.pixelBuffer, options: [.colorSpace: engine.extLinearSRGB])
        do {
            let q = CIImageRepresentationOption(rawValue: kCGImageDestinationLossyCompressionQuality as String)
            if let d = try engine.context.heifRepresentation(of: baseCI, format: .RGBA8, colorSpace: engine.displayP3,
                                                             options: [.hdrImage: hdrCI, q: DevelopSession.hdrQuality(quality)]) { return d }
            throw EngineError.msg("Core Image no devolvió datos")
        } catch {
            if error is EngineError { throw error }
            throw EngineError.msg("Core Image no pudo escribir el HEIC con HDR (\(error.localizedDescription))")
        }
    }
}

/// Base del HEIC HDR de VSCO frente a su JPG SDR, medida por filtro (hdrbase.json, actualizable sin reinstalar).
/// VSCO no trata igual la base con cada filtro: con P5 la oscurece y la tiñe; con F2 apenas la toca; sin filtro, casi neutra.
enum HdrBase {
    private static let table: [String: [[Float]]] = {
        guard let url = AppContent.url("hdrbase", "json"), let d = try? Data(contentsOf: url),
              let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { return [:] }
        var t: [String: [[Float]]] = [:]
        for (k, v) in o {
            guard let rows = v as? [[Double]], rows.count == 3, rows.allSatisfy({ $0.count == 21 }) else { continue }
            t[k] = rows.map { $0.map(Float.init) }
        }
        return t
    }()

    static func knots(for e: Edit) -> [Float] {
        var rows = table["sin filtro"] ?? [[Float]](repeating: [0, 21, 33, 45, 57, 69, 81, 93, 105, 117, 129, 141, 153, 165, 177, 189, 201, 213, 225, 237, 255], count: 3)
        if let id = e.filterId, let f = FilterLibrary.shared.filters.first(where: { $0.id == id }) {
            let name = f.name.trimmingCharacters(in: .whitespaces)
            if let r = table[name] ?? table[name.components(separatedBy: " ").first ?? name] { rows = r }
        }
        return rows.flatMap { $0 }
    }
}
