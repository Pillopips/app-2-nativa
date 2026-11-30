import Foundation
import CoreImage
import CoreGraphics

/// Saca de un HEIC de iPhone el «mapa de realce» HDR que usa el editor.
/// Core Image abre la foto dos veces: normal (SDR) y con el mapa de ganancia de Apple aplicado (HDR).
/// El realce en pasos de luz de cada punto es log2((HDR + o) / (SDR + o)), el mismo reparto que usa el editor al exportar.
/// Resultado: una imagen gris pequeña, 0..255 = 0..2 pasos de luz, con la foto ya enderezada (igual que la ve el editor).
enum HDRMapReader {
    struct Result {
        let width: Int
        let height: Int
        let bytes: [UInt8]
        let frac: Double      // parte de la imagen con realce apreciable
        let mean: Double      // realce medio (0..1)
    }

    static let offset: Float = 1.0 / 64.0
    static let maxStops: Float = 2
    static let maxSide: CGFloat = 1024

    static func map(from data: Data) throws -> Result {
        guard #available(iOS 17.0, *) else { throw HDRError.msg("el HDR de los HEIC necesita iOS 17 o superior") }
        return try mapiOS17(from: data)
    }

    @available(iOS 17.0, *)
    private static func mapiOS17(from data: Data) throws -> Result {
        let base: [CIImageOption: Any] = [.applyOrientationProperty: true]
        var hdrOpts = base
        hdrOpts[.expandToHDR] = true
        guard let sdr0 = CIImage(data: data, options: base),
              let hdr0 = CIImage(data: data, options: hdrOpts) else { throw HDRError.msg("no se pudo abrir la foto") }
        let ext = sdr0.extent
        guard ext.width >= 1, ext.height >= 1, ext.width.isFinite, ext.height.isFinite else { throw HDRError.msg("tamaño de foto no válido") }

        let s = min(1, maxSide / max(ext.width, ext.height))
        let w = max(1, Int((ext.width * s).rounded(.down))), h = max(1, Int((ext.height * s).rounded(.down)))
        let rect = CGRect(x: 0, y: 0, width: w, height: h)

        func shrink(_ img: CIImage) throws -> CIImage {
            let moved = img.transformed(by: CGAffineTransform(translationX: -ext.origin.x, y: -ext.origin.y))
            if s >= 1 { return moved.cropped(to: rect) }
            guard let f = CIFilter(name: "CILanczosScaleTransform") else { throw HDRError.msg("filtro no disponible") }
            f.setValue(moved, forKey: kCIInputImageKey)
            f.setValue(s, forKey: kCIInputScaleKey)
            f.setValue(1.0, forKey: kCIInputAspectRatioKey)
            guard let out = f.outputImage else { throw HDRError.msg("no se pudo reducir la foto") }
            return out.cropped(to: rect)
        }
        let sdr = try shrink(sdr0), hdr = try shrink(hdr0)

        guard let linCS = CGColorSpace(name: CGColorSpace.extendedLinearSRGB) else { throw HDRError.msg("espacio de color") }
        let ctx = CIContext(options: [.workingColorSpace: linCS, .workingFormat: CIFormat.RGBAh])

        func pixels(_ img: CIImage) -> [Float16] {
            var buf = [Float16](repeating: 0, count: w * h * 4)
            buf.withUnsafeMutableBytes { raw in
                ctx.render(img, toBitmap: raw.baseAddress!, rowBytes: w * 8, bounds: rect, format: .RGBAh, colorSpace: linCS)
            }
            return buf
        }
        let ps = pixels(sdr), ph = pixels(hdr)

        var out = [UInt8](repeating: 0, count: w * h)
        var withBoost = 0
        var sum: Double = 0
        let o = offset
        for i in 0..<(w * h) {
            let p = i * 4
            let ys = 0.2126 * Float(ps[p]) + 0.7152 * Float(ps[p + 1]) + 0.0722 * Float(ps[p + 2])
            let yh = 0.2126 * Float(ph[p]) + 0.7152 * Float(ph[p + 1]) + 0.0722 * Float(ph[p + 2])
            var st = log2f((max(yh, 0) + o) / (max(ys, 0) + o))
            if !st.isFinite || st < 0 { st = 0 }
            if st > maxStops { st = maxStops }
            if st > 0.1 { withBoost += 1 }
            let v = st / maxStops
            sum += Double(v)
            out[i] = UInt8(max(0, min(255, (v * 255).rounded())))
        }
        let n = Double(w * h)
        return Result(width: w, height: h, bytes: out, frac: Double(withBoost) / n, mean: sum / n)
    }
}
