import CoreImage
import CoreML
import ImageIO
import UIKit
import UniformTypeIdentifiers
import Vision

// MARK: - De un archivo a la luz de la escena (Rec.2020 lineal)

enum Luz {
    static let espacio = CGColorSpace(name: CGColorSpace.extendedLinearITUR_2020)!
    static let ctx = CIContext(options: [.workingColorSpace: espacio, .workingFormat: CIFormat.RGBAf, .cacheIntermediates: false])
    struct Escena { var rgb: [Float]; var w: Int; var h: Int }

    /// Abre el original, lo recorta a 3:2 y a la focal de la cámara y lo deja a `lado` puntos.
    static func abre(_ url: URL, _ f: Foto, lado: Int, deprisa: Bool = false) -> Escena? {
        guard let datos = try? Data(contentsOf: url, options: .mappedIfSafe) else { return nil }
        let redonda = f.redondo == true, razon: CGFloat = redonda ? 4.0 / 3 : 1.5       // en redondo se aprovecha la foto entera del 0,5
        var im: CIImage?
        let tipo = CGImageSourceCreateWithData(datos as CFData, nil).flatMap { CGImageSourceGetType($0) as String? }
        if f.raw, let r = CIRAWFilter(imageData: datos, identifierHint: tipo ?? "com.adobe.raw-image") {
            // sin nada de cocina: ni curva, ni nitidez, ni quitar ruido, ni mapa de tonos. Luz de día fija, como la película.
            r.boostAmount = 0; r.boostShadowAmount = 0; r.exposure = 0; r.baselineExposure = 0; r.isGamutMappingEnabled = false
            if r.isSharpnessSupported { r.sharpnessAmount = 0 }
            if r.isContrastSupported { r.contrastAmount = 0 }
            if r.isDetailSupported { r.detailAmount = 0 }
            if r.isMoireReductionSupported { r.moireReductionAmount = 0 }
            if r.isLuminanceNoiseReductionSupported { r.luminanceNoiseReductionAmount = 0 }
            if r.isColorNoiseReductionSupported { r.colorNoiseReductionAmount = 0 }
            if r.isLocalToneMapSupported { r.localToneMapAmount = 0 }
            if r.isLensCorrectionSupported { r.isLensCorrectionEnabled = true }
            r.extendedDynamicRangeAmount = 2
            if deprisa { let n = Double(max(r.nativeSize.width, r.nativeSize.height)) * f.recorte; if n > Double(lado) * 1.6 { r.scaleFactor = Float(Double(lado) * 1.6 / n) } }
            if !f.flash { blanco(r) }           // con flash se deja el blanco que midió el iPhone: su flash no es luz de sol y teñía a la gente de naranja
            im = r.outputImage
        }
        let delRaw = im != nil
        if im == nil { im = CIImage(data: datos, options: [.applyOrientationProperty: true]) }
        guard let ent = im, ent.extent.width > 32, ent.extent.height > 32 else { return nil }
        let (i, w, h) = recorta(ent, f, lado, razon)
        var rgb: [Float] = [], mx: Float = 0
        (rgb, mx) = puntos(i, w, h)
        if delRaw { rgb.withUnsafeMutableBufferPointer { carrete_limpia($0.baseAddress!, Int32(w), Int32(h)) } }
        else { // una foto ya hecha: se deshace lo que le hizo el móvil, y con su mapa de luces, si lo trae, se sabe cuánta tenía lo más claro
            var mapa: [Float]?
            if let q = CIImage(data: datos, options: [.applyOrientationProperty: true, .expandToHDR: true]), q.extent.size == ent.extent.size {
                let (luz, m) = puntos(recorta(q, f, lado, razon).0, w, h)
                if m > max(1.05, mx * 1.02) { mapa = (0..<(w * h)).map { j in let a = max(rgb[j * 3], rgb[j * 3 + 1], rgb[j * 3 + 2]), b = max(luz[j * 3], luz[j * 3 + 1], luz[j * 3 + 2]); return a > 0.02 ? max(1, b / a) : 1 } }
            }
            rgb.withUnsafeMutableBufferPointer { d in con(mapa) { carrete_deshaz(d.baseAddress!, $0, Int32(w), Int32(h)) } }
        }
        guard redonda else { return Escena(rgb: rgb, w: w, h: h) }
        let alta = h > w, W = alta ? Int((Double(lado) / 1.5).rounded()) : lado, H = alta ? lado : Int((Double(lado) / 1.5).rounded())
        var sal = [Float](repeating: 0, count: W * H * 3)
        carrete_pez(rgb, Int32(w), Int32(h), Float(f.focal ?? 13), &sal, Int32(W), Int32(H))
        return Escena(rgb: sal, w: W, h: H)
    }
    /// La imagen en números, tres por punto, y el mayor de todos.
    private static func puntos(_ i: CIImage, _ w: Int, _ h: Int) -> ([Float], Float) {
        var px = [Float](repeating: 0, count: w * h * 4)
        px.withUnsafeMutableBytes { ctx.render(i, toBitmap: $0.baseAddress!, rowBytes: w * 16, bounds: CGRect(x: 0, y: 0, width: w, height: h), format: .RGBAf, colorSpace: espacio) }
        var rgb = [Float](repeating: 0, count: w * h * 3), mx: Float = 0
        px.withUnsafeBufferPointer { s in rgb.withUnsafeMutableBufferPointer { d in
            var a = 0, b = 0
            for _ in 0..<(w * h) { for c in 0..<3 { let v = max(0, min(s[a + c], 64)); d[b + c] = v.isFinite ? v : 0; mx = max(mx, v) }; a += 4; b += 3 }
        } }
        return (rgb, mx)
    }

