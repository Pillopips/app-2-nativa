import Foundation
import Metal

/// Textura de polvo, pelos y arañazos (3072², RGBA8, con mipmaps), generada con DustMap y guardada por semilla.
final class DustTexture {
    static let shared = DustTexture()
    private var cache: [Int: MTLTexture] = [:]
    private var order: [Int] = []
    private let lock = NSLock()

    func texture(seed rawSeed: Float, device: MTLDevice, queue: MTLCommandQueue) -> MTLTexture? {
        let seed = Int(rawSeed.rounded())
        lock.lock(); defer { lock.unlock() }
        if let t = cache[seed] { return t }
        let S = DustMap.size
        let bytes = DustMap.make(size: S, seed: seed)
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: S, height: S, mipmapped: true)
        d.usage = [.shaderRead, .renderTarget]
        guard let t = device.makeTexture(descriptor: d) else { return nil }
        bytes.withUnsafeBytes { raw in
            t.replace(region: MTLRegionMake2D(0, 0, S, S), mipmapLevel: 0, withBytes: raw.baseAddress!, bytesPerRow: S * 4)
        }
        if let cb = queue.makeCommandBuffer(), let bl = cb.makeBlitCommandEncoder() {
            bl.generateMipmaps(for: t); bl.endEncoding(); cb.commit(); cb.waitUntilCompleted()
        }
        cache[seed] = t
        order.append(seed)
        if order.count > 2 { let old = order.removeFirst(); cache[old] = nil }
        return t
    }
}
