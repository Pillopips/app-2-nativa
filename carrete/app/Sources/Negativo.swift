import SwiftUI
import UIKit

// MARK: - El cuarto oscuro: del negativo guardado al papel, a la caja de luz y a la hoja de contactos

struct Puntos { var b: [UInt8]; var w: Int; var h: Int }

/// Al revelar se guarda el negativo de cada foto (lo que tiñe cada capa, 1 MB). De ahí sale todo esto en un segundo, sin volver a revelar.
enum CuartoOscuro {
    private static let cola = DispatchQueue(label: "cuarto oscuro", qos: .userInitiated)
    private static let mostrador = DispatchQueue(label: "mostrador", qos: .userInteractive)
    /// Lo que puede esperar: las miniaturas de los negativos, la hoja, lo que se guarda en Fotos.
    static func hazlo<T>(_ f: @escaping () -> T) async -> T {
        _ = Laboratorio.shared            // es quien abre las tablas del motor
        return await withCheckedContinuation { k in cola.async { k.resume(returning: autoreleasepool { f() }) } }
    }
    /// Lo que alguien está mirando y espera (un papel, la luz, el negativo de la pantalla): no hace cola con lo demás, y el revelado se aparta mientras tanto.
    static func yaMismo<T>(_ f: @escaping () -> T) async -> T {
        _ = Laboratorio.shared
        return await withCheckedContinuation { k in mostrador.async { Turno.entra(); let x = autoreleasepool { f() }; Turno.sale(); k.resume(returning: x) } }
    }
    // dos colas pueden querer el mismo archivo a la vez: lo hace una, y la otra se lo encuentra hecho
    private static let unPapel = NSLock(), unNegativo = NSLock()

    /// Una imagen guardada, en números. `lado` 0: entera.
    static func lee(_ u: URL, lado: Int = 0) -> Puntos? {
        guard let s = CGImageSourceCreateWithURL(u as CFURL, nil) else { return nil }
        let mini: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: lado, kCGImageSourceCreateThumbnailWithTransform: true]
        guard let im = lado > 0 ? CGImageSourceCreateThumbnailAtIndex(s, 0, mini as CFDictionary) : CGImageSourceCreateImageAtIndex(s, 0, nil) else { return nil }
        let w = im.width, h = im.height
        var q = [UInt8](repeating: 0, count: w * h * 4)
        let bien = q.withUnsafeMutableBytes { p -> Bool in
            guard let c = CGContext(data: p.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
            c.draw(im, in: CGRect(x: 0, y: 0, width: w, height: h)); return true
        }
        guard bien else { return nil }
        var b = [UInt8](repeating: 0, count: w * h * 3)
        q.withUnsafeBufferPointer { s in b.withUnsafeMutableBufferPointer { d in var i = 0, j = 0; for _ in 0..<(w * h) { d[j] = s[i]; d[j + 1] = s[i + 1]; d[j + 2] = s[i + 2]; i += 4; j += 3 } } }
        return Puntos(b: b, w: w, h: h)
    }
    /// Los tintes del negativo. Los carretes de antes de la 0.6 no los guardaron: se sacan de la copia, con una diferencia pequeña.
    static func tintes(_ r: UUID, _ f: Foto, _ peli: String, lado: Int = 0) -> Puntos? {
        if let t = lee(Almacen.archivo(r, f.id, "tintes.jpg"), lado: lado) { return t }
        guard let c = lee(Almacen.archivo(r, f.id, "jpg"), lado: lado) else { return nil }
        var t = c
        return carrete_de_copia(c.b, Int32(c.w), Int32(c.h), peli, &t.b) == 1 ? t : nil
    }
    private static func hay(_ u: URL) -> Bool { FileManager.default.fileExists(atPath: u.path) }

