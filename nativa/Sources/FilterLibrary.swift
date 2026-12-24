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
    private let ids: Set<String>
    private let vs: Data?
    private let customData: Data?
    private let sub: Data?                 // Carácter y Calidez: 6 tablas por filtro (car −6, −3, +3, +6; cal −6, +6)
    private var subSlot: [String: Int] = [:]
    private var subCal = Set<String>()
    private(set) var subIds: [String] = []     // filtros con subajustes, en el orden de las tablas
    private var indexOf: [String: Int] = [:]
    private var cache: [String: MTLTexture] = [:]
    private var order: [String] = []
    private let lock = NSRecursiveLock()            // varias sesiones (editor, miniaturas, compartir) piden tablas a la vez

    private init() {
        var list: [FilterDef] = []
        if let url = AppContent.url("filters", "json"),
           let d = try? Data(contentsOf: url),
           let f = try? JSONDecoder().decode([FilterDef].self, from: d) { list = f }
        filters = list
        ids = Set(list.map { $0.id })
        var seen = Set<String>()
        collections = list.map { $0.col }.filter { seen.insert($0).inserted }
        if let url = AppContent.url("vslut", "bin") {
            vs = try? Data(contentsOf: url, options: .alwaysMapped)
        } else { vs = nil }
        if let url = AppContent.url("vslut_custom", "bin") {
            customData = try? Data(contentsOf: url)
        } else { customData = nil }
        if let url = AppContent.url("vsub", "bin") {
            sub = try? Data(contentsOf: url, options: .alwaysMapped)
        } else { sub = nil }
        if sub != nil, let url = AppContent.url("vsub", "json"), let d = try? Data(contentsOf: url),
           let arr = (try? JSONSerialization.jsonObject(with: d)) as? [[String: Any]] {
            for (i, e) in arr.enumerated() {
                guard let id = e["id"] as? String else { continue }
                subSlot[id] = i; subIds.append(id)
                if (e["cal"] as? Bool) == true { subCal.insert(id) }
            }
        }
        var k = 0
        for f in list where f.custom != true { indexOf[f.id] = k; k += 1 }
    }

    /// ¿Es uno de los filtros con tabla de color (VSCO y copias)?
    func has(_ id: String) -> Bool { ids.contains(id) }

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
        guard let tex = FilterLibrary.makeTexture(rgb, device: device) else { return nil }
        remember(id, tex)
        return tex
    }

    private func remember(_ key: String, _ tex: MTLTexture) {
        cache[key] = tex
        order.append(key)
        if order.count > 12 { let old = order.removeFirst(); cache[old] = nil }
    }

    private static func makeTexture(_ rgb: [UInt8], device: MTLDevice) -> MTLTexture? {
        let n = FilterLibrary.n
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
        return tex
    }

    // MARK: Carácter y Calidez

    /// ¿Este filtro tiene Carácter y/o Calidez? (los que se midieron en VSCO)
    func subSupport(_ id: String?) -> (char: Bool, warm: Bool) {
        guard let id = id, subSlot[id] != nil else { return (false, false) }
        return (true, subCal.contains(id))
    }

    /// Tabla del filtro con Carácter y Calidez (−6…+6 como en VSCO). Se interpola entre las tablas medidas:
    /// Carácter por tramos (−6, −3, 0, +3, +6) y Calidez recta a cada lado del 0.
    func texture(for id: String, char: Float, warm: Float, device: MTLDevice) -> MTLTexture? {
        let c = max(-6, min(6, (char * 10).rounded() / 10))
        let w = subCal.contains(id) ? max(-6, min(6, (warm * 10).rounded() / 10)) : 0
        let n = FilterLibrary.n, per = n * n * n * 3
        guard c != 0 || w != 0, let s = sub, let vsd = vs, let slot = subSlot[id], let k = indexOf[id],
              s.count >= (slot + 1) * 6 * per, vsd.count >= (k + 1) * per else { return texture(for: id, device: device) }
        let key = "\(id)|\(c)|\(w)"
        lock.lock(); defer { lock.unlock() }
        if let t = cache[key] { return t }
        // pesos sobre las diferencias con la tabla base: [car−6, car−3, car+3, car+6, cal−6, cal+6]
        var wt = [Float](repeating: 0, count: 6)
        let a = abs(c)
        if c < 0 {
            if a <= 3 { wt[1] = a / 3 } else { wt[1] = (6 - a) / 3; wt[0] = (a - 3) / 3 }
        } else if c > 0 {
            if a <= 3 { wt[2] = a / 3 } else { wt[2] = (6 - a) / 3; wt[3] = (a - 3) / 3 }
        }
        if w < 0 { wt[4] = -w / 6 } else if w > 0 { wt[5] = w / 6 }
        var rgb = [UInt8](repeating: 0, count: per)
        vsd.withUnsafeBytes { bp in
            s.withUnsafeBytes { sp in
                let b = bp.bindMemory(to: UInt8.self), t = sp.bindMemory(to: UInt8.self)
                let bo = k * per, so = slot * 6 * per
                for i in 0..<per {
                    let b0 = Float(b[bo + i])
                    var v = b0
                    for j in 0..<6 where wt[j] != 0 { v += wt[j] * (Float(t[so + j * per + i]) - b0) }
                    rgb[i] = UInt8(max(0, min(255, v.rounded())))
                }
            }
        }
        guard let tex = FilterLibrary.makeTexture(rgb, device: device) else { return nil }
        remember(key, tex)
        return tex
    }
}
