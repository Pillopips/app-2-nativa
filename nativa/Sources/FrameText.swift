import CoreGraphics
import CoreText
import Foundation
import ImageIO
import Metal

/// Textura de texto de los marcos Escáner (7) y Tira 35 mm (9), más la info que necesita el sombreador.
/// Port de frReadMeta / frInfoLine / frTextEnsure del editor web.
struct FrameTextInfo {
    /// 4096 x 256 RGBA8 con mipmaps (texto blanco sobre negro; el sombreador lee .r). nil = el estilo no lleva texto.
    var texture: MTLTexture?
    /// uFrTw: ancho útil en texels de cada fila (0 marca, 1 números + datos, 2 datos de la foto, 3 sin usar).
    var widths: SIMD4<Float>
    /// uFrTc: color del texto (el de la película elegida por la semilla).
    var color: SIMD3<Float>
}

/// Datos de la foto que salen en el marco (lo mismo que lee frReadMeta del web).
struct FrameMeta {
    var name: String = "FOTO"     // nombre del archivo sin extensión
    var date: Date = Date()       // fecha del archivo (si la foto no trae fecha)
    var make: String = ""
    var model: String = ""
    var iso: Int = 0
    var exp: Double = 0           // tiempo de exposición en s
    var fn: Double = 0            // número f
    var fl: Double = 0            // focal real en mm
    var dt: String = ""           // "AAAA:MM:DD hh:mm:ss"
}

/// Tamaño del lienzo con marco (withCanvas del web).
enum FrameCanvas {
    /// Márgenes de cada estilo en unidades de T: (x, arriba, abajo). Igual que FR_M del web y frMargins del sombreador.
    static func margins(style st: Int, portrait pt: Bool) -> (x: Double, top: Double, bottom: Double) {
        switch st {
        case 2: return (0.85, 0.85, 2.89)
        case 3: return (1.7, 1.7, 1.7)
        case 4: return (1.1, 1.1, 3.6)
        case 5: return (1.3, 1.3, 1.3)
        case 6: return (1.25, 1.25, 1.25)
        case 7: return (1.0, 1.0, 1.9)
        case 9: return pt ? (1.9, 0.35, 0.35) : (0.35, 1.9, 1.9)
        default: return (1.0, 1.0, 1.0)
        }
    }

    /// Hay marco en esta edición (enabled = false en Recortar y en Pincel, como en el web).
    static func isOn(_ edit: Edit, enabled: Bool = true) -> Bool {
        // Grosor a 0 = sin borde (ni lienzo cuadrado), como en VSCO
        return enabled && edit[P.frStyle] > 0.5 && edit[P.frThick] > 0.001
    }

    /// Tamaño del lienzo (= textura de salida) para un recorte de outW x outH px.
    /// «Mantener formato» (frFit 0): el lienzo es el recorte y la foto se encoge dentro.
    /// «Bordes iguales» (frFit 1): el lienzo crece lo justo para el marco y la foto no se encoge.
    /// «Cuadrado» (frFit 2, como los bordes de VSCO): el lienzo es cuadrado y la foto, sin encogerse, va en el centro.
    static func size(edit: Edit, outW: Int, outH: Int, enabled: Bool = true) -> (w: Int, h: Int) {
        if !isOn(edit, enabled: enabled) { return (outW, outH) }
        if !(edit[P.frFit] > 0.5) { return (outW, outH) }
        let st = FrameText.jsRound(Double(edit[P.frStyle]))
        let w = Double(outW)
        let h = Double(outH)
        let thick = Double(edit[P.frThick])
        let t = min(w, h) * (0.012 + 0.2 * thick)
        let m = margins(style: st, portrait: outH > outW)
        let cw = FrameText.jsRound(w + 2.0 * m.x * t)
        let vertical = m.top + m.bottom
        let ch = FrameText.jsRound(h + vertical * t)
        if edit[P.frFit] > 1.5 { let side = max(1, max(cw, ch)); return (side, side) }
        return (max(1, cw), max(1, ch))
    }
}

enum FrameText {
    static let texW = 4096
    static let texH = 256