    /// Hace la copia en un papel. La de sin papel no se toca.
    static func papel(_ r: Rollo, _ f: Foto, _ p: String) -> Bool {
        unPapel.lock(); defer { unPapel.unlock() }
        let u = Almacen.archivo(r.id, f.id, p + ".jpg"), copia = Almacen.archivo(r.id, f.id, "jpg")
        if hay(u) { return true }
        guard let t = tintes(r.id, f, r.pelicula), let c = lee(copia, lado: 600) else { return false }
        var s = [UInt8](repeating: 0, count: t.b.count)
        guard carrete_papel(t.b, Int32(t.w), Int32(t.h), c.b, Int32(c.w), Int32(c.h), r.pelicula, p, &s) == 1, let im = Luz.imagen(s, t.w, t.h) else { return false }
        var meta: [CFString: Any] = [:]
        if let o = CGImageSourceCreateWithURL(copia as CFURL, nil), let q = CGImageSourceCopyPropertiesAtIndex(o, 0, nil) as? [CFString: Any] {
            if var e = q[kCGImagePropertyExifDictionary] as? [CFString: Any] { e[kCGImagePropertyExifUserComment] = "\(e[kCGImagePropertyExifUserComment] as? String ?? ""); papel \(p)"; meta[kCGImagePropertyExifDictionary] = e }
            if var e = q[kCGImagePropertyTIFFDictionary] as? [CFString: Any] { e[kCGImagePropertyTIFFSoftware] = "\(e[kCGImagePropertyTIFFSoftware] as? String ?? "Carrete"), papel \(Papel.de(p)?.nombre ?? p)"; meta[kCGImagePropertyTIFFDictionary] = e }
        }
        return Luz.guarda(im, u, calidad: 0.95, meta)
    }
    static func hayPapel(_ r: UUID, _ f: UUID, _ p: String) -> Bool { hay(Almacen.archivo(r, f, p + ".jpg")) }
    /// La misma copia en pequeño, para verla al momento mientras se hace la buena.
    static func papelRapido(_ r: Rollo, _ f: Foto, _ p: String) -> UIImage? {
        guard let t = tintes(r.id, f, r.pelicula, lado: 1200), let c = lee(Almacen.archivo(r.id, f.id, "jpg"), lado: 600) else { return nil }
        var s = [UInt8](repeating: 0, count: t.b.count)
        guard carrete_papel(t.b, Int32(t.w), Int32(t.h), c.b, Int32(c.w), Int32(c.h), r.pelicula, p, &s) == 1 else { return nil }
        return Luz.imagen(s, t.w, t.h).map { UIImage(cgImage: $0) }
    }
    /// El negativo como se ve sobre la caja de luz.
    static func negativo(_ r: Rollo, _ f: Foto) -> URL? {
        unNegativo.lock(); defer { unNegativo.unlock() }
        let u = Almacen.archivo(r.id, f.id, "negativo.jpg")
        if hay(u) { return u }
        guard let t = tintes(r.id, f, r.pelicula, lado: 1800) else { return nil }
        var s = [UInt8](repeating: 0, count: t.b.count)
        guard carrete_negativo(t.b, Int32(t.w), Int32(t.h), r.pelicula, &s) == 1, let im = Luz.imagen(s, t.w, t.h) else { return nil }
        return Luz.guarda(im, u, calidad: 0.8) ? u : nil
    }
    /// Lo que salía de la copia anterior ya no vale.
    static func olvida(_ r: UUID, _ f: UUID) { for x in ["tintes", "negativo"] + (Papel.color + Papel.grises).map(\.id) { try? FileManager.default.removeItem(at: Almacen.archivo(r, f, x + ".jpg")) } }

    static func colores(_ peli: String, _ k: [Float] = [0.45, 0.45, 0.45]) -> [UIColor] {
        var s = [UInt8](repeating: 0, count: 18); _ = carrete_bordes(peli, k, &s)
        let v: [CGFloat] = s.map { CGFloat($0) / 255 }
        return stride(from: 0, to: 18, by: 3).map { (i: Int) -> UIColor in UIColor(red: v[i], green: v[i + 1], blue: v[i + 2], alpha: 1) }
    }

    /// La hoja de contactos: todas las tiras en el mismo papel y con la misma luz de ampliadora, la que pide la foto de en medio.
    static func hoja(_ r: Rollo) -> URL? {
        let d = Almacen.raiz.appendingPathComponent(r.id.uuidString), firma: String = r.fotos.map { "\($0.id)\($0.vez ?? 0)\($0.revelada)" }.joined()
        var marca: UInt64 = 5381; for x in firma.utf8 { marca = marca &* 33 &+ UInt64(x) }
        let u = d.appendingPathComponent("hoja-\(marca).jpg")
        if hay(u) { return u }
        for v in (try? FileManager.default.contentsOfDirectory(at: d, includingPropertiesForKeys: nil)) ?? [] where v.lastPathComponent.hasPrefix("hoja-") { try? FileManager.default.removeItem(at: v) }
        var t: [UUID: Puntos] = [:], ks: [[Float]] = []
        for f in r.fotos where f.revelada {
            autoreleasepool {
                guard let q = tintes(r.id, f, r.pelicula, lado: 640), let c = lee(Almacen.archivo(r.id, f.id, "jpg"), lado: 300) else { return }
                var k: [Float] = [0, 0, 0]
                if carrete_hoja_luz(q.b, Int32(q.w), Int32(q.h), c.b, Int32(c.w), Int32(c.h), r.pelicula, &k) == 1 { t[f.id] = q; ks.append(k) }
            }
        }
        guard !ks.isEmpty else { return nil }
        var k: [Float] = [0, 0, 0]; for c in 0..<3 { let v: [Float] = ks.map { $0[c] }.sorted(); k[c] = v[v.count / 2] }
        let col = colores(r.pelicula, k)
        let cuadros = r.fotos.map { f -> Tira.Cuadro in
            guard let q = t[f.id] else { return Tira.Cuadro(im: nil, alta: f.alta) }
            var s = [UInt8](repeating: 0, count: q.b.count)
            let bien = carrete_hoja_foto(q.b, Int32(q.w), Int32(q.h), r.pelicula, k, &s) == 1
            return Tira.Cuadro(im: bien ? Luz.imagen(s, q.w, q.h).map { UIImage(cgImage: $0) } : nil, alta: q.h > q.w)
        }
        let n = Tira.cuantas(cuadros.count), e: CGFloat = 16, m: CGFloat = 6; let w: CGFloat = Tira.largo + 2 * m, h: CGFloat = CGFloat(n) * 36 - 1 + 2 * m      // 16 puntos por milímetro
        let fm = UIGraphicsImageRendererFormat(); fm.scale = 1; fm.opaque = true
        let im = UIGraphicsImageRenderer(size: CGSize(width: w * e, height: h * e), format: fm).image { c in
            let g = c.cgContext
            g.setFillColor(col[4].cgColor); g.fill(CGRect(x: 0, y: 0, width: w * e, height: h * e)); g.scaleBy(x: e, y: e)
            g.setFillColor(col[5].cgColor); g.fill(CGRect(x: m - 1.5, y: m - 1.5, width: Tira.largo + 3, height: h - 2 * m + 3))
            for i in 0..<n { g.saveGState(); g.translateBy(x: m, y: m + CGFloat(i) * 36); Tira.dibuja(g, Array(cuadros[(i * 3)..<min(i * 3 + 3, cuadros.count)]), desde: i * 3, nombre: r.peli.nombre, borde: col[2], letra: col[3], hueco: col[5]); g.restoreGState() }
        }
        guard let cg = im.cgImage else { return nil }
        return Luz.guarda(cg, u, calidad: 0.9, [kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFSoftware: "Carrete \(Version.corta) · " + r.peli.nombre] as [CFString: Any]]) ? u : nil
    }
}

