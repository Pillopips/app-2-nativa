import SwiftUI

// MARK: - Colores del editor web (variables CSS de :root)

extension Color {
    init(hex: String) {
        var s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        if s.count == 3 { s = s.map { "\($0)\($0)" }.joined() }
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        self.init(red: Double((v >> 16) & 255) / 255, green: Double((v >> 8) & 255) / 255, blue: Double(v & 255) / 255)
    }
    static let bg = Color(hex: "#09090a")
    static let chrome = Color(hex: "#101012")
    static let raise = Color(hex: "#1d1d20")
    static let raise2 = Color(hex: "#27272b")
    static let raise3 = Color(hex: "#323237")
    static let txt = Color(hex: "#ededef")
    static let soft = Color(hex: "#c7c7cc")
    static let mut = Color(hex: "#8e8e95")
    static let dim = Color(hex: "#5f5f66")
    static let railOff = Color(hex: "#6b6b72")
    static let chipOn = Color(hex: "#f2f2f3")
    static let chipOnTxt = Color(hex: "#0b0b0c")
    static let track = Color(hex: "#2d2d31")
    static let fillTrack = Color(hex: "#dcdcdf")
}

// MARK: - Iconos SVG del editor web (Resources/icons.json, caja de 24×24)

struct IconPart: Decodable {
    let o: [Float]
    let f: Bool
    let s: Bool
    let a: Float
    let d: [Float]
}

enum IconLib {
    static let all: [String: [IconPart]] = {
        guard let url = AppContent.url("icons", "json"),
              let data = try? Data(contentsOf: url),
              let d = try? JSONDecoder().decode([String: [IconPart]].self, from: data) else { return [:] }
        return d
    }()

    static func path(_ o: [Float], scale k: CGFloat) -> Path {
        var p = Path()
        var i = 0
        func pt(_ j: Int) -> CGPoint { CGPoint(x: CGFloat(o[j]) * k, y: CGFloat(o[j + 1]) * k) }
        while i < o.count {
            let op = Int(o[i]); i += 1
            switch op {
            case 0: p.move(to: pt(i)); i += 2
            case 1: p.addLine(to: pt(i)); i += 2
            case 2: p.addCurve(to: pt(i + 4), control1: pt(i), control2: pt(i + 2)); i += 6
            default: p.closeSubpath()
            }
        }
        return p
    }
}

/// Icono del editor web: trazo redondeado del color del texto (foregroundStyle).
struct Icon: View {
    let name: String
    var size: CGFloat = 24
    var lw: CGFloat = 1.6

    init(_ name: String, size: CGFloat = 24, lw: CGFloat = 1.6) {
        self.name = name; self.size = size; self.lw = lw
    }

