import CoreImage
import Foundation
import ImageIO
import UniformTypeIdentifiers

enum PhotoLoader {
    /// Qué tipo de archivo es, mirando sus bytes. (iOS dice «TIFF» de los RAW de Nikon, Sony, Pentax o Ricoh, porque por dentro lo son: sin
    /// esto se abría la miniatura que llevan dentro.)
    static func type(of data: Data) -> UTType? {
        if let k = RawSniffer.kind(data), let t = UTType(k) { return t }
        guard let src = CGImageSourceCreateWithData(data as CFData, nil), let t = CGImageSourceGetType(src) else { return nil }
        return UTType(t as String)
    }

    /// Abre el original a resolución completa. Los RAW/ProRAW se revelan con el motor de Apple; si Apple no conoce ese RAW, se usa el JPG a
    /// tamaño completo que la cámara guarda dentro (`camera`).
    static func load(data: Data, type: UTType?) -> (image: CIImage, raw: Bool, camera: Bool)? {
        if type?.conforms(to: .rawImage) ?? false {
            if let raw = CIRAWFilter(imageData: data, identifierHint: type?.identifier), let out = raw.outputImage, out.extent.width > 640 {
                return (out, true, false)
            }
            if let jpg = cameraJPG(data, type: type) { return (jpg, false, true) }
        }
        return CIImage(data: data, options: [.applyOrientationProperty: true]).map { ($0, false, false) }
    }

    /// El JPG más grande que lleva dentro un RAW.
    private static func cameraJPG(_ data: Data, type: UTType?) -> CIImage? {
        var best: (px: Int, off: Int)?
        for off in RawSniffer.jpegs(data) {
            guard let s = CGImageSourceCreateWithData(data.subdata(in: off..<data.count) as CFData, nil),
                  let p = CGImageSourceCopyPropertiesAtIndex(s, 0, nil) as? [CFString: Any],
                  let w = p[kCGImagePropertyPixelWidth] as? Int, let h = p[kCGImagePropertyPixelHeight] as? Int else { continue }
            if w * h > (best?.px ?? 640 * 480) { best = (w * h, off) }
        }
        guard let b = best else { return nil }
        let jpg = data.subdata(in: b.off..<data.count)
        guard let im = CIImage(data: jpg) else { return nil }
        // si el JPG no dice cómo va girado, lo dice el RAW
        func turn(_ d: Data, _ hint: String?) -> Int32? {
            let o = hint.map { [kCGImageSourceTypeIdentifierHint: $0] as CFDictionary }
            guard let s = CGImageSourceCreateWithData(d as CFData, o), let p = CGImageSourceCopyPropertiesAtIndex(s, 0, nil) as? [CFString: Any] else { return nil }
            return (p[kCGImagePropertyOrientation] as? NSNumber)?.int32Value
        }
        return im.oriented(forExifOrientation: turn(jpg, nil) ?? turn(data, type?.identifier) ?? 1)
    }
}