    /// La película de día ve blanca la luz del sol (D55). Se pone por su color exacto: con «5500 grados y tinte 0» los grises al sol salían verdosos.
    static func blanco(_ r: CIRAWFilter) {
        #if targetEnvironment(simulator)
        print("RAW blanco de la foto", r.neutralTemperature, r.neutralTint, r.neutralChromaticity, "exposición base", r.baselineExposure)
        switch Prueba.env["PRUEBA_BLANCO"] { case "foto": return; case "viejo": r.neutralTemperature = 5500; r.neutralTint = 0; print("RAW viejo", r.neutralChromaticity); return; default: break }
        #endif
        r.neutralChromaticity = CGPoint(x: 0.33242, y: 0.34743)
        #if targetEnvironment(simulator)
        print("RAW D55", r.neutralTemperature, r.neutralTint, r.neutralChromaticity)
        #endif
    }
    /// Centrado, a la focal de la cámara y a `lado` puntos (0: los que tenga). De serie, 3:2, como el negativo.
    private static func recorta(_ ent: CIImage, _ f: Foto, _ lado: Int, _ razon: CGFloat = 1.5) -> (CIImage, Int, Int) {
        let e = ent.extent, largo = max(e.width, e.height), corto = min(e.width, e.height)
        var L = largo * CGFloat(f.recorte), C = L / razon
        if C > corto { C = corto; L = C * razon }
        let lado = lado > 0 ? lado : Int(L)
        let alta = e.height > e.width, cw = alta ? C : L, ch = alta ? L : C
        let i = ent.cropped(to: CGRect(x: e.midX - cw / 2, y: e.midY - ch / 2, width: cw, height: ch))
            .transformed(by: CGAffineTransform(translationX: -(e.midX - cw / 2), y: -(e.midY - ch / 2)))
        let menor = Int((Double(lado) / Double(razon)).rounded()), w = alta ? menor : lado, h = alta ? lado : menor, k = CGFloat(h) / ch
        return (i.clampedToExtent().applyingFilter("CILanczosScaleTransform", parameters: [kCIInputScaleKey: k, kCIInputAspectRatioKey: (CGFloat(w) / cw) / k]), w, h)
    }
    /// La foto del móvil, como la habría hecho él: para compararla, y para buscar en ella personas y distancias.
    static func normal(_ url: URL, _ f: Foto, lado: Int, razon: CGFloat = 1.5, color: CFString = CGColorSpace.sRGB) -> CGImage? {
        guard let datos = try? Data(contentsOf: url, options: .mappedIfSafe) else { return nil }
        var im: CIImage?
        if f.raw {
            let tipo = CGImageSourceCreateWithData(datos as CFData, nil).flatMap { CGImageSourceGetType($0) as String? }
            if let r = CIRAWFilter(imageData: datos, identifierHint: tipo ?? "com.adobe.raw-image") {
                let n = Double(max(r.nativeSize.width, r.nativeSize.height)) * f.recorte
                if r.isLensCorrectionSupported { r.isLensCorrectionEnabled = true }      // igual que en `abre`, para que encajen punto por punto
                if lado > 0, n > Double(lado) * 1.6 { r.scaleFactor = Float(Double(lado) * 1.6 / n) }
                im = r.outputImage
            }
        }
        if im == nil { im = CIImage(data: datos, options: [.applyOrientationProperty: true]) }
        guard let ent = im, ent.extent.width > 32, ent.extent.height > 32 else { return nil }
        let (i, w, h) = recorta(ent, f, lado, razon)
        return ctx.createCGImage(i, from: CGRect(x: 0, y: 0, width: w, height: h), format: .RGBA8, colorSpace: CGColorSpace(name: color)!)
    }
    /// La foto del iPhone, entera y a todo su tamaño, con sus datos: es la «original» que se guarda en Fotos junto a la copia.
    static func original(_ url: URL, _ f: Foto, a destino: URL) -> Bool {
        guard let im = normal(url, f, lado: 0, razon: 4.0 / 3, color: CGColorSpace.displayP3) else { return false }
        var meta: [CFString: Any] = [:]
        if let s = CGImageSourceCreateWithURL(url as CFURL, nil), let p = CGImageSourceCopyPropertiesAtIndex(s, 0, nil) as? [CFString: Any] {
            if let e = p[kCGImagePropertyExifDictionary] as? [CFString: Any] { meta[kCGImagePropertyExifDictionary] = e.filter { $0.key != kCGImagePropertyExifMakerNote && $0.key != kCGImagePropertyExifPixelXDimension && $0.key != kCGImagePropertyExifPixelYDimension } }
            if let t = p[kCGImagePropertyTIFFDictionary] as? [CFString: Any] { meta[kCGImagePropertyTIFFDictionary] = t.filter { $0.key == kCGImagePropertyTIFFMake || $0.key == kCGImagePropertyTIFFModel || $0.key == kCGImagePropertyTIFFSoftware || $0.key == kCGImagePropertyTIFFDateTime } }
        }
        return guarda(im, destino, calidad: 0.92, meta)
    }

