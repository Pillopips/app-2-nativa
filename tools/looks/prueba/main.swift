// Pasa fotos por los looks de la app (el mismo StyleFX.swift y StyleFX.metal) en un Mac, sin iPhone.
// uso: prueba <StyleFX.metal> <carpeta de fotos> <carpeta de salida>
import CoreImage
import Foundation
import ImageIO
import Metal
import UniformTypeIdentifiers
import Vision

enum EngineError: LocalizedError {
    case msg(String)
    var errorDescription: String? { if case .msg(let m) = self { return m }; return nil }
}
enum AppContent {
    static var path = ""
    static func library(_ name: String, device: MTLDevice) -> MTLLibrary? {
        do { return try device.makeLibrary(source: String(contentsOfFile: path, encoding: .utf8), options: MTLCompileOptions()) }
        catch { print("sombreador:", error); return nil }
    }
}

let args = CommandLine.arguments
AppContent.path = args[1]
let inDir = URL(fileURLWithPath: args[2]), outDir = URL(fileURLWithPath: args[3])
guard let dev = MTLCreateSystemDefaultDevice(), let q = dev.makeCommandQueue() else { print("sin Metal"); exit(2) }
print("GPU:", dev.name)
let fx = StyleFX(device: dev, queue: q)
print("listo:", fx.ready)
guard fx.ready else { exit(3) }
let srgb = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CIContext(mtlCommandQueue: q)

