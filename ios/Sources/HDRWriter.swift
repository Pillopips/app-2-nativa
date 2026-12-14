import Foundation
import CoreImage
import CoreGraphics
import ImageIO

enum HDRError: LocalizedError {
    case msg(String)
    var errorDescription: String? { if case .msg(let s) = self { return s }; return nil }
}

/// Construye un HEIC con mapa de ganancia (HDR) a partir de lo que calcula el editor:
///   - sdrJPEG: la foto editada en SDR (sRGB)
///   - gainMapJPEG: mapa de realce (gris; 0..255 = gmin..gmax pasos de luz), a menor resolución
///   - gmax: pasos de luz que representa el valor 255
///   - gmin: pasos de luz que representa el valor 0 (0 salvo con «Cuerpo HDR», que baja los medios)
/// Se reconstruye la versión HDR (lineal, mayor que 1 en las luces) y se la pasa a Core Image,
/// que escribe el HEIC con el mapa de ganancia en el formato que entiende la app Fotos.
enum HDRWriter {
    static let offset: Float = 1.0 / 64.0      // el mismo que declara el editor en el JPEG (OffsetSDR/OffsetHDR)

    static func makeHEIC(sdrJPEG: Data, gainMapJPEG: Data, gmax: Double, gmin: Double = 0, displayP3: Bool = false) throws -> Data {
        guard let s1 = CGImageSourceCreateWithData(sdrJPEG as CFData, nil),
              let sdr = CGImageSourceCreateImageAtIndex(s1, 0, nil),
              let s2 = CGImageSourceCreateWithData(gainMapJPEG as CFData, nil),
              let gmImg = CGImageSourceCreateImageAtIndex(s2, 0, nil) else { throw HDRError.msg("no se pudieron leer las imágenes") }
        let w = sdr.width, h = sdr.height, gw = gmImg.width, gh = gmImg.height
        let srgb = CGColorSpace(name: CGColorSpace.sRGB)!

        // 1) mapa de ganancia a 8 bits (canal R)
        var gm = [UInt8](repeating: 0, count: gw * gh * 4)
        let okG: Bool = gm.withUnsafeMutableBytes { raw in
            guard let c = CGContext(data: raw.baseAddress, width: gw, height: gh, bitsPerComponent: 8, bytesPerRow: gw * 4,
                                    space: srgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
            c.draw(gmImg, in: CGRect(x: 0, y: 0, width: gw, height: gh)); return true
        }
        if !okG { throw HDRError.msg("no se pudo preparar el mapa") }

        // 2) foto SDR a 8 bits sRGB
        var px = [UInt8](repeating: 0, count: w * h * 4)
        let okS: Bool = px.withUnsafeMutableBytes { raw in
            guard let c = CGContext(data: raw.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                    space: srgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return false }
            c.draw(sdr, in: CGRect(x: 0, y: 0, width: w, height: h)); return true
        }
        if !okS { throw HDRError.msg("no se pudo leer la foto") }

        // 3) HDR lineal (Float16): (SDR + o) · 2^(gmax·g) − o
        var lin = [Float](repeating: 0, count: 256)
        for i in 0..<256 {
            let c = Float(i) / 255
            lin[i] = c <= 0.04045 ? c / 12.92 : powf((c + 0.055) / 1.055, 2.4)
        }
        var xi0 = [Int](repeating: 0, count: w), xi1 = [Int](repeating: 0, count: w), xf = [Float](repeating: 0, count: w)
        for x in 0..<w {
            let fx = max(0, min(Float(gw - 1), (Float(x) + 0.5) * Float(gw) / Float(w) - 0.5))
            let i0 = Int(fx); xi0[x] = i0; xi1[x] = min(gw - 1, i0 + 1); xf[x] = fx - Float(i0)
        }
        let xi0c = xi0, xi1c = xi1, xfc = xf          // copias fijas para el cálculo en paralelo
        let k = Float(gmax - gmin) / 255       // 0..255 = gmin..gmax pasos de luz (gmin ≤ 0 con «Cuerpo HDR»)
        let kmin = Float(gmin)
        let o: Float = gmin < 0 ? 1e-5 : offset
        var out = [Float16](repeating: 0, count: w * h * 4)
        px.withUnsafeBufferPointer { pxp in
            gm.withUnsafeBufferPointer { gmp in
                lin.withUnsafeBufferPointer { linp in
                    out.withUnsafeMutableBufferPointer { outp in
                        let pxb = pxp.baseAddress!, gmb = gmp.baseAddress!, lb = linp.baseAddress!
                        let ob = outp.baseAddress!
                        DispatchQueue.concurrentPerform(iterations: h) { y in
                            let fy = max(0, min(Float(gh - 1), (Float(y) + 0.5) * Float(gh) / Float(h) - 0.5))
                            let y0 = Int(fy), y1 = min(gh - 1, y0 + 1), wy = fy - Float(y0)
                            for x in 0..<w {
                                let a = Float(gmb[(y0 * gw + xi0c[x]) * 4]), b = Float(gmb[(y0 * gw + xi1c[x]) * 4])
                                let c = Float(gmb[(y1 * gw + xi0c[x]) * 4]), d = Float(gmb[(y1 * gw + xi1c[x]) * 4])
                                let g = (a + (b - a) * xfc[x]) * (1 - wy) + (c + (d - c) * xfc[x]) * wy      // 0..255
                                let f = exp2f(kmin + k * g)
                                let p = (y * w + x) * 4
                                ob[p]     = Float16((lb[Int(pxb[p])]     + o) * f - o)
                                ob[p + 1] = Float16((lb[Int(pxb[p + 1])] + o) * f - o)
                                ob[p + 2] = Float16((lb[Int(pxb[p + 2])] + o) * f - o)
                                ob[p + 3] = 1
                            }
                        }
                    }
                }
            }
        }

        // 4) Core Image escribe el HEIC con el mapa de ganancia
        let hdrData = out.withUnsafeBufferPointer { Data(buffer: $0) }
        guard let linCS = CGColorSpace(name: CGColorSpace.extendedLinearSRGB) else { throw HDRError.msg("espacio de color") }
        let hdrCI = CIImage(bitmapData: hdrData, bytesPerRow: w * 8, size: CGSize(width: w, height: h), format: .RGBAh, colorSpace: linCS)
        let sdrCI = CIImage(cgImage: sdr)
        let ctx = CIContext()
        guard #available(iOS 18.0, *) else { throw HDRError.msg("el HDR en HEIC necesita iOS 18 o superior") }
        let heic: Data?
        do {
            // hdr45: el HEIC de VSCO va en Display P3 (perfil ICC); el nuestro iba en sRGB y Fotos no aplicaba su mapa de ganancia
            let outCS = (displayP3 ? CGColorSpace(name: CGColorSpace.displayP3) : nil) ?? srgb
            heic = try ctx.heifRepresentation(of: sdrCI, format: .RGBA8, colorSpace: outCS, options: [.hdrImage: hdrCI])
        } catch {
            throw HDRError.msg("Core Image no pudo escribir el HEIC con HDR (\(error.localizedDescription))")
        }
        guard let result = heic else { throw HDRError.msg("Core Image no devolvió datos") }
        return result
    }
}