    static func imagen(_ p: UnsafePointer<UInt8>, _ w: Int, _ h: Int) -> CGImage? {
        guard let prov = CGDataProvider(data: Data(bytes: p, count: w * h * 3) as CFData) else { return nil }
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 24, bytesPerRow: w * 3, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: prov, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
    static func digital(_ e: Escena, lado: Int) -> CGImage? {
        let k = Double(lado) / Double(max(e.w, e.h)), w = Int((Double(e.w) * k).rounded()), h = Int((Double(e.h) * k).rounded())
        var s = [UInt8](repeating: 0, count: w * h * 3)
        carrete_digital(e.rgb, Int32(e.w), Int32(e.h), &s, Int32(w), Int32(h))
        return imagen(s, w, h)
    }
    static func guarda(_ im: CGImage, _ url: URL, calidad: Double, _ meta: [CFString: Any] = [:]) -> Bool {
        let tmp = url.appendingPathExtension("tmp")
        guard let d = CGImageDestinationCreateWithURL(tmp as CFURL, UTType.jpeg.identifier as CFString, 1, nil) else { return false }
        var m = meta; m[kCGImageDestinationLossyCompressionQuality] = calidad
        CGImageDestinationAddImage(d, im, m as CFDictionary)
        guard CGImageDestinationFinalize(d) else { return false }
        _ = try? FileManager.default.removeItem(at: url)
        return (try? FileManager.default.moveItem(at: tmp, to: url)) != nil
    }
}

// MARK: - Distancias (Depth Anything V2 Small, versión de Apple; Apache 2.0)

enum Distancias {
    private static let modelo: VNCoreMLModel? = {
        guard let u = Bundle.main.url(forResource: "DepthAnythingV2SmallF16", withExtension: "mlmodelc") else { return nil }
        let c = MLModelConfiguration()
        #if targetEnvironment(simulator)
        c.computeUnits = .cpuOnly
        #else
        c.computeUnits = .all
        #endif
        return (try? MLModel(contentsOf: u, configuration: c)).flatMap { try? VNCoreMLModel(for: $0) }
    }()
    static var hay: Bool { modelo != nil }
    static let lejos = 60.0

    /// A cuántos metros enfocó el iPhone, según apunta él en la foto. Comprobado con 54 fotos de iPhone: la medida del enfoque («56», en cm) acierta si trae
    /// confianza («61»); la posición del objetivo («47») separa bien lo cercano de lo lejano; y el margen de distancias («12»), que se usaba antes, no vale: a un valle le pone 25 cm.
    static func delIPhone(_ d: Data) -> Double? {
        guard let s = CGImageSourceCreateWithData(d as CFData, nil), let p = CGImageSourceCopyPropertiesAtIndex(s, 0, nil) as? [String: Any], let m = p[kCGImagePropertyMakerAppleDictionary as String] as? [String: Any] else { return nil }
        func n(_ v: Any?) -> Double? { (v as? NSNumber)?.doubleValue ?? (v as? [NSNumber])?.first?.doubleValue ?? (v as? String).flatMap(Double.init) }
        if let a = n(m["56"]), a > 5, (n(m["61"]) ?? 1) > 0 { return a >= 400 ? lejos : a / 100 }
        let ex = p[kCGImagePropertyExifDictionary as String] as? [String: Any], mm = n(ex?[kCGImagePropertyExifFocalLenIn35mmFilm as String]) ?? 26
        if let q = n(m["47"]), q > 0, mm > 20, mm < 60 { let k = (q - 50) / 30; return k < 0.7 ? lejos : 1 / k }
        return nil
    }