// MARK: - La tira de 35 mm, en milímetros de verdad

enum Tira {
    struct Cuadro { var im: UIImage?; var alta: Bool }
    static let largo: CGFloat = 116, alto: CGFloat = 35, paso: CGFloat = 39      // tres fotogramas de 38 mm
    static func cuantas(_ n: Int) -> Int { (n + 2) / 3 }
    static func sitio(_ i: Int) -> CGRect { CGRect(x: 2 + CGFloat(i) * 38, y: 5.5, width: 36, height: 24) }

    /// `g` viene ya a escala: una unidad es un milímetro. `sigue`: la película continúa por los dos lados, sin corte.
    static func dibuja(_ g: CGContext, _ cs: [Cuadro], desde: Int, nombre: String, borde: UIColor, letra: UIColor, hueco: UIColor, sigue: Bool = false) {
        let L = CGFloat(cs.count) * 38 + (sigue ? 4 : 2)
        g.setFillColor(borde.cgColor); g.fill(CGRect(x: 0, y: 0, width: L, height: alto))
        g.setFillColor(hueco.cgColor)
        for k in 0...(cs.count * 8) { let x = 0.45 + CGFloat(k) * 4.75; if x + 2 > L { break }; for y in [2.0, 30.2] as [CGFloat] { g.addPath(CGPath(roundedRect: CGRect(x: x, y: y, width: 1.98, height: 2.79), cornerWidth: 0.5, cornerHeight: 0.5, transform: nil)) } }
        g.fillPath()
        UIGraphicsPushContext(g); defer { UIGraphicsPopContext() }
        let at: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 1.4, weight: .bold, width: .condensed), .foregroundColor: letra]
        for (i, c) in cs.enumerated() {
            let x = 2 + CGFloat(i) * 38, n = desde + i + 1
            (nombre.uppercased() as NSString).draw(at: CGPoint(x: x + 4, y: 0.15), withAttributes: at); ("CARRETE" as NSString).draw(at: CGPoint(x: x + 28, y: 0.15), withAttributes: at)
            ("\(n)" as NSString).draw(at: CGPoint(x: x + 9, y: 33.15), withAttributes: at); ("\(n)A" as NSString).draw(at: CGPoint(x: x + 28, y: 33.15), withAttributes: at)
            g.setFillColor(letra.cgColor); g.move(to: CGPoint(x: x + 7.4, y: 34.6)); g.addLine(to: CGPoint(x: x + 8.4, y: 34.05)); g.addLine(to: CGPoint(x: x + 7.4, y: 33.5)); g.fillPath()
            let q = sitio(i)
            guard let im = c.im else { g.setFillColor(letra.withAlphaComponent(0.12).cgColor); g.fill(q); continue }
            // en la tira todas van tumbadas: las hechas de pie salen giradas, como en un carrete de verdad
            g.saveGState(); g.clip(to: q); g.interpolationQuality = .high
            if c.alta { g.translateBy(x: q.midX, y: q.midY); g.rotate(by: -.pi / 2); im.draw(in: CGRect(x: -12, y: -18, width: 24, height: 36)) } else { im.draw(in: q) }
            g.restoreGState()
        }
    }
}
