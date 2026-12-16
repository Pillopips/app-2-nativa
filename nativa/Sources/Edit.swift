import Foundation

/// Definición de un ajuste (viene de Resources/params.json: la misma tabla que usa el editor web).
struct ParamDef: Codable, Identifiable {
    let id: String
    let label: String
    let min: Float
    let max: Float
    let step: Float
    let def: Float
    let group: String
}

struct ParamItem: Identifiable {
    let index: Int
    let def: ParamDef
    var id: String { def.id }
}

enum ParamTable {
    static let defs: [ParamDef] = {
        guard let url = Bundle.main.url(forResource: "params", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let d = try? JSONDecoder().decode([ParamDef].self, from: data) else { return [] }
        return d
    }()
    static let index: [String: Int] = {
        var d: [String: Int] = [:]
        for (i, p) in defs.enumerated() { d[p.id] = i }
        return d
    }()
    static let defaults: [Float] = defs.count == P.count ? defs.map { $0.def } : [Float](repeating: 0, count: P.count)
    static func group(_ name: String) -> [ParamItem] {
        guard defs.count == P.count else { return [] }
        return defs.enumerated().filter { $0.element.group == name }.map { ParamItem(index: $0.offset, def: $0.element) }
    }
}

/// Todas las ediciones de una foto. JSON neutro: sirve igual en Android y PC.
struct Edit: Codable, Equatable {
    var v: [Float] = ParamTable.defaults
    var filterId: String? = nil
    var strength: Float = 1
    var curves = CurveSet()
    var geo = Geometry()

    subscript(i: Int) -> Float {
        get { v[i] }
        set { v[i] = newValue }
    }

    var hslAny: Bool {
        for i in P.hslH0...P.hslL7 where abs(v[i]) > 0.001 { return true }
        return false
    }
}