    /// 1/metros por punto y a cuánto hay que enfocar, o nada si no se puede calcular (entonces no hay fondo borroso).
    static func mapa(_ e: Luz.Escena, _ im: CGImage, _ g: Gente, _ f: Foto, focal: Double, medida: Double?) -> ([Float], Float)? {
        guard let m = modelo else { return nil }
        let pide = VNCoreMLRequest(model: m); pide.imageCropAndScaleOption = .scaleFill
        guard (try? VNImageRequestHandler(cgImage: im).perform([pide])) != nil else { return nil }
        var mapa: [Float] = [], mw = 0, mh = 0
        if let b = (pide.results?.first as? VNPixelBufferObservation)?.pixelBuffer {
            CVPixelBufferLockBaseAddress(b, .readOnly); defer { CVPixelBufferUnlockBaseAddress(b, .readOnly) }
            mw = CVPixelBufferGetWidth(b); mh = CVPixelBufferGetHeight(b)
            guard let p = CVPixelBufferGetBaseAddress(b) else { return nil }
            let fila = CVPixelBufferGetBytesPerRow(b), t = CVPixelBufferGetPixelFormatType(b)
            mapa.reserveCapacity(mw * mh)
            for y in 0..<mh { let q = p + y * fila
                for x in 0..<mw {
                    switch t {
                    case kCVPixelFormatType_OneComponent16Half: mapa.append(Self.media(q.load(fromByteOffset: x * 2, as: UInt16.self)))
                    case kCVPixelFormatType_OneComponent32Float: mapa.append(q.load(fromByteOffset: x * 4, as: Float.self))
                    case kCVPixelFormatType_OneComponent8: mapa.append(Float(q.load(fromByteOffset: x, as: UInt8.self)))
                    default: return nil
                    }
                } }
        } else if let a = (pide.results?.first as? VNCoreMLFeatureValueObservation)?.featureValue.multiArrayValue, a.shape.count >= 2 {
            mh = a.shape[a.shape.count - 2].intValue; mw = a.shape[a.shape.count - 1].intValue
            mapa = (0..<(mw * mh)).map { a[$0].floatValue }
        } else { return nil }
        var sal = [Float](repeating: 0, count: e.w * e.h)
        // la cara manda: si se tocó una, esa; si no se tocó nada, la mayor. Su tamaño dice a qué distancia está
        let toque = f.toque == true
        let cara = toque ? g.caras.first { $0.insetBy(dx: -$0.width * 0.4, dy: -$0.height * 0.4).contains(CGPoint(x: f.focoX, y: f.focoY)) } : g.caras.max { $0.height < $1.height }
        // sin cara, el tamaño de la persona; sin nadie, lo que midió el iPhone; y si no se sabe nada, lejos: mejor todo nítido que un paisaje borroso
        let mide = 36 * Double(e.h) / Double(max(e.w, e.h))
        var metros = medida ?? f.distancia ?? lejos
        if let c = cara { metros = 0.19 * focal / (Double(c.height) * mide) } else if !toque, let p = g.cuerpo { metros = (p.cortada ? 0.9 : 1.7) * focal / (p.alto * mide) }
        let punto: CGPoint? = cara.map { CGPoint(x: $0.midX, y: $0.midY) } ?? (toque ? CGPoint(x: f.focoX, y: f.focoY) : nil)      // sin nadie y sin tocar nada, elige el motor
        let q = con(g.persona) { carrete_cercania(e.rgb, Int32(e.w), Int32(e.h), mapa, Int32(mw), Int32(mh), $0, Int32(g.pw), Int32(g.ph), Float(punto?.x ?? -1), Float(punto?.y ?? -1), Float(metros), &sal) }
        return (sal, q)
    }
    /// de 16 bits a 32 a mano, para no depender de Float16
    private static func media(_ h: UInt16) -> Float {
        let s: Float = h & 0x8000 != 0 ? -1 : 1, e = Int(h >> 10 & 31), m = Float(h & 1023)
        return e == 0 ? s * m * Float(pow(2.0, -24)) : s * (1 + m / 1024) * Float(pow(2.0, Double(e - 15)))
    }
}

func con<R>(_ a: [Float]?, _ f: (UnsafePointer<Float>?) -> R) -> R { if let a, !a.isEmpty { return a.withUnsafeBufferPointer { f($0.baseAddress) } }; return f(nil) }

// MARK: - Quién sale en la foto: para enfocar a las personas y para que la copia no les queme la cara

struct Gente {
    var caras: [CGRect] = []            // 0-1, con el origen arriba a la izquierda
    var persona: [Float]?, pw = 0, ph = 0
    var cuerpo: (alto: Double, cortada: Bool)?      // qué parte del alto de la foto ocupa, y si se sale por abajo

