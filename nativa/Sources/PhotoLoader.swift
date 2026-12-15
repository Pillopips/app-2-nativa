import CoreImage
import Foundation

enum PhotoLoader {
    /// Abre el original a resolución completa. Los RAW/ProRAW se revelan con el motor de Apple.
    static func load(data: Data, isRaw: Bool, typeHint: String?) -> CIImage? {
        if isRaw, let raw = CIRAWFilter(imageData: data, identifierHint: typeHint), let out = raw.outputImage {
            return out
        }
        return CIImage(data: data, options: [.applyOrientationProperty: true])
    }
}