    var body: some View {
        Canvas { ctx, sz in
            let k = sz.width / 24
            for part in IconLib.all[name] ?? [] {
                let p = IconLib.path(part.o, scale: k)
                var c = ctx
                c.opacity = Double(part.a)
                if part.f { c.fill(p, with: .foreground) }
                if part.s {
                    let dash = part.d.map { CGFloat($0) * k }
                    c.stroke(p, with: .foreground, style: StrokeStyle(lineWidth: lw * k, lineCap: .round, lineJoin: .round, dash: dash))
                }
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Datos de la interfaz del editor web (Resources/ui.json)

struct ToolItem: Identifiable {
    let id: String
    let label: String
    var index: Int { ParamTable.index[id] ?? 0 }
    var def: ParamDef? { ParamTable.index[id].map { ParamTable.defs[$0] } }
}

struct OptionRow {
    let id: String
    let names: [String]
    let zeroIs: Int     // opción que vale «0» (1 = la primera)
    let label: String
}

struct ToolGroup: Identifiable {
    let id: String
    let name: String
    let icon: String
    let items: [ToolItem]
    var options: OptionRow? = nil
    var seed: String? = nil
}

struct GrainType: Identifiable {
    let name: String
    let hint: String
    let p: [String: Float]
    var id: String { name }
}

enum UIData {
    private static let raw: [String: Any] = {
        guard let url = AppContent.url("ui", "json"),
              let data = try? Data(contentsOf: url),
              let d = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [:] }
        return d
    }()

    static let toolIcon: [String: String] = (raw["toolIcon"] as? [String: String]) ?? [:]
    static let labelIcon: [String: String] = (raw["labelIcon"] as? [String: String]) ?? [:]

    static func icon(_ id: String, _ label: String) -> String { toolIcon[id] ?? labelIcon[label] ?? "t-dial" }

    private static func items(_ any: Any?) -> [ToolItem] {
        guard let arr = any as? [Any] else { return [] }
        return arr.compactMap { it in
            if let s = it as? String { return ToolItem(id: s, label: ParamTable.index[s].map { ParamTable.defs[$0].label } ?? s) }
            if let a = it as? [Any], let id = a.first as? String { return ToolItem(id: id, label: (a.count > 1 ? a[1] as? String : nil) ?? id) }
            return nil
        }
    }

    /// Ajustes: Luz, Color, Detalle, Look, Tono dividido (como ADJ_GROUPS).
    static let adjust: [ToolGroup] = ((raw["adj"] as? [[Any]]) ?? []).compactMap { g in
        guard let name = g.first as? String else { return nil }
        return ToolGroup(id: name, name: name, icon: "t-dial", items: items(g.count > 2 ? g[2] : nil))
    }

    private static let fxIcons = ["Flash": "t-flash", "Resplandor": "t-glow", "Dreamy": "t-dream", "Halación": "t-hal",
                                  "Fuga de luz": "t-leak", "Polvo y arañazos": "t-dust", "Aberración cromática": "t-aber"]

    /// Efectos: cada efecto es una pieza (FX_GROUPS).
    static let fx: [ToolGroup] = ((raw["fx"] as? [[Any]]) ?? []).compactMap { g in
        guard let name = g.first as? String else { return nil }
        var tg = ToolGroup(id: name, name: name, icon: fxIcons[name] ?? "t-dial", items: items(g.count > 2 ? g[2] : nil))
        if name == "Fuga de luz" {
            tg.options = OptionRow(id: "leakType", names: leakTypes, zeroIs: 0, label: "Tipo de fuga")
            tg.seed = "leakSeed"
        }
        if name == "Polvo y arañazos" { tg.seed = "dustSeed" }
        return tg
    }

    static let leakTypes: [String] = (raw["leakTypes"] as? [String]) ?? []

    /// Dream: piezas (DZ_PIECES) con su selector de modo.
    static let dream: [ToolGroup] = ((raw["dzPieces"] as? [[Any]]) ?? []).compactMap { g in
        guard g.count >= 4, let key = g[0] as? String, let name = g[1] as? String, let icon = g[2] as? String else { return nil }
        var tg = ToolGroup(id: key, name: name, icon: icon, items: items(g[3]))
        if g.count > 4, let o = g[4] as? [Any], o.count >= 4, let oid = o[0] as? String, let names = o[1] as? [String] {
            let z = (o[2] as? Int) ?? Int((o[2] as? Double) ?? 1)
            tg.options = OptionRow(id: oid, names: names, zeroIs: z, label: (o[3] as? String) ?? "")
        }
        return tg
    }

    static let bands: [(name: String, color: String)] = ((raw["bands"] as? [[String]]) ?? []).map { ($0[0], $0.count > 1 ? $0[1] : "#fff") }

    static let grainTypes: [GrainType] = ((raw["grainTypes"] as? [[String: Any]]) ?? []).compactMap { g in
        guard let n = g["name"] as? String else { return nil }
        var p: [String: Float] = [:]
        for (k, v) in (g["p"] as? [String: Any]) ?? [:] { if let d = v as? Double { p[k] = Float(d) } else if let i = v as? Int { p[k] = Float(i) } }
        return GrainType(name: n, hint: (g["hint"] as? String) ?? "", p: p)
    }

    static let frStyles: [String] = (raw["frStyles"] as? [String]) ?? []
    static let frVisible: [Int] = [0, 1, 2, 4, 6, 7, 8, 9]
    static let frSugg: [[Float]] = ((raw["frSugg"] as? [[Double]]) ?? []).map { $0.map { Float($0) } }
    static let frColors: [(name: String, hsl: [Float])] = ((raw["frColors"] as? [[Any]]) ?? []).compactMap { c in
        guard let n = c.first as? String, let v = c.last as? [Double] else { return nil }
        return (n, v.map { Float($0) })
    }

    struct DreamLook: Identifiable { let group: String; let name: String; let c: [String]; let d: [String: Float]; var id: String { name } }
    static let dreamLooks: [DreamLook] = ((raw["dzLooks"] as? [[String: Any]]) ?? []).compactMap { l in
        guard let g = l["group"] as? String, let n = l["name"] as? String else { return nil }
        var d: [String: Float] = [:]
        for (k, v) in (l["d"] as? [String: Any]) ?? [:] { if let x = v as? Double { d[k] = Float(x) } else if let i = v as? Int { d[k] = Float(i) } }
        return DreamLook(group: g, name: n, c: (l["c"] as? [String]) ?? [], d: d)
    }
}

// MARK: - Piezas de la interfaz

/// Chip de la fila de categorías (12,5 pt, 26 de alto; el elegido en blanco).
struct WebChip: View {
    let title: String
    let on: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12.5, weight: on ? .medium : .regular))
                .padding(.horizontal, 12).frame(height: 26)
                .background(on ? Color.chipOn : Color.clear, in: Capsule())
                .foregroundStyle(on ? Color.chipOnTxt : Color.soft)
        }
        .buttonStyle(.plain)
    }
}