    static func busca(_ im: CGImage, recorte: Bool) -> Gente {
        var g = Gente()
        let c = VNDetectFaceRectanglesRequest(), p = VNGeneratePersonSegmentationRequest(); p.qualityLevel = .balanced; p.outputPixelFormat = kCVPixelFormatType_OneComponent8
        let h = VNImageRequestHandler(cgImage: im)
        #if targetEnvironment(simulator)
        p.usesCPUOnly = true; c.usesCPUOnly = true
        #endif
        if (try? h.perform([c])) != nil {
            g.caras = (c.results ?? []).filter { $0.confidence > 0.5 && $0.boundingBox.height > 0.035 }.map { CGRect(x: $0.boundingBox.minX, y: 1 - $0.boundingBox.maxY, width: $0.boundingBox.width, height: $0.boundingBox.height) }
        }
        if recorte, Self.hazlo({ try h.perform([p]) }), let b = p.results?.first?.pixelBuffer {
            CVPixelBufferLockBaseAddress(b, .readOnly); defer { CVPixelBufferUnlockBaseAddress(b, .readOnly) }
            let w = CVPixelBufferGetWidth(b), a = CVPixelBufferGetHeight(b), fila = CVPixelBufferGetBytesPerRow(b)
            if let q = CVPixelBufferGetBaseAddress(b)?.assumingMemoryBound(to: UInt8.self) {
                var m = [Float](); m.reserveCapacity(w * a)
                for y in 0..<a { for x in 0..<w { m.append(Float(q[y * fila + x]) / 255) } }
                if m.contains(where: { $0 > 0.5 }) { 
                    g.persona = m; g.pw = w; g.ph = a
                    let filas = (0..<a).filter { y in (0..<w).contains { m[y * w + $0] > 0.5 } }, suma = m.reduce(0, +) / Float(m.count)
                    if suma >= 0.012, let y0 = filas.first, let y1 = filas.last { g.cuerpo = (Double(y1 - y0 + 1) / Double(a), Double(y1) > Double(a) * 0.97) }
                }
            }
        }
        return g
    }
    private static func hazlo(_ f: () throws -> Void) -> Bool { do { try f(); return true } catch { print("SIN RECORTE DE PERSONAS", error.localizedDescription); return false } }
    /// Un mapa pequeño con lo que pesa cada cara al decidir la luz de la copia.
    func peso(alta: Bool) -> (m: [Float], w: Int, h: Int)? {
        guard let mayor = caras.map(\.height).max() else { return nil }
        let w = alta ? 64 : 96, h = alta ? 96 : 64
        var m = [Float](repeating: 0, count: w * h)
        for c in caras {
            let k = Float(pow(c.height / mayor, 2)), cx = Double(c.midX), cy = Double(c.midY), rx = Double(c.width) * 0.42, ry = Double(c.height) * 0.42
            for y in 0..<h { for x in 0..<w {
                let px = (Double(x) + 0.5) / Double(w), py = (Double(y) + 0.5) / Double(h)
                let u: Double = (px - cx) / rx, v: Double = (py - cy) / ry
                if u * u + v * v < 1 { m[y * w + x] = max(m[y * w + x], k) }
            } }
        }
        return (m, w, h)
    }
}

// MARK: - El laboratorio: pruebas rápidas y revelado, uno detrás de otro

final class Laboratorio: ObservableObject {
    static let shared = Laboratorio()
    struct Marcha: Equatable { var rollo: UUID, foto: UUID, hecho: Double, fase: String }
    @MainActor @Published private(set) var marcha: Marcha?
    @MainActor @Published private(set) var ultima: (rollo: UUID, foto: UUID)?     // última prueba lista, para enseñarla en el visor
    private let cola = DispatchQueue(label: "laboratorio", qos: .userInitiated)
    private let rapida = DispatchQueue(label: "pruebas", qos: .userInitiated)
    private let cerrojo = NSLock()
    private var _para = false, _fondo = false, corriendo = false
    /// La app no está a la vista: iOS no deja usar la gráfica, así que no se empieza ninguna foto.
    var fondo: Bool { get { cerrojo.lock(); defer { cerrojo.unlock() }; return _fondo } set { cerrojo.lock(); _fondo = newValue; cerrojo.unlock() } }
    private var para: Bool { get { cerrojo.lock(); defer { cerrojo.unlock() }; return _para } set { cerrojo.lock(); _para = newValue; cerrojo.unlock() } }

    private init() {
        if let u = Bundle.main.url(forResource: "peliculas", withExtension: "bin"), let d = try? Data(contentsOf: u) {
            _ = d.withUnsafeBytes { carrete_abre($0.baseAddress!, $0.count) }
        }
    }