func tex(_ w: Int, _ h: Int) -> MTLTexture {
    let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba16Float, width: w, height: h, mipmapped: false)
    d.usage = [.shaderRead, .shaderWrite]; d.storageMode = .shared
    return dev.makeTexture(descriptor: d)!
}
// lámina: una fila por foto con los looks de `onSheet`
let onSheet = ["dream", "silueta100", "silueta50", "petroleo", "esmeralda", "termico", "impreso", "rosa", "arco0", "arco5"]
let cell = 330
var sheet: [[CGImage]] = []
func save(_ t: MTLTexture, _ name: String) -> (Float, Int) {
    let w = t.width, h = t.height
    var raw = [Float16](repeating: 0, count: w * h * 4)
    raw.withUnsafeMutableBytes { t.getBytes($0.baseAddress!, bytesPerRow: w * 8, from: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0) }
    var bad = 0, peak: Float = 0
    var b = [UInt8](repeating: 255, count: w * h * 4)
    for i in 0..<(w * h) { for c in 0..<3 {
        let v = Float(raw[i * 4 + c])
        if !v.isFinite { bad += 1 } else { peak = max(peak, v); b[i * 4 + c] = UInt8(max(0, min(255, (v * 255).rounded()))) }
    } }
    let cg = CGContext(data: &b, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: srgb,
                       bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!.makeImage()!
    let dst = CGImageDestinationCreateWithURL(outDir.appendingPathComponent(name + ".jpg") as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dst, cg, [kCGImageDestinationLossyCompressionQuality: 0.85] as CFDictionary)
    CGImageDestinationFinalize(dst)
    if onSheet.contains(where: { name.hasSuffix("-" + $0) }) { sheet[sheet.count - 1].append(cg) }
    return (peak, bad)
}

let looks: [(String, StyleFXKind, Int, Float, Float)] = [      // nombre, look, paleta, silueta, sujeto nítido
    ("dream", .dream, 0, 0, 0), ("silueta100", .dream, 0, 1, 0), ("silueta50", .dream, 0, 0.5, 0),
    ("petroleo", .dream, 1, 0, 0), ("violeta", .dream, 2, 0, 0), ("brasa", .dream, 3, 0, 0), ("esmeralda", .dream, 4, 0, 0), ("termico", .dream, 5, 0, 0),
    ("impreso", .impreso(sky: 0), 0, 0, 1), ("rosa", .impreso(sky: 1), 0, 0, 1)
] + (0..<7).map { ("arco\($0)", .impreso(sky: 2), $0, 0, 1) }
var fails = 0
for f in try FileManager.default.contentsOfDirectory(at: inDir, includingPropertiesForKeys: nil).sorted(by: { $0.path < $1.path }) {
    guard let src = CGImageSourceCreateWithURL(f as CFURL, nil), let cg = CGImageSourceCreateImageAtIndex(src, 0, nil) else { continue }
    let name = f.deletingPathExtension().lastPathComponent, k = min(1, 1400 / Double(max(cg.width, cg.height)))
    let w = Int(Double(cg.width) * k), h = Int(Double(cg.height) * k)
    var b = [UInt8](repeating: 0, count: w * h * 4)
    let c = CGContext(data: &b, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: srgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    c.interpolationQuality = .high
    c.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
    let pre = tex(w, h), dst = tex(w, h), hdr = tex(w, h)
    var half = [Float16](repeating: 1, count: w * h * 4)
    for i in 0..<(w * h) { for j in 0..<3 { half[i * 4 + j] = Float16(Float(b[i * 4 + j]) / 255) } }
    half.withUnsafeBytes { pre.replace(region: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0, withBytes: $0.baseAddress!, bytesPerRow: w * 8) }
    sheet.append([])
    let person = PersonMask.make(from: CIImage(cgImage: c.makeImage()!), context: ctx, device: dev)
    print(name, w, h, "sujeto:", person.map { "\($0.width)x\($0.height)" } ?? "no")
    if let ci = c.makeImage() {
        let r = VNClassifyImageRequest()
        try? VNImageRequestHandler(cgImage: ci, options: [:]).perform([r])
        print("  Vision:", (r.results ?? []).filter { $0.confidence > 0.2 }.map { "\($0.identifier) \(($0.confidence * 100).rounded() / 100)" }.joined(separator: ", "), "· ciudad:", PersonMask.isCity(ci))
    }
    let pl = FXPlace(outW: Float(w), outH: Float(h), offX: 0, offY: 0, srcW: Float(w), srcH: Float(h), m: (1, 0, 0, 1), frame: false)
    for l in looks {
        let t0 = Date()
        do {
            try fx.apply(kind: l.1, strength: 1, sil: l.3, blurAmt: 1, sharp: l.4, pal: l.2, person: person, place: pl, pre: pre, dst: dst, hdr: hdr)
            let ms = Int(Date().timeIntervalSince(t0) * 1000)
            let r = save(dst, "\(name)-\(l.0)")
            let hp = l.0 == "dream" || l.0 == "rosa" ? save(hdr, "\(name)-\(l.0)-hdr").0 : 0
            print("  \(l.0): \(ms) ms, máximo \(r.0), rotos \(r.1), HDR \(hp)")
            if r.1 > 0 { fails += 1 }
        } catch { print("  \(l.0): ERROR", error.localizedDescription); fails += 1 }
    }
}
let widths = sheet.map { r in r.reduce(0) { $0 + $1.width * cell / $1.height + 4 } }
let sw = widths.max() ?? 1, sh = sheet.count * (cell + 4)
let sc = CGContext(data: nil, width: sw, height: sh, bitsPerComponent: 8, bytesPerRow: 0, space: srgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
sc.interpolationQuality = .high
for (j, r) in sheet.enumerated() {
    var x = 0
    for im in r {
        let w = im.width * cell / im.height
        sc.draw(im, in: CGRect(x: x, y: sh - (j + 1) * (cell + 4), width: w, height: cell))
        x += w + 4
    }
}
let sd = CGImageDestinationCreateWithURL(outDir.appendingPathComponent("lamina.jpg") as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(sd, sc.makeImage()!, [kCGImageDestinationLossyCompressionQuality: 0.72] as CFDictionary)
CGImageDestinationFinalize(sd)
print("fallos:", fails)
exit(fails == 0 ? 0 : 4)