/// Botón de acción a la derecha de la fila de chips («Guardar look», «Restablecer»…).
struct ActionPill: View {
    let icon: String
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Icon(icon, size: 16, lw: 1.8)
                Text(title).font(.system(size: 11.5, weight: .semibold))
            }
            .padding(.leading, 11).padding(.trailing, 13).frame(height: 32)
            .background(Color.raise, in: Capsule())
            .foregroundStyle(Color.soft)
        }
        .buttonStyle(.plain)
    }
}

/// Píldora de opción (estilo de marco, tipo de fuga, proporción…): 40 de alto, fondo elevado; la elegida en blanco.
struct WebPill: View {
    let title: String
    let on: Bool
    var height: CGFloat = 40
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12.5, weight: on ? .medium : .regular))
                .padding(.horizontal, 15).frame(height: height)
                .background(on ? Color.chipOn : Color.raise, in: Capsule())
                .foregroundStyle(on ? Color.chipOnTxt : Color.soft)
        }
        .buttonStyle(.plain)
    }
}

/// Herramienta de la tira: icono en un círculo + nombre; si está editada, el círculo se enciende y aparece su valor.
struct ToolKnob: View {
    let icon: String
    let label: String
    let modified: Bool
    var value: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    Circle().fill(modified ? Color.raise3 : Color.raise)
                    if modified { Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 1.5) }
                    Icon(icon, size: 22, lw: 1.5).foregroundStyle(modified ? Color.white : Color.soft)
                }
                .frame(width: 46, height: 46)
                .overlay(alignment: .topLeading) {
                    if modified, let v = value {
                        Text(v)
                            .font(.system(size: 9.5, weight: .bold)).monospacedDigit()
                            .lineLimit(1)
                            .padding(.horizontal, 6).padding(.vertical, 1)
                            .background(Color.chipOn, in: Capsule())
                            .foregroundStyle(Color.chipOnTxt)
                            .offset(x: 23 + 9, y: -5)
                            .fixedSize()
                    }
                }
                Text(label)
                    .font(.system(size: 10.5))
                    .foregroundStyle(modified ? Color.txt : Color.mut)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(width: 72)
            }
            .frame(width: 72)
        }
        .buttonStyle(.plain)
    }
}