    /// Una foto abierta en pequeño, lista para revelarla deprisa las veces que haga falta.
    struct Preparada { var e: Luz.Escena; var gente: Gente; var cerca: ([Float], Float)? }
    static func prepara(_ u: URL, _ f: Foto, lado: Int, focal: Double, vigila: ((Luz.Escena) -> Void)? = nil) -> Preparada? {
        guard let e = Luz.abre(u, f, lado: lado, deprisa: true) else { return nil }
        vigila?(e)
        let mira = f.redondo == true ? Luz.digital(e, lado: min(900, lado)) : Luz.normal(u, f, lado: min(900, lado)), gente = mira.map { Gente.busca($0, recorte: false) } ?? Gente()
        // con flash hacen falta las distancias, para saber qué ha iluminado
        let cerca = f.flash && f.redondo != true ? mira.flatMap { Distancias.mapa(e, $0, gente, f, focal: focal, medida: nil) } : nil
        return Preparada(e: e, gente: gente, cerca: cerca)
    }
    /// La misma cámara y la misma película, en pequeño y sin cristales.
    static func boceto(_ p: Preparada, _ f: Foto, pelicula: String, camara: String, lado: Int) -> CGImage? {
        revela(p.e, p.cerca, p.gente, Rollo(pelicula: pelicula, camara: camara, total: 1), f, lado: lado, liso: true, aviso: { _, _ in true })?.0
    }
    func prueba(_ r: Rollo, _ f: Foto) {
        rapida.async {
            Turno.espera()                       // primero, las fotos
            // de paso, el visor aprende: lo que enseñaba contra la luz del RAW
            guard let p = Self.prepara(Almacen.archivo(r.id, f.id, "orig"), f, lado: 1200, focal: f.focal ?? r.cam.antigua, vigila: { Afinado.aprende(f, $0) }),
                  let im = Self.boceto(p, f, pelicula: r.pelicula, camara: r.camara, lado: 1080), !self.fondo else { return }
            _ = Luz.guarda(im, Almacen.archivo(r.id, f.id, "prueba.jpg"), calidad: 0.85)
            let alta = im.height > im.width
            Task { @MainActor in Almacen.shared.cambia(r.id, f.id) { $0.alta = alta }; self.ultima = (r.id, f.id) }
        }
    }

    private static func revela(_ e: Luz.Escena, _ cerca: ([Float], Float)?, _ g: Gente, _ r: Rollo, _ f: Foto, lado: Int, liso: Bool, negativo: Bool = false, aviso: @escaping (Double, Int) -> Bool) -> (CGImage, CarreteFicha, CGImage?)? {
        final class Caja { let f: (Double, Int) -> Bool; init(_ f: @escaping (Double, Int) -> Bool) { self.f = f } }
        // con flash, la luz que cuenta es la suya: se da por buena la exposición
        let iso = Double(carrete_iso(r.pelicula)), ev = !f.flash ? f.ev : r.camara == "desechable" ? log2(100 * 100.0) - log2(iso / 100) : 10
        let redonda = f.redondo == true, camara = redonda ? "pez" : r.camara
        // el 0,5 se revela con el objetivo de 24: la película y la lente son las mismas, solo cambia cuánto se ve
        let focal = redonda ? 0 : f.focal.map { $0 > 0 ? max(24, $0) : 0 } ?? 0
        var luz = e.rgb, extra: Float = 0
        if f.flash, let d = cerca?.0 { extra = luz.withUnsafeMutableBufferPointer { b in d.withUnsafeBufferPointer { carrete_flash(b.baseAddress!, Int32(e.w), Int32(e.h), $0.baseAddress!, r.camara == "desechable" ? 0.3 : 0.5) } } }
        // más o menos luz al revelar: la diapositiva se expone otra vez; en el negativo, para aclarar se expone y se copia más claro, y para oscurecer basta con la copia
        let mas = Float(f.luz ?? 0), claro: Float = r.peli.diapositiva ? 0 : mas > 0 ? 0.16 * mas : 0.2 * mas
        if r.peli.diapositiva || mas > 0 { extra += mas }
        var a = CarreteAjustes(ev: Float(ev), comp: Float(f.comp) + extra, claro: claro, foco_x: Float(f.focoX), foco_y: Float(f.focoY), semilla: Int32(f.semilla), noche: !f.raw && f.ev < 8 ? 1 : 0, liso: liso ? 1 : 0, lado: Int32(lado), polvo: liso ? 0 : 1, focal: Float(focal), foco_q: cerca?.1 ?? 0, sin_azar: 0, sin_reflejos: f.sinReflejos == true ? 1 : 0, con_tintes: negativo ? 1 : 0)
        var s: UnsafeMutablePointer<UInt8>?, w: Int32 = 0, h: Int32 = 0, ficha = CarreteFicha()
        let caja = Unmanaged.passRetained(Caja(aviso)); defer { caja.release() }
        let cb: CarreteAviso = { q, x, n in Unmanaged<Caja>.fromOpaque(q!).takeUnretainedValue().f(Double(x), Int(n)) ? 1 : 0 }
        let cara = g.peso(alta: e.h > e.w)
        let bien = con(cerca?.0) { d in con(cara?.m) { c in carrete_revela(luz, Int32(e.w), Int32(e.h), d, c, Int32(cara?.w ?? 0), Int32(cara?.h ?? 0), camara, r.pelicula, &a, &s, &w, &h, &ficha, cb, caja.toOpaque()) } }
        defer { if let s { carrete_suelta(s) }; if let t = ficha.tintes { carrete_suelta(t) } }
        guard bien == 1, let s else { return nil }
        if redonda { carrete_marco(s, w, h); if let t = ficha.tintes { carrete_marco_tintes(t, w, h) } }
        guard let im = Luz.imagen(s, Int(w), Int(h)) else { return nil }
        return (im, ficha, ficha.tintes.flatMap { Luz.imagen($0, Int(w), Int(h)) })
    }

