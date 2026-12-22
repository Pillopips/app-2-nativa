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
    private(set) var initError: String?
    private var dummy2D: MTLTexture?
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
        x.r4 = extras.wide ? 1 : 0; x.r5 = extras.baseP3 ? 1 : 0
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
                         scale: Double) throws {
        let sil: Float = kind == .dream ? edit.fxSil : 0
        let person: MTLTexture? = (kind != .dream || sil > 0 || edit.fxSharp > 0) ? personMask() : nil       // Impreso lo usa para no pintar cielo encima de nadie
        var ug: FXUserGrain?
        if let g = grain(for: edit, scale: scale) {
            ug = FXUserGrain(texture: g.texture, amt: edit[P.grain], color: edit[P.grainColor], sh: edit[P.grainShadow], mid: edit[P.grainMid],
                             hi: edit[P.grainHigh], lod: g.lod, gain: g.gain, scale: Float(1 / max(scale, 1e-6)),
                             ampL: min(2.5, max(0.5, pow(cropLong(edit) / 4032, -0.33))))
        }
        try styleFX.apply(kind: kind, strength: edit.strength, sil: sil, blurAmt: edit.fxBlur, sharp: edit.fxSharp, pal: edit.fxPal, person: person, photo: proxyIn.texture, softened: softened(edit), indoor: indoor,
                          place: place, pre: pre.texture, dst: dst, hdr: hdr, userGrain: ug)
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

    private var fullLong: Float { Float(max(width, height)) }

    /// Lado largo del recorte a tamaño completo: el grano se mide sobre la foto que sale, como en la web.
    private func cropLong(_ edit: Edit) -> Float {
        let r = edit.geo.resolved(Float(width), Float(height), showAll: false)
        return max(1, max(r.w, r.h))
    }

    /// Textura de grano para esta edición (nil si no hay grano). `scale` = tamaño de la vista / tamaño de la foto.
    private func grain(for edit: Edit, scale: Double) -> GrainParams? {
        guard edit[P.grain] > 0, let t = grainBaker.ensure(size: edit[P.grainSize], rough: edit[P.grainRough], soft: edit[P.grainSoft],
                                                          clump: edit[P.grainClump], outlier: edit[P.grainOutlier], long: cropLong(edit)) else { return nil }
        let lg = grainBaker.lodGain(scale: scale)
        return GrainParams(texture: t, lod: lg.lod, gain: lg.gain)
    }

    /// Tamaño y colocación de la salida para una textura de entrada `scale` veces la foto completa.
    /// Texturas extra para esta edición (grano de Dream, piel…). `scale` = tamaño de la vista / tamaño de la foto.
    private func extras(for edit: Edit, scale: Double, props: [String: Any] = [:], showAll: Bool = false, preview: Bool = false,
                        forThumb: Bool = false, wide: Bool = false, baseP3: Bool = false) -> RunExtras {
        var r = RunExtras()
        r.wide = wide; r.baseP3 = baseP3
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
        // las tomas de la doble exposición siempre; el resto de capas solo con Capas activado
        let lys = Features.layers ? edit.layers : edit.layers.filter { $0.isTake }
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
    func preview(_ edit0: Edit, showAll: Bool = false, hdr: Bool = false, props: [String: Any] = [:], hdrBase: Bool = false) throws -> CIImage {
        lock.lock(); defer { lock.unlock() }
        let ef = LookLibrary.render(edit0)
        let edit = ef.edit
        let sc = Float(proxyIn.width) / Float(width)
        let pl = placement(edit, scale: sc, showAll: showAll, noFrame: previewNoFrame)
        guard let (o1, o2opt) = previewOuts(pl.cw, pl.ch, hdr: hdr) else { throw EngineError.msg("Sin memoria para la vista previa") }
        let zs = Double(max(proxyIn.width, proxyIn.height)) / Double(max(width, height))
        if let kind = fxKind(edit), let pre = previewPre(pl.cw, pl.ch) {
            try engine.run(src: proxyIn, blur: blurTex, lut: lut(for: edit), edit: noGrain(edit), stats: stats, out: pre, base: nil, hdrOut: nil, hdr: false,
                           grain: nil, fullLong: fullLong, place: pl, cap: ef.cap,
                           extras: extras(for: edit, scale: zs, props: props, showAll: showAll, preview: true))
            let fp = fxPlace(pl, src: proxyIn, edit: edit, frame: FrameCanvas.isOn(edit, enabled: !showAll && !previewNoFrame))
            if hdr, let o2 = o2opt {
                try applyFX(kind, edit: edit, pre: pre, dst: o1.texture, hdr: o2.texture, place: fp, scale: zs)
                if hdrBase { return CIImage(cvPixelBuffer: o1.pixelBuffer, options: [.colorSpace: engine.extSRGB]) }
                return CIImage(cvPixelBuffer: o2.pixelBuffer, options: [.colorSpace: engine.extLinearSRGB])
            }
            try applyFX(kind, edit: edit, pre: pre, dst: o1.texture, hdr: nil, place: fp, scale: zs)
            return CIImage(cvPixelBuffer: o1.pixelBuffer, options: [.colorSpace: engine.extSRGB])
        }
        if hdr, let o2 = o2opt {
            try engine.run(src: proxyIn, blur: blurTex, lut: lut(for: edit), edit: edit, stats: stats, out: nil, base: o1, hdrOut: o2, hdr: true,
                           grain: grain(for: edit, scale: zs), fullLong: fullLong, place: pl, cap: ef.cap,
                           extras: extras(for: edit, scale: zs, props: props, showAll: showAll, preview: true, wide: true))
            if hdrBase { return CIImage(cvPixelBuffer: o1.pixelBuffer, options: [.colorSpace: engine.extSRGB]) }
            return CIImage(cvPixelBuffer: o2.pixelBuffer, options: [.colorSpace: engine.extLinearSRGB])
        }
        try engine.run(src: proxyIn, blur: blurTex, lut: lut(for: edit), edit: edit, stats: stats, out: o1, base: nil, hdrOut: nil, hdr: false,
                       grain: grain(for: edit, scale: zs), fullLong: fullLong, place: pl, cap: ef.cap,
                           extras: extras(for: edit, scale: zs, props: props, showAll: showAll, preview: true, wide: true))
        return CIImage(cvPixelBuffer: o1.pixelBuffer, options: [.colorSpace: engine.extSRGB])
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
        guard let out = engine.makeImage(pl.cw, pl.ch) else { throw EngineError.msg("No hay memoria para procesar la foto a tamaño completo") }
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
                if let one = engine.makeImage(1, 1) { full = one }      // el original a tamaño completo ya no hace falta (48 MP ≈ 390 MB)
                try applyFX(kind, edit: edit, pre: pre, dst: out.texture, hdr: nil, place: place, scale: 1)
            } else {
                try engine.run(src: full, blur: blurTex, lut: lut(for: edit), edit: edit, stats: stats, out: out, base: nil, hdrOut: nil, hdr: false,
                               grain: grain(for: edit, scale: 1), fullLong: fullLong, place: pl, cap: ef.cap,
                               extras: extras(for: edit, scale: 1, props: props, wide: true))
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

    /// Calidad real del HEIC HDR: más comprimido que el JPG (Media 0,68 · Alta 0,77 · Máxima 0,82), porque con 0,85–1 una foto
    /// de 48 MP con grano pesaba 20–50 MB; así la Máxima queda por debajo de unos 15–20 MB y la diferencia apenas se ve.
    static func hdrQuality(_ q: Double) -> Double { min(0.82, max(0.5, 0.82 - (1 - q) * 0.93)) }

    /// Exportación HDR: base SDR con la curva de VSCO + versión HDR; Core Image deriva el mapa de ganancia (HEIC Display P3).
    func exportHDR(_ edit0: Edit, props: [String: Any] = [:], quality: Double = 0.95) throws -> Data {
        lock.lock(); defer { lock.unlock() }
        let ef = LookLibrary.render(edit0)
        let edit = ef.edit
        guard #available(iOS 18.0, *) else { throw EngineError.msg("El HDR en HEIC necesita iOS 18 o superior") }
        let pl = placement(edit, scale: 1, showAll: false)
        guard let base = engine.makeImage(pl.cw, pl.ch, eightBit: true), let hdr = engine.makeImage(pl.cw, pl.ch) else {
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
                if let one = engine.makeImage(1, 1) { src = one }
                try applyFX(kind, edit: edit, pre: pre, dst: base.texture, hdr: hdr.texture, place: place, scale: 1)
            } else {
                baseSpace = engine.displayP3
                try engine.run(src: src, blur: blurTex, lut: lut(for: edit), edit: edit, stats: stats, out: nil, base: base, hdrOut: hdr, hdr: true,
                               grain: grain(for: edit, scale: 1), fullLong: fullLong, place: pl, cap: ef.cap,
                               extras: extras(for: edit, scale: 1, props: props, wide: true, baseP3: true))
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
