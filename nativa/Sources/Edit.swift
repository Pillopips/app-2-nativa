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
        guard let url = AppContent.url("params", "json"),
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
    var fChar: Float = 0           // Carácter del filtro (−6…+6, como en VSCO)
    var fWarm: Float = 0           // Calidez del filtro (−6…+6)
    var fxSil: Float = 0           // Dream nuevo: personas en silueta (0…1)
    var fxBlur: Float = 1          // Dream nuevo / Impreso 70: cuánto desenfocan (0…1; en Dream 2, hasta 2)
    var fxSharp: Float = 0         // Dream nuevo / Impreso 70: el sujeto nítido (0…1)
    var fxPal = 0                  // Dream nuevo / Impreso 70 arcoíris: paleta elegida (0 = la original)
    var fxGrain: Float = 1         // Dream nuevo / Impreso 70: el ruido que traen (0 = nada, 1 = el suyo, hasta 2)
    var curves = CurveSet()
    var geo = Geometry()
    var fGrain: Float = 1          // grano propio del look: 0 = quitado (p. ej. al elegir un tipo de grano), 1 = el suyo, hasta 1,5
    var moon: Float? = nil         // control «Luna» (0…12); nil = sin tocar: empieza solo al poner un filtro (ver `moonValue`)
    var moonAt: [Float] = []       // dónde ha tocado el usuario para señalar la luna (fracción de la foto); vacío = la que encuentra la app
    var moonSize: Float = 0        // su «Tamaño» (−6…+6; 0 = la zona que mide la app)
    var moonGlow: Float = 0        // su «Resplandor» (0…12; 0 = baja con la luna)
    var layers: [Layer] = []       // capas (fotos, fugas, polvo), de abajo arriba
    var maskVer = 0                // versión de los trazos del pincel en esta sesión (no se guarda: la máscara va en su archivo)

    subscript(i: Int) -> Float {
        get { v[i] }
        set { v[i] = newValue }
    }

    /// Lo que vale ahora el control «Luna». Sin tocarlo, solo actúa con los filtros de VSCO (son los que la queman): sin filtro, en Dream,
    /// en Impreso y en los looks de película está a 0.
    var moonValue: Float {
        if let m = moon { return m }
        guard let id = filterId, FilterLibrary.shared.has(id) else { return 0 }
        return Moon.start * min(1, max(0, strength) * 4)
    }

    /// Hay algo tocado en la herramienta «Luna».
    var moonTouched: Bool { moon != nil || !moonAt.isEmpty || moonSize != 0 || moonGlow != 0 }
    mutating func clearMoon() { moon = nil; moonAt = []; moonSize = 0; moonGlow = 0 }

    var hslAny: Bool {
        for i in P.hslH0...P.hslL7 where abs(v[i]) > 0.001 { return true }
        return false
    }
}

// MARK: - Lectura tolerante: una versión nueva de la app nunca pierde ediciones guardadas por otra anterior

extension Edit {
    private enum K: String, CodingKey { case values, v, filterId, strength, fChar, fWarm, fxSil, fxBlur, fxSharp, fxPal, fxGrain, curves, geo, fGrain, layers, moon, moonAt, moonSize, moonGlow }

