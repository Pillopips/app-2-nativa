import CoreImage
import CoreImage.CIFilterBuiltins
import Metal

/// Motor de imagen: Core Image sobre Metal, en espacio lineal ampliado (conserva el HDR).
final class ImageEngine {
    static let shared = ImageEngine()

    let device: MTLDevice
    let queue: MTLCommandQueue
    let context: CIContext
    let displayP3 = CGColorSpace(name: CGColorSpace.displayP3)!

    private init() {
        let dev = MTLCreateSystemDefaultDevice()!
        device = dev
        queue = dev.makeCommandQueue()!
        let working = CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)!
        context = CIContext(mtlCommandQueue: queue, options: [
            .workingColorSpace: working,
            .workingFormat: CIFormat.RGBAh,
            .cacheIntermediates: false
        ])
    }

    /// Aplica los ajustes a la imagen. Es perezoso: no calcula nada hasta que se dibuja o se exporta.
    func apply(_ a: Adjustments, to src: CIImage) -> CIImage {
        var img = src
        if a.exposure != 0 {
            let f = CIFilter.exposureAdjust()
            f.inputImage = img
            f.ev = Float(a.exposure)
            img = f.outputImage ?? img
        }
        if a.contrast != 1 || a.saturation != 1 || a.brightness != 0 {
            let f = CIFilter.colorControls()
            f.inputImage = img
            f.contrast = Float(a.contrast)
            f.saturation = Float(a.saturation)
            f.brightness = Float(a.brightness)
            img = f.outputImage ?? img
        }
        return img
    }

    /// Exporta a resolución completa en HEIC (Display P3).
    func exportHEIC(_ image: CIImage) throws -> Data {
        var fmt = CIFormat.RGBA8
        if #available(iOS 17.0, *) { fmt = .RGB10 }   // 10 bits por canal cuando el sistema lo permite
        do {
            if let d = try context.heifRepresentation(of: image, format: fmt, colorSpace: displayP3, options: [:]) { return d }
            throw EngineError.msg("Core Image no devolvió datos")
        } catch {
            if error is EngineError { throw error }
            throw EngineError.msg("Core Image no pudo crear el HEIC (\(error.localizedDescription))")
        }
    }
}

enum EngineError: LocalizedError {
    case msg(String)
    var errorDescription: String? { if case .msg(let m) = self { return m }; return nil }
}