    /// Nombres de la interfaz (índice = frStyle). En el web, Paspartú (3) y Washi (5) están ocultos de momento.
    static let styleNames: [String] = ["Sin marco", "Liso", "Polaroid", "Paspartú", "Instax", "Washi",
                                       "Tinta", "Escáner", "Película 35", "Tira 35 mm"]
    static let visibleStyles: [Int] = [0, 1, 2, 4, 6, 7, 8, 9]

    /// Películas: nombre del borde y color del texto.
    static let stocks: [(String, SIMD3<Float>)] = [
        ("KODAK PORTRA 400", SIMD3<Float>(1, 0.62, 0.15)),
        ("KODAK GOLD 200", SIMD3<Float>(1, 0.78, 0.15)),
        ("KODAK EKTAR 100", SIMD3<Float>(1, 0.6, 0.2)),
        ("FUJI SUPERIA 400", SIMD3<Float>(0.55, 0.92, 0.4)),
        ("CINESTILL 800T", SIMD3<Float>(1, 0.5, 0.2)),
        ("ILFORD HP5 PLUS 400", SIMD3<Float>(0.95, 0.95, 0.9)),
        ("KODAK TRI-X 400", SIMD3<Float>(1, 0.85, 0.3)),
        ("ILFORD DELTA 100", SIMD3<Float>(0.95, 0.95, 0.9)),
        ("AGFA VISTA 200", SIMD3<Float>(1, 0.55, 0.15)),
        ("KODAK T-MAX 400", SIMD3<Float>(1, 0.85, 0.3)),
        ("FUJICOLOR C200", SIMD3<Float>(0.5, 0.9, 0.45)),
        ("LOMOGRAPHY 400", SIMD3<Float>(1, 0.7, 0.3))
    ]

    static let emptyInfo = FrameTextInfo(texture: nil, widths: SIMD4<Float>(1, 1, 1, 1), color: SIMD3<Float>(1, 0.6, 0.15))

    private static let lock = NSLock()
    private static var cacheKey: String = ""
    private static var cacheInfo: FrameTextInfo? = nil
    private static var ownQueue: MTLCommandQueue? = nil

    // MARK: - API

    /// Textura de texto para esta edición. Devuelve `texture == nil` si el estilo no lleva texto (solo 7 y 9 lo usan).
    /// props = propiedades de CGImageSourceCopyPropertiesAtIndex; fileName = nombre del archivo (p. ej. "IMG_1234.HEIC");
    /// fileDate = fecha del archivo o de creación del recurso (si la foto no trae fecha EXIF).
    static func make(edit: Edit, props: [String: Any], fileName: String?, fileDate: Date?,
                     device: MTLDevice, queue: MTLCommandQueue? = nil) -> FrameTextInfo {
        let st = jsRound(Double(edit[P.frStyle]))
        if st != 7 && st != 9 { return emptyInfo }
        let m = meta(props: props, fileName: fileName, fileDate: fileDate)
        let seed = jsRound(Double(edit[P.frSeed]))
        let info = infoLine(m)
        let key = "\(seed)|\(info)|\(m.name)"
        lock.lock()
        defer { lock.unlock() }
        if key == cacheKey, let c = cacheInfo { return c }
        guard let made = render(meta: m, seed: seed, info: info, device: device, queue: queue) else { return emptyInfo }
        cacheKey = key
        cacheInfo = made
        return made
    }

    /// Versión corta con la firma sugerida (sin nombre ni fecha de archivo).
    static func texture(edit: Edit, props: [String: Any], device: MTLDevice) -> (MTLTexture?, SIMD4<Float>, SIMD3<Float>) {
        let r = make(edit: edit, props: props, fileName: nil, fileDate: nil, device: device)
        return (r.texture, r.widths, r.color)
    }

    // MARK: - Datos de la foto