    /// Los ajustes se guardan por nombre ({"exposure": 0.3, …}), así que añadir o reordenar ajustes no rompe nada.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: K.self)
        var vals = ParamTable.defaults
        if let byName = try? c.decodeIfPresent([String: Float].self, forKey: .values) {
            for (k, x) in byName { if let i = ParamTable.index[k], i < vals.count { vals[i] = x } }
        } else if let arr = try? c.decodeIfPresent([Float].self, forKey: .v) {
            for i in 0..<min(arr.count, vals.count) { vals[i] = arr[i] }     // formato antiguo (por posición)
        }
        v = vals
        filterId = (try? c.decodeIfPresent(String.self, forKey: .filterId)) ?? nil
        strength = min(1, max(0, (try? c.decodeIfPresent(Float.self, forKey: .strength)) ?? 1))   // como VSCO: nunca más del filtro completo
        fChar = (try? c.decodeIfPresent(Float.self, forKey: .fChar)) ?? 0
        fWarm = (try? c.decodeIfPresent(Float.self, forKey: .fWarm)) ?? 0
        fxSil = min(1, max(0, (try? c.decodeIfPresent(Float.self, forKey: .fxSil)) ?? 0))
        fxBlur = min(2, max(0, (try? c.decodeIfPresent(Float.self, forKey: .fxBlur)) ?? 1))
        fxSharp = min(1, max(0, (try? c.decodeIfPresent(Float.self, forKey: .fxSharp)) ?? 0))
        fxPal = min(max((try? c.decodeIfPresent(Int.self, forKey: .fxPal)) ?? 0, 0), 15)
        fxGrain = min(2, max(0, (try? c.decodeIfPresent(Float.self, forKey: .fxGrain)) ?? 1))
        curves = (try? c.decodeIfPresent(CurveSet.self, forKey: .curves)) ?? CurveSet()
        geo = (try? c.decodeIfPresent(Geometry.self, forKey: .geo)) ?? Geometry()
        fGrain = (try? c.decodeIfPresent(Float.self, forKey: .fGrain)) ?? 1
        moon = ((try? c.decodeIfPresent(Float.self, forKey: .moon)) ?? nil).map { min(12, max(0, $0)) }
        let at = ((try? c.decodeIfPresent([Float].self, forKey: .moonAt)) ?? nil) ?? []
        moonAt = at.count == 2 ? at : []
        moonSize = min(6, max(-6, (try? c.decodeIfPresent(Float.self, forKey: .moonSize)) ?? 0))
        moonGlow = min(12, max(0, (try? c.decodeIfPresent(Float.self, forKey: .moonGlow)) ?? 0))
        layers = ((try? c.decodeIfPresent([Lenient<Layer>].self, forKey: .layers)) ?? nil)?.compactMap { $0.value } ?? []
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: K.self)
        var byName: [String: Float] = [:]
        for (i, d) in ParamTable.defs.enumerated() where i < v.count { byName[d.id] = v[i] }
        if byName.isEmpty { try c.encode(v, forKey: .v) } else { try c.encode(byName, forKey: .values) }
        try c.encodeIfPresent(filterId, forKey: .filterId)
        try c.encode(strength, forKey: .strength)
        if fChar != 0 { try c.encode(fChar, forKey: .fChar) }
        if fWarm != 0 { try c.encode(fWarm, forKey: .fWarm) }
        if fxSil != 0 { try c.encode(fxSil, forKey: .fxSil) }
        if fxBlur != 1 { try c.encode(fxBlur, forKey: .fxBlur) }
        if fxSharp != 0 { try c.encode(fxSharp, forKey: .fxSharp) }
        if fxPal != 0 { try c.encode(fxPal, forKey: .fxPal) }
        if fxGrain != 1 { try c.encode(fxGrain, forKey: .fxGrain) }
        try c.encode(curves, forKey: .curves)
        try c.encode(geo, forKey: .geo)
        try c.encode(fGrain, forKey: .fGrain)
        try c.encodeIfPresent(moon, forKey: .moon)
        if !moonAt.isEmpty { try c.encode(moonAt, forKey: .moonAt) }
        if moonSize != 0 { try c.encode(moonSize, forKey: .moonSize) }
        if moonGlow != 0 { try c.encode(moonGlow, forKey: .moonGlow) }
        if !layers.isEmpty { try c.encode(layers, forKey: .layers) }
    }
}

extension Geometry {
    private enum K: String, CodingKey { case angle, quarter, flip, aspect, w, h, ox, oy }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: K.self)
        angle = (try? c.decodeIfPresent(Float.self, forKey: .angle)) ?? 0
        quarter = (try? c.decodeIfPresent(Int.self, forKey: .quarter)) ?? 0
        flip = (try? c.decodeIfPresent(Bool.self, forKey: .flip)) ?? false
        aspect = (try? c.decodeIfPresent(String.self, forKey: .aspect)) ?? "orig"
        w = (try? c.decodeIfPresent(Float.self, forKey: .w)) ?? 0
        h = (try? c.decodeIfPresent(Float.self, forKey: .h)) ?? 0
        ox = (try? c.decodeIfPresent(Float.self, forKey: .ox)) ?? 0
        oy = (try? c.decodeIfPresent(Float.self, forKey: .oy)) ?? 0
    }
}

extension CurveSet {
    private enum K: String, CodingKey { case m, r, g, b }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: K.self)
        func pts(_ k: K) -> CurvePoints {
            guard let p = try? c.decodeIfPresent(CurvePoints.self, forKey: k), p.count >= 2, p.allSatisfy({ $0.count == 2 }) else { return CurveSet.identity }
            return p
        }
        m = pts(.m); r = pts(.r); g = pts(.g); b = pts(.b)
    }
}
