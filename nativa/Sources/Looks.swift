import Foundation

/// Look de la biblioteca (Looks, Tendencia, Película): una capa de ajustes que se suma a los tuyos con la intensidad del filtro.
struct LookDef: Codable, Identifiable {
    let name: String
    let c: [String]
    let d: [String: Float]
    var id: String { name }
}

/// Look guardado por el usuario: al aplicarlo carga sus ajustes en los deslizadores.
struct OwnLook: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var edit: Edit
}

enum LookLibrary {
    static let collections: [(key: String, title: String)] = [("looks", "Looks"), ("trend", "Tendencia"), ("film", "Película")]

    static let all: [String: [LookDef]] = {
        guard let url = AppContent.url("looks", "json"),
              let data = try? Data(contentsOf: url),
              let d = try? JSONDecoder().decode([String: [LookDef]].self, from: data) else { return [:] }
        return d
    }()

    static func id(_ key: String, _ name: String) -> String { "look:\(key):\(name)" }

    static func look(for filterId: String?) -> LookDef? {
        guard let f = filterId, f.hasPrefix("look:") else { return nil }
        let parts = f.split(separator: ":", maxSplits: 2).map(String.init)
        guard parts.count == 3 else { return nil }
        if parts[1] == "dream" {
            guard let l = UIData.dreamLooks.first(where: { $0.name == parts[2] }) else { return nil }
            return LookDef(name: l.name, c: l.c, d: l.d)
        }
        return all[parts[1]]?.first { $0.name == parts[2] }
    }

    static func displayName(_ filterId: String) -> String {
        if let l = look(for: filterId) { return l.name }
        return FilterLibrary.shared.filters.first { $0.id == filterId }?.name ?? filterId
    }

    /// Valores que no se suman: gana el manual si lo has tocado.
    static let hueLayer: Set<String> = ["leakHue", "leakAngle", "leakType", "leakSeed", "dustSeed", "shHue", "hiHue", "midHue", "dzMode",
                                        "dzAngle", "dzFocusPos", "dzTintHue", "dzGlowMode", "dzGlowHue", "dzHalHue", "dzGrainMode",
                                        "frStyle", "frThick", "frHue", "frSat", "frLum", "frRound", "frShadow", "frRough", "frSeed"]

    static let grainKeys: Set<String> = ["grain", "grainSize", "grainRough", "grainColor", "grainSoft", "grainClump", "grainOutlier",
                                         "grainShadow", "grainMid", "grainHigh"]

    /// Escala del grano del look: la cantidad va con fGrain; con 0 el resto de ajustes de grano del look tampoco cuenta.
    static func fgScale(_ id: String, _ e: Edit) -> Float {
        if id == "grain" { return e.fGrain }
        return grainKeys.contains(id) && e.fGrain <= 0 ? 0 : 1
    }

    /// Lo que el look suma a un ajuste (sin acotar), como layerDelta en la web.
    static func layerDelta(_ i: Int, _ e: Edit) -> Float {
        guard let lk = look(for: e.filterId), i < ParamTable.defs.count else { return 0 }
        let d = ParamTable.defs[i]
        guard let val = lk.d[d.id], !hueLayer.contains(d.id) else { return 0 }
        return (val - d.def) * e.strength * fgScale(d.id, e)
    }

    /// ¿El look elegido trae grano propio?
    static func lookHasGrain(_ e: Edit) -> Bool {
        guard let lk = look(for: e.filterId) else { return false }
        return lk.d.keys.contains { grainKeys.contains($0) }
    }

    /// Valores efectivos (los que van al sombreador) = tus ajustes + capa del look × intensidad, siempre dentro de su rango;
    /// y el límite de teñido del look. Igual que eff() en la web.
    static func effective(_ e: Edit) -> (edit: Edit, cap: (Float, Float, Float)) {
        guard ParamTable.defs.count == P.count, e.v.count == P.count else { return (e, (0, 1, 1)) }
        var out = e
        let lk = look(for: e.filterId)
        for (i, d) in ParamTable.defs.enumerated() {
            var x = e.v[i]
            if let lk, let val = lk.d[d.id], !hueLayer.contains(d.id) { x += (val - d.def) * e.strength * fgScale(d.id, e) }
            out.v[i] = min(d.max, max(d.min, x))
        }
        guard let lk else { return (out, (0, 1, 1)) }
        for (k, val) in lk.d where hueLayer.contains(k) {
            if let i = ParamTable.index[k], abs(e.v[i] - ParamTable.defs[i].def) < 1e-6 { out.v[i] = val }
        }
        let capY = 1.5 + 1.2 * max(0, e.v[P.saturation]) + 0.8 * max(0, e.v[P.vibrance]) + max(0, e.strength - 1)
        let tints = abs(e.v[P.temp]) + abs(e.v[P.tint])
        let splits = e.v[P.shSat] + e.v[P.hiSat] + e.v[P.midSat]
        let capZ = max(1, e.strength) + 3 * tints + 3 * splits
        return (out, (1, capY, capZ))
    }
}

/// Looks propios guardados en el iPhone (Documents/looks.json).
@MainActor
final class OwnLookStore: ObservableObject {
    static let shared = OwnLookStore()
    @Published private(set) var looks: [OwnLook] = []
    private let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("looks.json")

    init() {
        if let d = try? Data(contentsOf: url), let l = try? JSONDecoder().decode([OwnLook].self, from: d) { looks = l }
    }

    func add(name: String, edit: Edit) {
        var e = edit
        e.geo = Geometry()
        e.layers = e.layers.filter { $0.kind != .photo }      // el look lleva las fugas y el polvo, no las fotos de cada foto
        e.maskVer = 0
        looks.insert(OwnLook(name: name, edit: e), at: 0)
        save()
    }

    func remove(_ id: UUID) {
        looks.removeAll { $0.id == id }
        save()
    }

    func replaceAll(_ l: [OwnLook]) { looks = l; save() }

    private func save() {
        if let d = try? JSONEncoder().encode(looks) { try? d.write(to: url, options: .atomic) }
    }
}
