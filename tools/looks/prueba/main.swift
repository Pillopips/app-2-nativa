// Pasa fotos por el motor COMPLETO de la app (DevelopSession, con todos los deslizadores) en un Mac, sin iPhone.
// uso: prueba <carpeta de fotos> <carpeta de salida>   (los recursos y default.metallib van junto al ejecutable)
import CoreImage
import Foundation
import ImageIO
import Metal
import UniformTypeIdentifiers

let args = CommandLine.arguments
let inDir = URL(fileURLWithPath: args[1]), outDir = URL(fileURLWithPath: args[2])
let eng = ImageEngine.shared
print("GPU:", eng.device.name, "· error:", eng.initError ?? "ninguno", "· filtros:", FilterLibrary.shared.filters.count, "· Dream:", UIData.dreamLooks.count)
let srgb = CGColorSpace(name: CGColorSpace.sRGB)!

func cg(_ c: CIImage) -> CGImage? {
    let k = 330 / c.extent.height
    return eng.context.createCGImage(c.transformed(by: CGAffineTransform(scaleX: k, y: k)), from: CGRect(x: 0, y: 0, width: (c.extent.width * k).rounded(.down), height: 330),
                                     format: .RGBA8, colorSpace: srgb)
}
func sheet(_ rows: [[CGImage]], _ name: String) {
    let W = rows.map { $0.reduce(0) { $0 + $1.width + 4 } }.max() ?? 1, H = rows.count * 334
    let c = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: srgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    for (j, r) in rows.enumerated() {
        var x = 0
        for im in r { c.draw(im, in: CGRect(x: x, y: H - (j + 1) * 334, width: im.width, height: im.height)); x += im.width + 4 }
    }
    let d = CGImageDestinationCreateWithURL(outDir.appendingPathComponent(name + ".jpg") as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(d, c.makeImage()!, [kCGImageDestinationLossyCompressionQuality: 0.7] as CFDictionary)
    CGImageDestinationFinalize(d)
}

var sessions: [(String, DevelopSession)] = []
for f in try FileManager.default.contentsOfDirectory(at: inDir, includingPropertiesForKeys: nil).sorted(by: { $0.path < $1.path }) {
    guard let d = try? Data(contentsOf: f), let im = CIImage(data: d, options: [.applyOrientationProperty: true]), let s = DevelopSession(image: im) else { print("no abre", f.lastPathComponent); continue }
    let n = f.deletingPathExtension().lastPathComponent
    sessions.append((n, s))
    if n == "mesa" || n == "gato" {        // la misma foto a oscuras (interior de noche)
        let g = im.applyingFilter("CIExposureAdjust", parameters: ["inputEV": -3.2])
        if let c = eng.context.createCGImage(g, from: g.extent), let d = DevelopSession(image: CIImage(cgImage: c)) { sessions.append((n + "-oscura", d)) }
    }
}
func edit(_ fid: String, _ f: (inout Edit) -> Void = { _ in }) -> Edit {
    var e = Edit(); e.filterId = fid; e.fxSharp = StyleFXKind.startSharp(fid); f(&e); return e
}
var fails = 0
func run(_ s: DevelopSession, _ e: Edit) -> CGImage? {
    do { return cg(try s.preview(e)) } catch { print("ERROR", error.localizedDescription); fails += 1; return nil }
}
let levels: [Float] = [0, 0.25, 0.5, 0.75, 1]
let only = { (n: [String]) in sessions.filter { n.contains($0.0) } }

// 1. Desenfoque de Dream (antes del look) a 0, 25, 50, 75 y 100 con Impreso arcoíris y rosa
sheet(sessions.map { _, s in (levels.map { l in run(s, edit("fx:impreso-arcoiris") { $0[P.dzBlur] = l }) } + [0.5, 1].map { l in run(s, edit("fx:impreso-rosa") { $0[P.dzBlur] = l }) }).compactMap { $0 } }, "A-previo")
// 2. Desenfoque del propio look, silueta y miniaturas
sheet(sessions.map { _, s in ([0, 0.5].map { l in run(s, edit("fx:impreso-arcoiris") { $0.fxBlur = l }) } + [0, 0.5].map { l in run(s, edit("fx:dream") { $0.fxBlur = l }) }
    + [0.5, 1].map { l in run(s, edit("fx:dream") { $0.fxSil = l }) } + [run(s, edit("fx:dream-sujeto")), s.filterThumb("fx:impreso-rosa")]).compactMap { $0 } }, "B-look")
// 3. Los Dream antiguos con luz expansiva, a varios desenfoques
let neon = ["Neón"] + UIData.dreamLooks.filter { ($0.d["dzBloom"] ?? 0) > 0.6 && $0.name != "Neón" }.prefix(2).map { $0.name }
print("Dream con luz:", neon)
sheet(only(["callejon", "noche", "retrato", "mesa"]).map { _, s in neon.flatMap { n in [0.14, 0.5, 1].map { l in run(s, edit(LookLibrary.id("dream", n)) { $0.fxBlur = l }) } }.compactMap { $0 } }, "C-neon")
// 4. Detalle del pelo a tamaño completo
var hair: [CGImage] = []
for (n, s) in only(["noche", "retrato", "mesa"]) {
    for e in [edit("fx:impreso-arcoiris"), edit("fx:impreso-rosa"), edit("fx:dream") { $0.fxSil = 1 }] {
        if let c = try? s.preview(e) {
            let r = CGRect(x: c.extent.width * 0.2, y: c.extent.height * 0.5, width: c.extent.width * 0.6, height: c.extent.height * 0.42)
            let cr = c.cropped(to: r).transformed(by: CGAffineTransform(translationX: -r.minX.rounded(), y: -r.minY.rounded()))
            if let g = eng.context.createCGImage(cr.transformed(by: CGAffineTransform(scaleX: 660 / r.height, y: 660 / r.height)), from: CGRect(x: 2, y: 2, width: (r.width * 660 / r.height).rounded(.down) - 4, height: 656), format: .RGBA8, colorSpace: srgb) { hair.append(g) }
        }
    }
    _ = n
}
do {
    let W = max(1, hair.prefix(3).reduce(0) { $0 + $1.width + 4 }) + 200, H = (hair.count + 2) / 3 * 660
    let c = CGContext(data: nil, width: W, height: max(1, H), bitsPerComponent: 8, bytesPerRow: 0, space: srgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    var x = 0
    for (i, im) in hair.enumerated() { if i % 3 == 0 { x = 0 }; c.draw(im, in: CGRect(x: x, y: H - (i / 3 + 1) * 660, width: im.width, height: im.height)); x += im.width + 4 }
    let d = CGImageDestinationCreateWithURL(outDir.appendingPathComponent("D-pelo.jpg") as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(d, c.makeImage()!, [kCGImageDestinationLossyCompressionQuality: 0.75] as CFDictionary)
    CGImageDestinationFinalize(d)
}
print("orden:", sessions.map { $0.0 }.joined(separator: ", "))
print("fallos:", fails)
exit(fails == 0 ? 0 : 4)