/// Deslizador del modo herramienta (como VSCO): pista gris fina con una marca en el valor por defecto, tirador blanco
/// y el valor encima del tirador. `gradient` pinta la pista con colores (HSL).
struct WebSlider: View {
    @Binding var value: Float
    let range: ClosedRange<Float>
    var origin: Float? = nil          // valor por defecto (marca en la pista; el tirador se engancha ahí)
    var hue = false                   // pista con el arcoíris de tonos
    var tint: Color? = nil            // color de la pista
    var gradient: [Color]? = nil      // pista degradada (HSL)
    var label: String? = nil
    var valueText: String = ""
    var onEnd: () -> Void = {}
    @State private var lastTap = Date.distantPast       // doble toque = vuelve a su valor de partida (como en la web)
    @State private var startValue: Float?

    var body: some View {
        GeometryReader { g in
            let th: CGFloat = 24
            let w = max(1, g.size.width - th)
            let span = range.upperBound - range.lowerBound
            let p = CGFloat(span > 0 ? (min(max(value, range.lowerBound), range.upperBound) - range.lowerBound) / span : 0)
            let o = CGFloat(span > 0 ? ((origin ?? range.lowerBound) - range.lowerBound) / span : 0)
            let tx = th / 2 + w * p
            ZStack {
                if let l = label {
                    Text(l).font(.system(size: 12.5)).foregroundStyle(Color.mut).lineLimit(1)
                        .frame(width: g.size.width, alignment: .leading)
                        .position(x: g.size.width / 2, y: 10)
                }
                Text(valueText)
                    .font(.system(size: 13.5, weight: .semibold)).monospacedDigit()
                    .foregroundStyle(.white)
                    .fixedSize()
                    .position(x: label == nil ? min(max(tx, 24), g.size.width - 24) : min(max(tx, 130), g.size.width - 24), y: 10)
                Group {
                    if hue {
                        Capsule().fill(LinearGradient(colors: (0...12).map { Color(hue: Double($0) / 12, saturation: 0.75, brightness: 0.95) },
                                                      startPoint: .leading, endPoint: .trailing))
                            .frame(width: w, height: 4)
                    } else if let gr = gradient {
                        Capsule().fill(LinearGradient(colors: gr, startPoint: .leading, endPoint: .trailing))
                            .frame(width: w, height: 4)
                    } else {
                        Capsule().fill(tint ?? Color.track).frame(width: w, height: 2)
                    }
                }
                .position(x: th / 2 + w / 2, y: 42)
                if origin != nil && !hue {
                    Capsule().fill(Color.white.opacity(0.45)).frame(width: 2, height: 9)
                        .position(x: th / 2 + w * o, y: 42)
                }
                Circle().fill(Color.white)
                    .shadow(color: .black.opacity(0.5), radius: 4, y: 1.5)
                    .frame(width: th, height: th)
                    .position(x: tx, y: 42)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { v in
                    if startValue == nil { startValue = value }
                    let x = min(max(0, v.location.x - th / 2), w)
                    var nv = range.lowerBound + Float(x / w) * span
                    if let o2 = origin, abs(nv - o2) < span * 0.012 { nv = o2 }    // se engancha al valor por defecto
                    value = nv
                }
                .onEnded { v in
                    let tapLike = hypot(v.translation.width, v.translation.height) < 8
                    if tapLike {
                        if Date().timeIntervalSince(lastTap) < 0.35 {
                            value = origin ?? startValue ?? value            // doble toque: al valor de partida
                            lastTap = .distantPast
                        } else {
                            if let s0 = startValue { value = s0 }            // un toque suelto no mueve el deslizador
                            lastTap = Date()
                        }
                    } else { lastTap = .distantPast }
                    startValue = nil
                    onEnd()
                })
        }
        .frame(height: 58)
    }
}

/// Encabezado vertical de un grupo de miniaturas (como en la web: texto girado, en mayúsculas).
struct VerticalHeader: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 9.5, weight: .semibold))
            .tracking(0.6)
            .foregroundStyle(Color.dim)
            .lineLimit(1)
            .fixedSize()
            .rotationEffect(.degrees(-90))
            .frame(width: 14, height: 78)
    }
}
