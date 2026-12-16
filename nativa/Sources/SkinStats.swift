import Foundation

/// Cuánta piel hay en la foto (imgStats[4] de computeImgStats en el editor web). Si no hay piel, el tono de piel no toca nada.
/// Se calcula sobre la misma copia de 96 px de lado largo (RGBA8, sRGB) que ImageStats.
enum SkinStats {
    private static func sstep(_ a: Double, _ b: Double, _ x: Double) -> Double {
        let t = min(1, max(0, (x - a) / (b - a)))
        return t * t * (3 - 2 * t)
    }

    /// Misma máscara de piel que el sombreador (skinMask) con el rango por defecto, promediada y llevada a 0..1.
    static func gain(rgba: [UInt8], width: Int, height: Int) -> Float {
        let n = min(width * height, rgba.count / 4)
        guard n > 0 else { return 1 }
        var skin = 0.0
        for i in 0..<n {
            let r = Double(rgba[i * 4]) / 255
            let g = Double(rgba[i * 4 + 1]) / 255
            let b = Double(rgba[i * 4 + 2]) / 255
            let y = 0.299 * r + 0.587 * g + 0.114 * b
            let cb = (b - y) * 0.564
            let cr = (r - y) * 0.713
            let qx = (cb + 0.095) / 0.066
            let qy = (cr - 0.095) / 0.062
            let e = 1 - sstep(0.75, 1.25, (qx * qx + qy * qy).squareRoot())
            if e <= 0 { continue }
            let mx = max(r, max(g, b))
            let mn = min(r, min(g, b))
            let sat = (mx - mn) / max(mx, 1e-3)
            let hr = (g - b) / max(r - b, 1e-3)
            let wSat = sstep(0.14, 0.26, sat) * (1 - sstep(0.52, 0.70, sat))
            let wHue = sstep(0.10, 0.20, hr) * (1 - sstep(0.52, 0.66, hr))
            let wLum = sstep(0.07, 0.20, y) * (1 - sstep(0.93, 1, y))
            let wOrd = sstep(-0.01, 0.03, r - g) * sstep(-0.01, 0.04, g - b)
            skin += e * wSat * wHue * wLum * wOrd
        }
        return Float(sstep(0.002, 0.012, skin / Double(n)))
    }
}