    /// Revela lo que haya pendiente. Si la app se cierra, sigue por la foto en la que iba.
    @MainActor func sigue() {
        para = false
        guard !corriendo, !fondo else { return }
        guard let (r, f) = pendiente() else { UIApplication.shared.isIdleTimerDisabled = false; marcha = nil; return }
        // si una foto cierra la app o sale mal cuatro veces, se da por velada y se sigue con las demás
        if f.intentos >= 4 { Almacen.shared.cambia(r.id, f.id) { if $0.revelada { $0.rehacer = nil } else { $0.fallo = true } }; sigue(); return }
        Almacen.shared.cambia(r.id, f.id) { $0.intentos += 1 }
        corriendo = true
        UIApplication.shared.isIdleTimerDisabled = true        // la pantalla no se apaga mientras revela
        marcha = Marcha(rollo: r.id, foto: f.id, hecho: 0, fase: "Preparando la luz")
        cola.async {
            while ProcessInfo.processInfo.thermalState == .critical && !self.para { self.avisa(r, f, 0, "Dejando que el móvil se enfríe"); Thread.sleep(forTimeInterval: 5) }      // si el móvil quema, espera
            let sale = autoreleasepool { self.una(r, f) }
            let parado = self.para || (self.fondo && sale == nil)                  // se mira aquí: al volver a la app «para» ya se ha quitado
            Task { @MainActor in
                self.corriendo = false
                if let sale { Almacen.shared.cambia(r.id, f.id) {
                    if $0.rehacer == true { $0.enFotos = false; $0.papelEnFotos = nil }      // la copia nueva aún no está en Fotos
                    if $0.sinReflejos == f.sinReflejos, $0.luz == f.luz { $0.rehacer = nil }         // si se ha vuelto a cambiar de idea mientras tanto, se hace otra
                    $0.revelada = true; $0.ficha = sale.ficha; $0.reflejos = sale.reflejos; $0.version = Version.corta; $0.vez = ($0.vez ?? 0) + 1; $0.intentos = 0 } }
                else if parado { Almacen.shared.cambia(r.id, f.id) { $0.intentos = 0 } }
                self.marcha = nil; self.sigue()
            }
        }
    }
    @MainActor private func pendiente() -> (Rollo, Foto)? {
        for r in Almacen.shared.rollos where r.cerrado { if let f = r.fotos.first(where: { $0.rehacer == true && $0.revelada }) { return (r, f) } }      // primero, la copia que alguien está esperando
        for r in Almacen.shared.rollos.reversed() where r.cerrado { if let f = r.fotos.first(where: { !$0.revelada && !$0.fallo }) { return (r, f) } }
        return nil
    }
    func aparta() { para = true }
    /// Pruebas que no dio tiempo a hacer antes de salir de la app.
    @MainActor func repasa() {
        guard let r = Almacen.shared.puesto else { return }
        for f in r.fotos where !FileManager.default.fileExists(atPath: Almacen.archivo(r.id, f.id, "prueba.jpg").path) { prueba(r, f) }
    }

