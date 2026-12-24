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
    static func abre(_ url: URL, _ f: Foto, lado: Int) -> Escena? {
        guard let datos = try? Data(contentsOf: url, options: .mappedIfSafe) else { return nil }
        var im: CIImage?
        var hdr = false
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
            r.extendedDynamicRangeAmount = 2
            r.neutralTemperature = 5500; r.neutralTint = 0
            im = r.outputImage
        }
        let delRaw = im != nil
        if im == nil {
            im = CIImage(data: datos, options: [.applyOrientationProperty: true, .expandToHDR: true])
            hdr = true
        }
        guard var i = im, i.extent.width > 32, i.extent.height > 32 else { return nil }
        // recorte 3:2 centrado
        let e = i.extent, largo = max(e.width, e.height), corto = min(e.width, e.height)
        var L = largo * CGFloat(f.recorte), C = L / 1.5
        if C > corto { C = corto; L = C * 1.5 }
        let alta = e.height > e.width, cw = alta ? C : L, ch = alta ? L : C
        i = i.cropped(to: CGRect(x: e.midX - cw / 2, y: e.midY - ch / 2, width: cw, height: ch))
            .transformed(by: CGAffineTransform(translationX: -(e.midX - cw / 2), y: -(e.midY - ch / 2)))
        let w = alta ? Int((Double(lado) / 1.5).rounded()) : lado, h = alta ? lado : Int((Double(lado) / 1.5).rounded())
        let k = CGFloat(h) / ch
        i = i.clampedToExtent().applyingFilter("CILanczosScaleTransform", parameters: [kCIInputScaleKey: k, kCIInputAspectRatioKey: (CGFloat(w) / cw) / k])
        var px = [Float](repeating: 0, count: w * h * 4)
        px.withUnsafeMutableBytes { ctx.render(i, toBitmap: $0.baseAddress!, rowBytes: w * 16, bounds: CGRect(x: 0, y: 0, width: w, height: h), format: .RGBAf, colorSpace: espacio) }
        var rgb = [Float](repeating: 0, count: w * h * 3), mx: Float = 0
        px.withUnsafeBufferPointer { s in rgb.withUnsafeMutableBufferPointer { d in
            var a = 0, b = 0
            for _ in 0..<(w * h) { for c in 0..<3 { let v = max(0, min(s[a + c], 64)); d[b + c] = v.isFinite ? v : 0; mx = max(mx, v) }; a += 4; b += 3 }
        } }
        px = []
        if delRaw { rgb.withUnsafeMutableBufferPointer { carrete_limpia($0.baseAddress!, Int32(w), Int32(h)) } }
        else if hdr && mx > 1.05 { rgb.withUnsafeMutableBufferPointer { carrete_desmovil($0.baseAddress!, Int32(w), Int32(h)) } }
        else { // una foto sin HDR: a lo casi blanco se le devuelve algo de la luz que tenía
            rgb.withUnsafeMutableBufferPointer { d in for j in 0..<d.count where d[j] > 0.8 { let q = (min(d[j], 1) - 0.8) / 0.2; d[j] += q * q * q * 1.2 } }
        }
        return Escena(rgb: rgb, w: w, h: h)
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

    /// 1/metros por punto, o nada si no se puede calcular (entonces no hay fondo borroso).
    static func mapa(_ e: Luz.Escena, _ f: Foto) -> [Float]? {
        guard let m = modelo, let im = Luz.digital(e, lado: 1036) else { return nil }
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
        carrete_cercania(e.rgb, Int32(e.w), Int32(e.h), mapa, Int32(mw), Int32(mh), Float(f.focoX), Float(f.focoY), Float(f.metros), &sal)
        return sal
    }
    /// de 16 bits a 32 a mano, para no depender de Float16
    private static func media(_ h: UInt16) -> Float {
        let s: Float = h & 0x8000 != 0 ? -1 : 1, e = Int(h >> 10 & 31), m = Float(h & 1023)
        return e == 0 ? s * m * Float(pow(2.0, -24)) : s * (1 + m / 1024) * Float(pow(2.0, Double(e - 15)))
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

    // Prueba: la misma cámara y la misma película, en pequeño y sin cristales.
    func prueba(_ r: Rollo, _ f: Foto) {
        rapida.async {
            let u = Almacen.archivo(r.id, f.id, "orig")
            guard let e = Luz.abre(u, f, lado: 1200), let (im, _) = Self.revela(e, nil, r, f, lado: 1080, liso: true, aviso: { _, _ in true }), !self.fondo else { return }
            _ = Luz.guarda(im, Almacen.archivo(r.id, f.id, "prueba.jpg"), calidad: 0.85)
            let alta = im.height > im.width
            Task { @MainActor in Almacen.shared.cambia(r.id, f.id) { $0.alta = alta }; self.ultima = (r.id, f.id) }
        }
    }

    private static func revela(_ e: Luz.Escena, _ cerca: [Float]?, _ r: Rollo, _ f: Foto, lado: Int, liso: Bool, aviso: @escaping (Double, Int) -> Bool) -> (CGImage, CarreteFicha)? {
        final class Caja { let f: (Double, Int) -> Bool; init(_ f: @escaping (Double, Int) -> Bool) { self.f = f } }
        // con flash, la luz que cuenta es la suya: se da por buena la exposición
        let iso = Double(carrete_iso(r.pelicula)), ev = !f.flash ? f.ev : r.camara == "desechable" ? log2(100 * 100.0) - log2(iso / 100) : 10
        var a = CarreteAjustes(ev: Float(ev), comp: Float(f.comp), claro: 0, foco_x: Float(f.focoX), foco_y: Float(f.focoY), semilla: Int32(f.semilla), noche: !f.raw && f.ev < 8 ? 1 : 0, liso: liso ? 1 : 0, lado: Int32(lado), polvo: liso ? 0 : 1, sin_azar: 0)
        var s: UnsafeMutablePointer<UInt8>?, w: Int32 = 0, h: Int32 = 0, ficha = CarreteFicha()
        let caja = Unmanaged.passRetained(Caja(aviso)); defer { caja.release() }
        let cb: CarreteAviso = { q, x, n in Unmanaged<Caja>.fromOpaque(q!).takeUnretainedValue().f(Double(x), Int(n)) ? 1 : 0 }
        let bien = e.rgb.withUnsafeBufferPointer { p -> Int32 in
            if let c = cerca { return c.withUnsafeBufferPointer { carrete_revela(p.baseAddress!, Int32(e.w), Int32(e.h), $0.baseAddress!, r.camara, r.pelicula, &a, &s, &w, &h, &ficha, cb, caja.toOpaque()) } }
            return carrete_revela(p.baseAddress!, Int32(e.w), Int32(e.h), nil, r.camara, r.pelicula, &a, &s, &w, &h, &ficha, cb, caja.toOpaque())
        }
        defer { if let s { carrete_suelta(s) } }
        guard bien == 1, let s, let im = Luz.imagen(s, Int(w), Int(h)) else { return nil }
        return (im, ficha)
    }

    /// Revela lo que haya pendiente. Si la app se cierra, sigue por la foto en la que iba.
    @MainActor func sigue() {
        para = false
        guard !corriendo, !fondo else { return }
        guard let (r, f) = pendiente() else { UIApplication.shared.isIdleTimerDisabled = false; marcha = nil; return }
        // si una foto cierra la app o sale mal cuatro veces, se da por velada y se sigue con las demás
        if f.intentos >= 4 { Almacen.shared.cambia(r.id, f.id) { $0.fallo = true }; sigue(); return }
        Almacen.shared.cambia(r.id, f.id) { $0.intentos += 1 }
        corriendo = true
        UIApplication.shared.isIdleTimerDisabled = true        // la pantalla no se apaga mientras revela
        marcha = Marcha(rollo: r.id, foto: f.id, hecho: 0, fase: "Preparando la luz")
        cola.async {
            while ProcessInfo.processInfo.thermalState == .critical && !self.para { self.avisa(r, f, 0, "Dejando que el móvil se enfríe"); Thread.sleep(forTimeInterval: 5) }      // si el móvil quema, espera
            let ficha = autoreleasepool { self.una(r, f) }
            let parado = self.para || (self.fondo && ficha == nil)                 // se mira aquí: al volver a la app «para» ya se ha quitado
            Task { @MainActor in
                self.corriendo = false
                if let ficha { Almacen.shared.cambia(r.id, f.id) { $0.revelada = true; $0.ficha = ficha } }
                else if parado { Almacen.shared.cambia(r.id, f.id) { $0.intentos = 0 } }
                self.marcha = nil; self.sigue()
            }
        }
    }
    @MainActor private func pendiente() -> (Rollo, Foto)? {
        for r in Almacen.shared.rollos.reversed() where r.cerrado { if let f = r.fotos.first(where: { !$0.revelada && !$0.fallo }) { return (r, f) } }
        return nil
    }
    func aparta() { para = true }
    /// Pruebas que no dio tiempo a hacer antes de salir de la app.
    @MainActor func repasa() {
        guard let r = Almacen.shared.puesto else { return }
        for f in r.fotos where !FileManager.default.fileExists(atPath: Almacen.archivo(r.id, f.id, "prueba.jpg").path) { prueba(r, f) }
    }

    private func una(_ r: Rollo, _ f: Foto) -> String? {
        let u = Almacen.archivo(r.id, f.id, "orig"), t = Date()
        guard let e = Luz.abre(u, f, lado: 3600), !para, !fondo else { return nil }
        if let d = Luz.digital(e, lado: 1800) { _ = Luz.guarda(d, Almacen.archivo(r.id, f.id, "digital.jpg"), calidad: 0.85) }
        avisa(r, f, 0.05, "Midiendo distancias")
        let cerca = Distancias.mapa(e, f)
        if fondo { return nil }                  // a medias de medir: mejor empezarla de nuevo al volver
        let fases = ["En la cámara", "Revelando cristales", "Haciendo la copia"]
        var antes = -1.0
        guard let (im, k) = Self.revela(e, cerca, r, f, lado: 3130, liso: false, aviso: { x, n in
            let p = n == 0 ? 0.08 + 0.07 * x : n == 1 ? 0.15 + 0.75 * x : 0.90 + 0.10 * x
            if p - antes > 0.004 { antes = p; self.avisa(r, f, p, fases[n]) }
            return !self.para
        }) else { return nil }
        let nN = String(format: k.N == k.N.rounded() ? "%.0f" : "%.1f", k.N).replacingOccurrences(of: ".", with: ",")
        let fecha = DateFormatter(); fecha.dateFormat = "yyyy:MM:dd HH:mm:ss"; fecha.locale = Locale(identifier: "en_US_POSIX")
        let meta: [CFString: Any] = [kCGImagePropertyExifDictionary: [kCGImagePropertyExifDateTimeOriginal: fecha.string(from: f.fecha), kCGImagePropertyExifFocalLength: r.cam.focal, kCGImagePropertyExifFNumber: Double(k.N), kCGImagePropertyExifExposureTime: Double(k.t), kCGImagePropertyExifISOSpeedRatings: [r.peli.iso]] as [CFString: Any],
                                     kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFSoftware: "Carrete · " + r.peli.nombre, kCGImagePropertyTIFFModel: r.cam.nombre] as [CFString: Any]]
        guard Luz.guarda(im, Almacen.archivo(r.id, f.id, "jpg"), calidad: 0.95, meta) else { return nil }
        let seg = Int(Date().timeIntervalSince(t).rounded())
        print("REVELADA", r.pelicula, r.camara, seg, "s; cristales", k.cristales, "distancias", cerca != nil, "foco", k.foco_m, "ev", f.ev, "error", k.error_ev)
        return "f/\(nN), 1/\(Int((1 / k.t).rounded())) s. \(String(format: "%.0f", k.cristales / 1e9)) mil millones de cristales en \(seg) s"
    }
    private func avisa(_ r: Rollo, _ f: Foto, _ p: Double, _ s: String) { Task { @MainActor in if self.corriendo { self.marcha = Marcha(rollo: r.id, foto: f.id, hecho: p, fase: s) } } }
}
