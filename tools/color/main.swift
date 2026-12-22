// Comprueba los colores vivos (P3) pasando una carta por el motor COMPLETO de la app en un Mac.
import CoreImage
import Foundation
import ImageIO
import UniformTypeIdentifiers

let eng = ImageEngine.shared
print("GPU:", eng.device.name, "· error:", eng.initError ?? "ninguno")
let p3 = CGColorSpace(name: CGColorSpace.displayP3)!, sr = CGColorSpace(name: CGColorSpace.sRGB)!
let names = ["rojo", "verde", "azul", "naranja", "magenta", "cian", "piel", "gris"]
let pat: [[Int]] = [[255, 0, 0], [0, 255, 0], [0, 0, 255], [255, 128, 0], [230, 20, 160], [0, 220, 230], [215, 165, 140], [128, 128, 128]]
let W = 1600, H = 800

func chart(_ sp: CGColorSpace) -> CIImage {
    var px = [UInt8](repeating: 255, count: W * H * 4)
    for y in 0..<H { for x in 0..<W {
        let c = pat[(y / 400) * 4 + x / 400], i = (y * W + x) * 4
        px[i] = UInt8(c[0]); px[i + 1] = UInt8(c[1]); px[i + 2] = UInt8(c[2])
    } }
    let c = CGContext(data: &px, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: sp, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    return CIImage(cgImage: c.makeImage()!)
}
func read(_ d: Data, _ sp: CGColorSpace) -> [[Int]] {
    let im = CIImage(data: d)!
    var px = [UInt8](repeating: 0, count: W * H * 4)
    eng.context.render(im, toBitmap: &px, rowBytes: W * 4, bounds: CGRect(x: 0, y: 0, width: W, height: H), format: .RGBA8, colorSpace: sp)
    return (0..<8).map { k in let i = (((k / 4) * 400 + 200) * W + (k % 4) * 400 + 200) * 4; return [Int(px[i]), Int(px[i + 1]), Int(px[i + 2])] }
}
func show(_ t: String, _ r: [[Int]]) { print("COLOR", t, zip(names, r).map { "\($0) \($1)" }.joined(separator: " · ")) }
func worst(_ a: [[Int]], _ b: [[Int]]) -> Int { zip(a, b).flatMap { zip($0, $1).map { abs($0 - $1) } }.max()! }

var bad = 0
func check(_ t: String, _ ok: Bool, _ d: String) { print(ok ? "BIEN" : "MAL", t, d); if !ok { bad += 1 } }
let sP3 = DevelopSession(image: chart(p3))!, sSR = DevelopSession(image: chart(sr))!
do {
    let a = read(try sP3.exportSDR(Edit(), png: true), p3); show("P3 sin edición", a)
    check("P3 sin edición sale igual", worst(a, pat) <= 3, "máx \(worst(a, pat))")
    let b = read(try sSR.exportSDR(Edit(), png: true), sr); show("sRGB sin edición", b)
    check("sRGB sin edición sale igual", worst(b, pat) <= 3, "máx \(worst(b, pat))")
    var bw = Edit(); bw[P.saturation] = -1
    let g = read(try sP3.exportSDR(bw, png: true), p3); show("P3 en blanco y negro", g)
    check("blanco y negro sin restos de color", g.allSatisfy { $0.max()! - $0.min()! <= 2 }, "")
    var ha = Edit(); ha[P.saturation] = -0.5
    show("P3 con mitad de saturación", read(try sP3.exportSDR(ha, png: true), p3))
    var ex = Edit(); ex[P.exposure] = -1
    show("P3 con exposición -1", read(try sP3.exportSDR(ex, png: true), p3))
    for f in FilterLibrary.shared.filters.prefix(3) {
        var e = Edit(); e.filterId = f.id
        show("P3 con filtro \(f.name)", read(try sP3.exportSDR(e, png: true), p3))
        show("sRGB con filtro \(f.name)", read(try sSR.exportSDR(e, png: true), sr))
    }
    if #available(iOS 18.0, *) {
        show("HEIC HDR, base P3", read(try sP3.exportHDR(Edit()), p3))
        show("HEIC HDR, base sRGB", read(try sSR.exportHDR(Edit()), sr))
        var d = Edit(); d.filterId = "fx:dream"
        show("HEIC HDR con Dream (sRGB)", read(try sSR.exportHDR(d), sr))
    }
} catch { print("ERROR", error.localizedDescription); bad += 1 }
print(bad == 0 ? "TODO BIEN" : "FALLOS: \(bad)")
exit(bad == 0 ? 0 : 1)
