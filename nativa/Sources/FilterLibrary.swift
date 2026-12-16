import Foundation
import Metal

struct FilterDef: Codable, Identifiable, Hashable {
    let id: String
    let col: String
    let name: String
    let c: [String]
    let custom: Bool?
}

/// Los 216 filtros de VSCO (vs-faux) + copias exactas medidas, como tablas de color 3D de 25×25×25.
final class FilterLibrary {
    static let shared = FilterLibrary()
    static let n = 25

    let filters: [FilterDef]
    let collections: [String]
    private let vs: Data?
    private let customData: Data?
    private var indexOf: [String: Int] = [:]
    private var cache: [String: MTLTexture] = [:]
    private var order: [String] = []
    private let lock = NSLock()            // varias sesiones (editor, miniaturas, compartir) piden tablas a la vez

    private init() {
        var list: [FilterDef] = []
        if let url = Bundle.main.url(forResource: "filters", withExtension: "json"),
           let d = try? Data(contentsOf: url),
           let f = try? JSONDecoder().decode([FilterDef].self, from: d) { list = f }
        filters = list
        var seen = Set<String>()
        collections = list.map { $0.col }.filter { seen.insert($0).inserted }
        if let url = Bundle.main.url(forResource: "vslut", withExtension: "bin") {
            vs = try? Data(contentsOf: url, options: .alwaysMapped)
        } else { vs = nil }
        if let url = Bundle.main.url(forResource: "vslut_custom", withExtension: "bin") {
            customData = try? Data(contentsOf: url)
        } else { customData = nil }
        var k = 0
        for f in list where f.custom != true { indexOf[f.id] = k; k += 1 }
    }

    func texture(for id: String, device: MTLDevice) -> MTLTexture? {
        lock.lock(); defer { lock.unlock() }
        if let t = cache[id] { return t }
        let n = FilterLibrary.n, per = n * n * n * 3
        var rgb = [UInt8](repeating: 0, count: per)
        let isCustom = filters.first { $0.id == id }?.custom == true
        if isCustom {
            guard let d = customData, d.count >= per else { return nil }
            rgb = [UInt8](d.prefix(per))
        } else {
            guard let d = vs, let k = indexOf[id], d.count >= (k + 1) * per else { return nil }
            rgb = [UInt8](d.subdata(in: (k * per)..<((k + 1) * per)))
        }
        var rgba = [UInt8](repeating: 255, count: n * n * n * 4)
        for i in 0..<(n * n * n) {
            rgba[i * 4] = rgb[i * 3]
            rgba[i * 4 + 1] = rgb[i * 3 + 1]
            rgba[i * 4 + 2] = rgb[i * 3 + 2]
        }
        let desc = MTLTextureDescriptor()
        desc.textureType = .type3D
        desc.pixelFormat = .rgba8Unorm
        desc.width = n; desc.height = n; desc.depth = n
        desc.usage = .shaderRead
        guard let tex = device.makeTexture(descriptor: desc) else { return nil }
        tex.replace(region: MTLRegionMake3D(0, 0, 0, n, n, n), mipmapLevel: 0, slice: 0,
                    withBytes: rgba, bytesPerRow: n * 4, bytesPerImage: n * n * 4)
        cache[id] = tex
        order.append(id)
        if order.count > 6 { let old = order.removeFirst(); cache[old] = nil }
        return tex
    }
}