    static func meta(props: [String: Any], fileName: String?, fileDate: Date?) -> FrameMeta {
        var m = FrameMeta()
        if let fn = fileName, !fn.isEmpty { m.name = stripExtension(fn) }
        if let d = fileDate { m.date = d }
        let tiff = props[kCGImagePropertyTIFFDictionary as String] as? [String: Any] ?? [:]
        let exif = props[kCGImagePropertyExifDictionary as String] as? [String: Any] ?? [:]
        m.make = str(tiff[kCGImagePropertyTIFFMake as String])
        m.model = str(tiff[kCGImagePropertyTIFFModel as String])
        // la fecha original del EXIF manda; si no, la DateTime del TIFF
        if let dto = exif[kCGImagePropertyExifDateTimeOriginal as String] {
            m.dt = str(dto)
        } else {
            m.dt = str(tiff[kCGImagePropertyTIFFDateTime as String])
        }
        m.exp = num(exif[kCGImagePropertyExifExposureTime as String])
        m.fn = num(exif[kCGImagePropertyExifFNumber as String])
        m.fl = num(exif[kCGImagePropertyExifFocalLength as String])
        let isoAny = exif[kCGImagePropertyExifISOSpeedRatings as String]
        var iso: Double = 0
        if let arr = isoAny as? [Any], let first = arr.first { iso = num(first) } else { iso = num(isoAny) }
        // mismos límites que el web
        if !(m.exp >= 1.0 / 20000.0 && m.exp < 3600) { m.exp = 0 }
        if !(m.fn >= 0.7 && m.fn <= 64) { m.fn = 0 }
        if !(m.fl >= 1 && m.fl <= 2000) { m.fl = 0 }
        if !(iso >= 6 && iso <= 3_200_000) { iso = 0 }
        m.iso = Int(iso)
        return m
    }

    /// Línea de datos (fila 2): cámara, ISO, velocidad, diafragma, focal y fecha, separados por 3 espacios, en mayúsculas.
    static func infoLine(_ m: FrameMeta) -> String {
        var parts: [String] = []
        var cam = m.model
        if !m.make.isEmpty && !m.model.isEmpty && !m.model.uppercased().hasPrefix(m.make.uppercased()) {
            cam = m.make + " " + m.model
        }
        cam = cam.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cam.isEmpty { parts.append(cam) }
        if m.iso > 0 { parts.append("ISO \(m.iso)") }
        if m.exp > 0 {
            if m.exp >= 1 {
                let d = m.exp >= 10 ? 0 : 1
                parts.append(jsFixed(m.exp, d) + "S")
            } else {
                parts.append("1/\(jsRound(1.0 / m.exp))")
            }
        }
        if m.fn > 0 { parts.append("F" + stripDotZero(jsFixed(m.fn, 1))) }
        if m.fl > 0 {
            let d = m.fl < 10 ? 1 : 0
            parts.append(stripDotZero(jsFixed(m.fl, d)) + "MM")
        }
        parts.append(dateText(m))
        if parts.count < 3 { parts.insert(m.name, at: 0) }
        return parts.joined(separator: "   ").uppercased()
    }

    // MARK: - Dibujo

    private static func render(meta m: FrameMeta, seed: Int, info: String, device: MTLDevice,
                               queue: MTLCommandQueue?) -> FrameTextInfo? {
        // película elegida por la semilla (mismo hash que el web: (seed * 2654435761) >>> 0)
        let prod: Int64 = Int64(seed) &* 2654435761
        let modv: Int64 = 4294967296
        var u32: Int64 = prod % modv
        if u32 < 0 { u32 += modv }
        let frac: Double = Double(u32) / 4294967296.0
        let n = stocks.count
        let si = Int((frac * Double(n)).rounded(.down)) % n
        let stock = stocks[si]

        // número de fotograma: el último grupo de cifras del nombre del archivo; si no hay, sale de la semilla
        let base: Int = lastNumber(m.name) ?? (1 + seed % 36)

        // datos de la fila 1
        var dat: [String] = []
        if m.iso > 0 { dat.append("ISO \(m.iso)") }
        if m.fn > 0 { dat.append("F" + stripDotZero(jsFixed(m.fn, 1))) }
        if m.exp > 0 {
            if m.exp >= 1 { dat.append(jsFixed(m.exp, 1) + "S") } else { dat.append("1/\(jsRound(1.0 / m.exp))") }
        }
        if m.fl > 0 {
            let d = m.fl < 10 ? 1 : 0
            dat.append(stripDotZero(jsFixed(m.fl, d)) + "MM")
        }
        let dtx: String = info.components(separatedBy: "   ").last ?? ""
        if dat.isEmpty { dat.append(dtx) }
        let arrow = "\u{25B8}"
        let unit = arrow + " " + dat.joined(separator: "  " + arrow + " ") + "    "

        let bpr = texW * 4
        let cs = CGColorSpaceCreateDeviceRGB()
        let bmInfo = CGImageAlphaInfo.premultipliedLast.rawValue
        guard let ctx = CGContext(data: nil, width: texW, height: texH, bitsPerComponent: 8, bytesPerRow: bpr,
                                  space: cs, bitmapInfo: bmInfo) else { return nil }
        ctx.setFillColor(CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: texW, height: texH))
        ctx.setShouldAntialias(true)
        ctx.setAllowsAntialiasing(true)
        ctx.setShouldSmoothFonts(false)
        ctx.textMatrix = .identity
        let font = makeFont()

