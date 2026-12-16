import CoreVideo
import Metal

/// Imagen de coma flotante (RGBA de 16 bits) que es a la vez CVPixelBuffer (para Core Image) y MTLTexture (para Metal), sin copias.
final class GPUImage {
    let pixelBuffer: CVPixelBuffer
    let texture: MTLTexture
    let width: Int
    let height: Int
    private let cvTexture: CVMetalTexture

    /// `eightBit`: RGBA de 8 bits (para la base SDR del HEIC, que solo va de 0 a 1: la mitad de memoria).
    init?(width: Int, height: Int, cache: CVMetalTextureCache, eightBit: Bool = false) {
        var pb: CVPixelBuffer?
        let attrs: [String: Any] = [
            kCVPixelBufferMetalCompatibilityKey as String: true,
            kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any]()
        ]
        guard CVPixelBufferCreate(kCFAllocatorDefault, width, height, eightBit ? kCVPixelFormatType_32BGRA : kCVPixelFormatType_64RGBAHalf,
                                    attrs as CFDictionary, &pb) == kCVReturnSuccess,
              let buf = pb else { return nil }
        var cvt: CVMetalTexture?
        guard CVMetalTextureCacheCreateTextureFromImage(kCFAllocatorDefault, cache, buf, nil, eightBit ? .bgra8Unorm : .rgba16Float,
                                                        width, height, 0, &cvt) == kCVReturnSuccess,
              let ct = cvt, let tex = CVMetalTextureGetTexture(ct) else { return nil }
        pixelBuffer = buf
        texture = tex
        cvTexture = ct
        self.width = width
        self.height = height
    }
}
