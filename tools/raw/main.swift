// Abre RAW de varias cámaras con el motor de la app (el mismo código que en el iPhone) y los compara con el JPG que lleva dentro cada uno.
// uso: raw <archivo RAW> <carpeta de salida>   (uno por ejecución, como en el iPhone: con muchos seguidos el Mac de pruebas se queda sin memoria
// gráfica y salen en negro)
import CoreImage
import Foundation
import ImageIO
import Metal
import UniformTypeIdentifiers

let args = CommandLine.arguments
let input = URL(fileURLWithPath: args[1]), outDir = URL(fileURLWithPath: args[2])
let eng = ImageEngine.shared, srgb = CGColorSpace(name: CGColorSpace.sRGB)!
let H: CGFloat = 300
func small(_ c: CIImage) -> CGImage? {
    let m = c.transformed(by: CGAffineTransform(translationX: -c.extent.minX, y: -c.extent.minY)), k = H / m.extent.height
    return eng.context.createCGImage(m.transformed(by: CGAffineTransform(scaleX: k, y: k)), from: CGRect(x: 0, y: 0, width: (m.extent.width * k).rounded(.down), height: H), format: .RGBA8, colorSpace: srgb)
}
/// Media de claridad y de color (Lab) de una imagen pequeña.
func tone(_ g: CGImage) -> (Float, Float, Float, Float) {
    let n = 64
    var b = [UInt8](repeating: 0, count: n * n * 4)
    let c = CGContext(data: &b, width: n, height: n, bitsPerComponent: 8, bytesPerRow: n * 4, space: srgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    c.draw(g, in: CGRect(x: 0, y: 0, width: n, height: n))
    var s: (Float, Float, Float, Float) = (0, 0, 0, 0)
    for i in 0..<(n * n) {
        let l = StyleFX.lab(Float(b[i * 4]) / 255, Float(b[i * 4 + 1]) / 255, Float(b[i * 4 + 2]) / 255)
        s.0 += l.0; s.1 += l.1; s.2 += l.2; s.3 += (l.1 * l.1 + l.2 * l.2).squareRoot()
    }
    let k = 1 / Float(n * n)
    return (s.0 * k, s.1 * k, s.2 * k, s.3 * k)
}
var rows: [[CGImage]] = [], names: [String] = [], bad = 0
for f in [input] {
    let n = f.lastPathComponent
    guard let d = try? Data(contentsOf: f) else { continue }
    // igual que al importar: el tipo sale de los bytes
    let type = PhotoLoader.type(of: d)
    let t0 = Date()
    guard let o = PhotoOpener.open(data: d, typeId: type?.identifier) else {
        print("RAW \(n): NO SE ABRE · tipo \(type?.identifier ?? "desconocido") · \(d.count / 1_000_000) MB"); bad += 1; continue
    }
    let t1 = Date()
    guard let p = try? o.session.preview(Edit()), let a = small(p) else { print("RAW \(n): no se revela"); bad += 1; continue }
    let look = FilterLibrary.shared.filters.first.map { $0.id }
    var row = [a]
    var e = Edit(); e.filterId = look
    if let q = try? o.session.preview(e), let g = small(q) { row.append(g) }
    let t2 = Date()
    func out(_ n: String, _ f: () throws -> Data) -> Data? { do { return try f() } catch { print("  \(n):", error.localizedDescription); return nil } }
    let jpg = out("JPG") { try o.session.exportSDR(Edit(), props: o.props) }
    let hdr = o.isHDR ? out("HDR") { try o.session.exportHDR(Edit(), props: o.props) } : nil
    // lo exportado tiene que ser la misma foto que la vista previa
    func same(_ d: Data?) -> String {
        guard let d, let c = CIImage(data: d, options: [.applyOrientationProperty: true]), let g = small(c) else { return "no sale" }
        let x = tone(g), y = tone(a); return x.0 < 1.5 && y.0 > 4 ? "NEGRO" : String(format: "%+.1f", x.0 - y.0)
    }
    var cmp = "sin JPG dentro para comparar"
    // el JPG de la cámara que va dentro del RAW
    let opts = [kCGImageSourceCreateThumbnailFromImageAlways: false, kCGImageSourceCreateThumbnailFromImageIfAbsent: false, kCGImageSourceCreateThumbnailWithTransform: true] as CFDictionary
    if let src = CGImageSourceCreateWithData(d as CFData, nil), let th = CGImageSourceCreateThumbnailAtIndex(src, 0, opts), let g = small(CIImage(cgImage: th)) {
        row.insert(g, at: 0)
        let x = tone(a), y = tone(g)
        cmp = String(format: "frente al JPG de la cámara: claridad %+.1f · verde-rojo %+.1f · azul-amarillo %+.1f · color ×%.2f", x.0 - y.0, x.1 - y.1, x.2 - y.2, x.3 / max(y.3, 0.5))
        if abs(Float(a.width) / Float(a.height) - Float(g.width) / Float(g.height)) > 0.08 { cmp += " · ENCUADRE DISTINTO" }
    }
    let model = ((o.props[kCGImagePropertyTIFFDictionary as String] as? [String: Any])?[kCGImagePropertyTIFFModel as String] as? String) ?? "?"
    print(String(format: "RAW %@: %@ · raw %@ · %d × %d · abre %.2f s · exporta %.2f s · JPG %.1f MB · HDR %.1f MB · %@", n, model, o.isRaw ? "sí" : (o.camera ? "NO (JPG de la cámara)" : "NO"), o.session.width, o.session.height,
                 t1.timeIntervalSince(t0), Date().timeIntervalSince(t2), Double(jpg?.count ?? 0) / 1e6, Double(hdr?.count ?? 0) / 1e6, cmp))
    if (!o.isRaw && !o.camera) || jpg == nil { bad += 1 }
    print("  claridad de la vista previa", tone(a).0, "· JPG", same(jpg), "· HDR", same(hdr))
    names.append(n); rows.append(row)
    eng.trim()
}
// láminas: JPG de la cámara | la app | la app con un filtro
for (k, part) in stride(from: 0, to: rows.count, by: 6).map({ Array(rows[$0..<min(rows.count, $0 + 6)]) }).enumerated() {
    let W = part.map { $0.reduce(0) { $0 + $1.width + 4 } }.max() ?? 1, h = part.count * (Int(H) + 4)
    let c = CGContext(data: nil, width: W, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: srgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    for (j, r) in part.enumerated() { var x = 0; for im in r { c.draw(im, in: CGRect(x: x, y: h - (j + 1) * (Int(H) + 4), width: im.width, height: im.height)); x += im.width + 4 } }
    let d = CGImageDestinationCreateWithURL(outDir.appendingPathComponent("\(input.deletingPathExtension().lastPathComponent)\(k == 0 ? "" : "-\(k)").jpg") as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(d, c.makeImage()!, [kCGImageDestinationLossyCompressionQuality: 0.75] as CFDictionary)
    CGImageDestinationFinalize(d)
}
if bad > 0 { print("con problemas:", names) }
