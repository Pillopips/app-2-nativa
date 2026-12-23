// Cuánto detalle se pierde al guardar en HEIC y JPG según la calidad (la app: JPG Máxima = 1; HDR Máxima = 0,82). Con fotos de verdad a las
// que se les pone grano, que es lo primero que se come la compresión.
import CoreImage
import Foundation
let ctx = CIContext(options: [.workingColorSpace: CGColorSpace(name: CGColorSpace.extendedLinearSRGB)!]), p3 = CGColorSpace(name: CGColorSpace.displayP3)!
let qk = CIImageRepresentationOption(rawValue: kCGImageDestinationLossyCompressionQuality as String)
func pixels(_ i: CIImage, _ w: Int, _ h: Int) -> [UInt8] { var b = [UInt8](repeating: 0, count: w * h * 4); ctx.render(i, toBitmap: &b, rowBytes: w * 4, bounds: CGRect(x: 0, y: 0, width: w, height: h), format: .RGBA8, colorSpace: p3); return b }
for f in CommandLine.arguments.dropFirst() {
    guard let im = CIImage(contentsOf: URL(fileURLWithPath: f)) else { continue }
    let w = Int(im.extent.width), h = Int(im.extent.height); var a = pixels(im, w, h); var s: UInt64 = 88172645463325252
    func r() -> Float { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return Float(s >> 40) / Float(1 << 24) + 1e-7 }
    for i in 0..<(w * h) { let g = (-2 * log(r())).squareRoot() * cos(2 * .pi * r()) * 7; for c in 0..<3 { a[i * 4 + c] = UInt8(max(0, min(255, Float(a[i * 4 + c]) + g))) } }
    let src = CIImage(bitmapData: Data(a), bytesPerRow: w * 4, size: CGSize(width: w, height: h), format: .RGBA8, colorSpace: p3)
    print("\(f): \(w) x \(h) = \(String(format: "%.1f", Double(w * h) / 1e6)) MP")
    func hf(_ b: [UInt8], _ i: Int) -> Float { Float(b[i * 4 + 1]) - 0.25 * (Float(b[(i - 1) * 4 + 1]) + Float(b[(i + 1) * 4 + 1]) + Float(b[(i - w) * 4 + 1]) + Float(b[(i + w) * 4 + 1])) }
    func mide(_ n: String, _ d: Data?) {
        guard let d, let j = CIImage(data: d) else { print("  \(n): no"); return }
        let b = pixels(j, w, h); var e: Double = 0, x: Double = 0, y: Double = 0
        for i in 0..<(w * h) { for c in 0..<3 { let q = Double(a[i * 4 + c]) - Double(b[i * 4 + c]); e += q * q } }
        for yy in stride(from: 1, to: h - 1, by: 2) { for xx in 1..<(w - 1) { let i = yy * w + xx; let p = hf(a, i), q = hf(b, i); x += Double(p * q); y += Double(p * p) } }
        print(String(format: "  %@: %6.1f MB (48 MP: %5.1f MB)   PSNR %.1f dB   detalle fino que queda %.0f %%", n, Double(d.count) / 1048576, Double(d.count) / 1048576 * 48e6 / Double(w * h), 10 * log10(255 * 255 / (e / Double(w * h * 3))), 100 * x / y))
    }
    for q in [0.68, 0.77, 0.82, 0.86, 0.9, 0.93, 0.95, 0.97, 1.0] { mide(String(format: "HEIC %.2f", q), ctx.heifRepresentation(of: src, format: .RGBA8, colorSpace: p3, options: [qk: q])) }
    for q in [0.85, 0.95, 1.0] { mide(String(format: "JPG  %.2f", q), ctx.jpegRepresentation(of: src, colorSpace: p3, options: [qk: q])) }
}