    private func una(_ r: Rollo, _ f: Foto) -> (ficha: String, reflejos: Double)? {
        let u = Almacen.archivo(r.id, f.id, "orig"), t = Date()
        guard let e = Luz.abre(u, f, lado: 3600), !para, !fondo else { return nil }
        guard let d = Luz.normal(u, f, lado: 1800) ?? Luz.digital(e, lado: 1800) else { return nil }
        _ = Luz.guarda(d, Almacen.archivo(r.id, f.id, "digital.jpg"), calidad: 0.85)
        avisa(r, f, 0.05, "Enfocando")
        let redonda = f.redondo == true, focal = f.focal ?? r.cam.antigua
        let gente = Gente.busca(redonda ? Luz.digital(e, lado: 1200) ?? d : d, recorte: !redonda), medida = redonda ? nil : (try? Data(contentsOf: u, options: .mappedIfSafe)).flatMap { Distancias.delIPhone($0) }
        let cerca = redonda ? nil : Distancias.mapa(e, d, gente, f, focal: focal, medida: medida)          // el ojo de pez lo saca todo nítido
        if fondo { return nil }                  // a medias de medir: mejor empezarla de nuevo al volver
        let fases = ["En la cámara", "Revelando cristales", "Haciendo la copia"]
        var antes = -1.0
        guard let (im, k, tintes) = Self.revela(e, cerca, gente, r, f, lado: 3130, liso: false, negativo: !r.peli.diapositiva, aviso: { x, n in
            let p = n == 0 ? 0.08 + 0.07 * x : n == 1 ? 0.15 + 0.75 * x : 0.90 + 0.10 * x
            if p - antes > 0.004 { antes = p; self.avisa(r, f, p, fases[n]) }
            Turno.espera { self.para }           // si se está disparando, el revelado se aparta
            return !self.para
        }) else { return nil }
        let nN = String(format: k.N == k.N.rounded() ? "%.0f" : "%.1f", k.N).replacingOccurrences(of: ".", with: ",")
        let fecha = DateFormatter(); fecha.dateFormat = "yyyy:MM:dd HH:mm:ss"; fecha.locale = Locale(identifier: "en_US_POSIX")
        // para poder leer en la propia foto cómo se hizo
        let m2 = { (x: Double?) in x.map { String(format: "%.2f m", $0) } ?? "no" }
        let apunte = "Carrete \(Version.corta) (\(Version.numero)); enfoque \(m2(cerca == nil ? nil : Double(k.foco_m))); iPhone mide \(m2(medida)), objetivo \(m2(f.distancia)); caras \(gente.caras.count), persona \(gente.persona != nil ? "si" : "no"), toque \(f.toque == true ? "si" : "no"); luz EV \(String(format: "%.1f", f.ev)), exposicion \(String(format: "%+.1f", f.comp)), al revelar \(String(format: "%+.1f", f.luz ?? 0)); original \(f.raw ? "RAW" : "foto"), recorte \(String(format: "%.2f", f.recorte)); seguidas \(f.solapa.map { $0 ? "si" : "no" } ?? "-"); flash \(f.flash ? "si" : "no"), redondo \(redonda ? "si" : "no"), reflejos \(String(format: "%.2f", k.reflejos))\(f.sinReflejos == true ? " quitados" : "")"
        let meta: [CFString: Any] = [kCGImagePropertyExifDictionary: [kCGImagePropertyExifDateTimeOriginal: fecha.string(from: f.fecha), kCGImagePropertyExifFocalLength: focal, kCGImagePropertyExifFNumber: Double(k.N), kCGImagePropertyExifExposureTime: Double(k.t), kCGImagePropertyExifISOSpeedRatings: [r.peli.iso], kCGImagePropertyExifSubjectDistance: Double(k.foco_m), kCGImagePropertyExifUserComment: apunte] as [CFString: Any],
                                     kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFSoftware: "Carrete \(Version.corta) · " + r.peli.nombre, kCGImagePropertyTIFFModel: r.cam.nombre] as [CFString: Any]]
        guard Luz.guarda(im, Almacen.archivo(r.id, f.id, "jpg"), calidad: 0.95, meta) else { return nil }
        CuartoOscuro.olvida(r.id, f.id)          // el papel y el negativo eran de la copia anterior
        if let tintes { _ = Luz.guarda(tintes, Almacen.archivo(r.id, f.id, "tintes.jpg"), calidad: 0.9) }
        if let p = f.papel { _ = CuartoOscuro.papel(r, f, p) }
        let seg = Int(Date().timeIntervalSince(t).rounded())
        print("REVELADA", r.pelicula, r.camara, seg, "s; cristales", k.cristales, "distancias", cerca != nil, "caras", gente.caras.count, "persona", gente.persona != nil, "focal", focal, "midió el iPhone", medida ?? -1, "foco", k.foco_m, "f", k.N, "ev", f.ev, "error", k.error_ev)
        let foco = cerca == nil || !r.cam.enfoca ? "" : k.foco_m > 10 ? ", enfocada a lo lejos" : ", enfocada a " + String(format: k.foco_m < 1 ? "%.0f cm" : "%.1f m", k.foco_m < 1 ? k.foco_m * 100 : k.foco_m).replacingOccurrences(of: ".", with: ",")
        return ("f/\(nN), 1/\(Int((1 / k.t).rounded())) s\(foco). \(String(format: "%.0f", k.cristales / 1e9)) mil millones de cristales en \(seg) s", Double(k.reflejos))
    }
    private func avisa(_ r: Rollo, _ f: Foto, _ p: Double, _ s: String) { Task { @MainActor in if self.corriendo { self.marcha = Marcha(rollo: r.id, foto: f.id, hecho: p, fase: s) } } }
}