        // fila 0: «PELÍCULA   ▸ 12   ▸ 12A   » repetido; fila 1: «▸ ISO 100  ▸ F1.8 ...    12    » repetido
        let row0: (Int) -> String = { k in
            let num = "\(base + k)"
            return stock.0 + "   " + arrow + " " + num + "   " + arrow + " " + num + "A   "
        }
        let row1: (Int) -> String = { k in
            return unit + "\(base + k)" + "    "
        }
        let w0 = fillRow(ctx: ctx, row: 0, font: font, piece: row0)
        let w1 = fillRow(ctx: ctx, row: 1, font: font, piece: row1)
        let line2 = makeLine(info, font: font)
        draw(line2, ctx: ctx, row: 2)
        let w2 = min(Double(texW), lineWidth(line2))

        guard let data = ctx.data else { return nil }
        let desc = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: texW, height: texH, mipmapped: true)
        desc.usage = [.shaderRead, .renderTarget]
        desc.storageMode = .shared
        guard let tex = device.makeTexture(descriptor: desc) else { return nil }
        // la fila 0 de memoria del contexto es la de ARRIBA: así v = y desde arriba / 256, como el lienzo del web sin FLIP_Y
        tex.replace(region: MTLRegionMake2D(0, 0, texW, texH), mipmapLevel: 0, withBytes: data, bytesPerRow: bpr)
        if let q = queue ?? defaultQueue(device), let cb = q.makeCommandBuffer(), let blit = cb.makeBlitCommandEncoder() {
            blit.generateMipmaps(for: tex)
            blit.endEncoding()
            cb.commit()
            cb.waitUntilCompleted()
        }
        let widths = SIMD4<Float>(Float(w0), Float(w1), Float(w2), 1)
        return FrameTextInfo(texture: tex, widths: widths, color: stock.1)
    }

    /// Repite el texto hasta pasar de 4200 px y lo dibuja en la fila; devuelve 4096 (como el web).
    private static func fillRow(ctx: CGContext, row: Int, font: CTFont, piece: (Int) -> String) -> Double {
        var t = ""
        var k = 0
        var line = makeLine(t, font: font)
        while lineWidth(line) < 4200 && k < 400 {
            t += piece(k)
            k += 1
            line = makeLine(t, font: font)
        }
        draw(line, ctx: ctx, row: row)
        return Double(texW)
    }

    /// Línea base en y = row*64 + 50 contando desde arriba. El contexto tiene el origen abajo (y hacia arriba).
    private static func draw(_ line: CTLine, ctx: CGContext, row: Int) {
        let yTop = row * 64 + 50
        ctx.textPosition = CGPoint(x: 0, y: CGFloat(texH - yTop))
        CTLineDraw(line, ctx)
    }

    /// '600 62px "Courier New"' con letterSpacing 3px: en Safari el 600 de Courier New es la negrita.
    private static func makeFont() -> CTFont {
        let names: [String] = ["CourierNewPS-BoldMT", "Courier-Bold", "Menlo-Bold"]
        for n in names {
            let f = CTFontCreateWithName(n as CFString, 62, nil)
            let ps = CTFontCopyPostScriptName(f) as String
            if ps == n { return f }
        }
        return CTFontCreateWithName("Courier" as CFString, 62, nil)
    }

    private static func makeLine(_ s: String, font: CTFont) -> CTLine {
        let white = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
        var attrs: [NSAttributedString.Key: Any] = [:]
        attrs[NSAttributedString.Key(rawValue: kCTFontAttributeName as String)] = font
        attrs[NSAttributedString.Key(rawValue: kCTKernAttributeName as String)] = NSNumber(value: 3.0)
        attrs[NSAttributedString.Key(rawValue: kCTForegroundColorAttributeName as String)] = white
        let a = NSAttributedString(string: s, attributes: attrs)
        return CTLineCreateWithAttributedString(a as CFAttributedString)
    }

    private static func lineWidth(_ line: CTLine) -> Double {
        return Double(CTLineGetTypographicBounds(line, nil, nil, nil))
    }

    private static func defaultQueue(_ device: MTLDevice) -> MTLCommandQueue? {
        if let q = ownQueue, q.device === device { return q }
        let q = device.makeCommandQueue()
        ownQueue = q
        return q
    }

    // MARK: - Utilidades con el mismo resultado que JS

    /// Math.round de JS (mitades hacia arriba)
    static func jsRound(_ x: Double) -> Int {
        return Int((x + 0.5).rounded(.down))
    }

    /// Number.prototype.toFixed de JS para x >= 0
    static func jsFixed(_ x: Double, _ digits: Int) -> String {
        let p = pow(10.0, Double(digits))
        let n = (x * p).rounded(.toNearestOrAwayFromZero)
        if digits == 0 { return String(Int(n)) }
        let fmt = "%." + String(digits) + "f"
        return String(format: fmt, n / p)
    }

    /// .replace(/\.0$/, '')
    static func stripDotZero(_ s: String) -> String {
        if s.hasSuffix(".0") { return String(s.dropLast(2)) }
        return s
    }

    /// .replace(/\.[^.]+$/, '')
    static func stripExtension(_ s: String) -> String {
        guard let dot = s.lastIndex(of: ".") else { return s }
        let after = s.index(after: dot)
        if after == s.endIndex { return s }
        return String(s[s.startIndex..<dot])
    }

    /// Último grupo de cifras ASCII del texto: /(\d+)(?!.*\d)/
    static func lastNumber(_ s: String) -> Int? {
        var run = ""
        var last = ""
        for ch in s.unicodeScalars {
            if ch.value >= 48 && ch.value <= 57 {
                run.unicodeScalars.append(ch)
            } else {
                if !run.isEmpty { last = run }
                run = ""
            }
        }
        if !run.isEmpty { last = run }
        if last.isEmpty { return nil }
        return Int(last)
    }

    /// "AAAA:MM:DD ..." → "AAAA.MM.DD"; sin fecha en la foto, la del archivo en UTC (toISOString del web)
    static func dateText(_ m: FrameMeta) -> String {
        if !m.dt.isEmpty {
            let c: [Unicode.Scalar] = Array(m.dt.unicodeScalars)
            if c.count >= 10 && c[4] == ":" && c[7] == ":" {
                let digitIdx: [Int] = [0, 1, 2, 3, 5, 6, 8, 9]
                var ok = true
                for i in digitIdx where !(c[i].value >= 48 && c[i].value <= 57) { ok = false }
                if ok {
                    var out = ""
                    for i in 0..<10 { out.unicodeScalars.append(c[i] == ":" ? "." : c[i]) }
                    return out
                }
            }
            return m.dt
        }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "yyyy.MM.dd"
        return f.string(from: m.date)
    }

    private static func str(_ v: Any?) -> String {
        guard let v = v else { return "" }
        if let s = v as? String { return s.trimmingCharacters(in: .whitespacesAndNewlines) }
        return ""
    }

    private static func num(_ v: Any?) -> Double {
        guard let v = v else { return 0 }
        if let n = v as? NSNumber { return n.doubleValue }
        if let d = v as? Double { return d }
        if let s = v as? String { return Double(s) ?? 0 }
        return 0
    }
}
