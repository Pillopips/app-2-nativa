import PhotosUI
import SwiftUI

extension Color {
    init(hex: String) {
        var s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        if s.count == 3 { s = s.map { "\($0)\($0)" }.joined() }
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        self.init(red: Double((v >> 16) & 255) / 255, green: Double((v >> 8) & 255) / 255, blue: Double(v & 255) / 255)
    }
    static let bg = Color(red: 0.06, green: 0.06, blue: 0.07)
    static let soft = Color.white.opacity(0.62)
    static let dim = Color.white.opacity(0.40)
}

/// Formato del valor de un ajuste, como en el editor web: ±100 para los de -1…1, grados para los tonos.
/// Ajustes que son una lista de opciones: nombres y la opción que vale «0» (la de por defecto). Las de Dream empiezan en 1.
let enumNames: [String: (names: [String], zeroIs: Int, oneBased: Bool)] = [
    "leakType": (["Borde", "Esquina", "Franja", "Haz", "Velo", "Contorno", "Aleatoria"], 0, false),
    "dzMode": (["Suave", "Sueño", "Inclinado", "Fantasma", "Lente", "Movimiento"], 1, true),
    "dzGrainMode": (["Fino", "Medio", "Grueso", "Con color"], 2, true),
    "dzGlowMode": (["Suave", "Niebla", "Color"], 1, true)
]

func formatValue(_ v: Float, _ d: ParamDef) -> String {
    if let e = enumNames[d.id] {
        var i = Int(v.rounded())
        if e.oneBased { i = i < 1 ? e.zeroIs : i }
        let k = e.oneBased ? i - 1 : i
        return k >= 0 && k < e.names.count ? e.names[k] : "\(i)"
    }
    if d.step >= 1 { return String(format: "%.0f", v) }
    if d.max - d.min > 2.5 { return String(format: d.min < 0 ? "%+.2f" : "%.2f", v) }
    let x = Int((v * 100).rounded())
    return d.min < 0 && x > 0 ? "+\(x)" : "\(x)"
}

enum PanelTab: String, CaseIterable, Identifiable {
    case filters = "Filtros"
    case adjust = "Ajustes"
    case effects = "Efectos"
    case crop = "Recortar"
    case history = "Historial"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .filters: return "camera.filters"
        case .adjust: return "slider.horizontal.3"
        case .effects: return "sparkles"
        case .crop: return "crop.rotate"
        case .history: return "clock.arrow.circlepath"
        }
    }
}

/// Raíz: galería o editor.
struct ContentView: View {
    @StateObject private var model = EditorModel()
    @StateObject private var updates = UpdateChecker()
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 0) {
            if let v = updates.newVersion {
                HStack {
                    Text("Hay una versión nueva: v\(v)").font(.caption.weight(.light))
                    Spacer()
                    Button("Descargar") { if let u = updates.downloadURL { openURL(u) } }
                        .font(.caption)
                }
                .padding(.horizontal, 16).padding(.vertical, 6)
                .background(Color.yellow.opacity(0.16))
            }
            if model.openItem != nil {
                EditorScreen(model: model)
            } else {
                GalleryView(model: model)
            }
        }
        .background(Color.bg.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .task { await updates.check() }
    }
}

struct EditorScreen: View {
    @ObservedObject var model: EditorModel
    @State private var tab: PanelTab = .filters
    @State private var adjustGroup = "Luz"
    @State private var effectsGroup = "Efectos"
    @State private var curveCh = 0

    private var curvesOpen: Bool { tab == .adjust && adjustGroup == "Curvas" }

    var body: some View {
        VStack(spacing: 0) {
            header
            ZStack {
                MetalCanvas(image: model.preview, tick: model.previewTick)
                if model.hasPhoto && tab == .crop && !model.comparing {
                    CropOverlay(model: model)
                }
                if model.hasPhoto && curvesOpen {
                    CurvesOverlay(model: model, ch: curveCh)
                }
                if model.busy { ProgressView().tint(.white) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if !model.info.isEmpty {
                Text(model.info)
                    .font(.system(size: 10, weight: .light))
                    .foregroundStyle(Color.dim)
                    .lineLimit(1)
                    .padding(.vertical, 3)
            }
            panel
                .frame(height: 132)
            bottomBar
        }
        .background(Color.bg.ignoresSafeArea())
        .onChange(of: tab) { t in model.cropMode = (t == .crop) }
    }

    // MARK: barra superior

    private var header: some View {
        HStack(spacing: 18) {
            Button { model.close() } label: { Image(systemName: "chevron.left") }
            Button { model.hdrView.toggle() } label: {
                Text("HDR")
                    .font(.system(size: 11, weight: model.hdrView ? .semibold : .light))
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .overlay(Capsule().stroke(model.hdrView ? Color.white : Color.dim, lineWidth: 1))
                    .foregroundStyle(model.hdrView ? Color.white : Color.dim)
            }
            Spacer()
            Button { model.undo() } label: { Image(systemName: "arrow.uturn.backward") }
                .disabled(!model.canUndo)
                .opacity(model.canUndo ? 1 : 0.3)
            Button { model.redo() } label: { Image(systemName: "arrow.uturn.forward") }
                .disabled(!model.canRedo)
                .opacity(model.canRedo ? 1 : 0.3)
            Image(systemName: model.comparing ? "eye.fill" : "eye")
                .onLongPressGesture(minimumDuration: 0, maximumDistance: 200, pressing: { model.comparing = $0 }, perform: {})
            Menu {
                Button("Guardar SDR (JPEG)") { Task { await model.export(hdr: false) } }
                Button("Guardar HDR (HEIC)") { Task { await model.export(hdr: true) } }
            } label: {
                Text("Exportar").font(.subheadline.weight(.regular))
                    .padding(.horizontal, 12).padding(.vertical, 5)
                    .background(Color.white, in: Capsule())
                    .foregroundStyle(Color.black)
            } primaryAction: {
                Task { await model.export(hdr: model.hdrView) }
            }
            .disabled(model.busy)
        }
        .font(.system(size: 19, weight: .light))
        .foregroundStyle(.white)
        .padding(.horizontal, 16)
        .frame(height: 44)
    }

    // MARK: panel de herramientas

    @ViewBuilder private var panel: some View {
        switch tab {
        case .filters:
            FiltersPanel(model: model)
        case .adjust:
            VStack(spacing: 0) {
                ChipRow(items: ["Luz", "Detalle", "Color", "Look", "Tono dividido", "HSL", "Curvas"], selected: $adjustGroup)
                if adjustGroup == "Curvas" {
                    CurveChannelRow(model: model, ch: $curveCh)
                } else {
                    ParamStrip(model: model, items: ParamTable.group(adjustGroup))
                        .id(adjustGroup)
                }
            }
        case .effects:
            VStack(spacing: 0) {
                ChipRow(items: ["Efectos", "Grano", "Dream", "Marco"], selected: $effectsGroup)
                ParamStrip(model: model, items: effectItems).id(effectsGroup)
            }
        case .crop:
            CropPanel(model: model)
        case .history:
            HistoryPanel(model: model)
        }
    }

    private var effectItems: [ParamItem] {
        switch effectsGroup {
        case "Grano": return ParamTable.group("Grano") + ParamTable.group("Grano avanzado")
        case "Dream": return ParamTable.group("Dream")
        case "Marco": return ParamTable.group("Marco")
        default: return ParamTable.group("Efectos")
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(PanelTab.allCases) { t in
                Button { tab = t } label: {
                    Image(systemName: t.icon)
                        .font(.system(size: 21, weight: .light))
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .foregroundStyle(tab == t ? Color.white : Color.white.opacity(0.38))
                        .overlay(alignment: .topTrailing) {
                            if dot(t) { Circle().fill(Color.yellow).frame(width: 5, height: 5).offset(x: -18, y: 9) }
                        }
                }
                .accessibilityLabel(t.rawValue)
            }
        }
    }

    /// Punto en el icono cuando esa pestaña tiene algo aplicado.
    private func dot(_ t: PanelTab) -> Bool {
        let e = model.edit
        switch t {
        case .filters: return e.filterId != nil
        case .adjust:
            let g: Set<String> = ["Luz", "Detalle", "Color", "Look", "Tono dividido", "HSL"]
            return !e.curves.isIdentity || ParamTable.defs.enumerated().contains { g.contains($0.element.group) && abs(e.v[$0.offset] - $0.element.def) > 1e-4 }
        case .effects:
            let g: Set<String> = ["Efectos", "Grano", "Grano avanzado", "Dream", "Marco"]
            return ParamTable.defs.enumerated().contains { g.contains($0.element.group) && abs(e.v[$0.offset] - $0.element.def) > 1e-4 }
        case .crop: return !e.geo.isIdentity
        case .history: return false
        }
    }
}

// MARK: - Controles reutilizables

struct ChipRow: View {
    let items: [String]
    @Binding var selected: String
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(items, id: \.self) { c in
                    Button { selected = c } label: {
                        Text(c)
                            .font(.system(size: 12.5, weight: selected == c ? .regular : .light))
                            .padding(.horizontal, 12).frame(height: 26)
                            .background(selected == c ? Color(white: 0.95) : Color.clear, in: Capsule())
                            .foregroundStyle(selected == c ? Color.black : Color.soft)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
        }
        .frame(height: 38)
    }
}

/// Tira de ajustes al estilo VSCO: círculos con el valor; al tocar uno se abre su deslizador.
struct ParamStrip: View {
    @ObservedObject var model: EditorModel
    let items: [ParamItem]
    @State private var focus: Int?

    var body: some View {
        if let f = focus, let item = items.first(where: { $0.index == f }) {
            FocusSlider(model: model, item: item) { focus = nil }
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 16) {
                    ForEach(items) { item in
                        let v = model.edit[item.index]
                        let changed = abs(v - item.def.def) > 1e-4
                        Button { focus = item.index } label: {
                            VStack(spacing: 6) {
                                Circle()
                                    .stroke(changed ? Color.white : Color.white.opacity(0.25), lineWidth: changed ? 1.2 : 0.8)
                                    .frame(width: 46, height: 46)
                                    .overlay(Text(formatValue(v, item.def)).font(.system(size: 12, weight: .light)).monospacedDigit()
                                        .lineLimit(1).minimumScaleFactor(0.5).padding(.horizontal, 4))
                                Text(item.def.label)
                                    .font(.system(size: 10.5, weight: .light))
                                    .foregroundStyle(changed ? Color.white : Color.soft)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                                    .frame(width: 64)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)
            }
        }
    }
}

struct FocusSlider: View {
    @ObservedObject var model: EditorModel
    let item: ParamItem
    let close: () -> Void

    var body: some View {
        let b = Binding<Float>(get: { model.edit[item.index] }, set: { model.edit[item.index] = $0 })
        VStack(spacing: 10) {
            HStack {
                Text(item.def.label).font(.system(size: 13, weight: .light))
                Spacer()
                Text(formatValue(b.wrappedValue, item.def)).font(.system(size: 13, weight: .light)).monospacedDigit()
            }
            Slider(value: b, in: item.def.min...item.def.max) { editing in if !editing { model.commit() } }
                .tint(.white)
            HStack {
                Button { b.wrappedValue = item.def.def; model.commit() } label: {
                    Image(systemName: "arrow.counterclockwise").font(.system(size: 17, weight: .light))
                }
                Spacer()
                Button(action: close) { Image(systemName: "checkmark").font(.system(size: 19, weight: .light)) }
            }
            .foregroundStyle(.white)
        }
        .padding(.horizontal, 22)
        .padding(.top, 8)
    }
}

// MARK: - Filtros

struct FiltersPanel: View {
    @ObservedObject var model: EditorModel
    @ObservedObject var own = OwnLookStore.shared
    @State private var col = "Instant"
    @State private var showStrength = false
    @State private var askName = false
    @State private var newName = ""
    private let lib = FilterLibrary.shared

    private var collections: [String] {
        ["Mis looks"] + LookLibrary.collections.map { $0.title } + lib.collections
    }

    var body: some View {
        if showStrength, let fid = model.edit.filterId {
            VStack(spacing: 10) {
                HStack {
                    Text(LookLibrary.displayName(fid)).font(.system(size: 13, weight: .light))
                    Spacer()
                    Text(String(format: "%.0f", model.edit.strength * 100)).font(.system(size: 13, weight: .light)).monospacedDigit()
                }
                Slider(value: $model.edit.strength, in: 0...2) { editing in if !editing { model.commit() } }
                    .tint(.white)
                HStack {
                    Button { model.edit.strength = 1; model.commit() } label: { Image(systemName: "arrow.counterclockwise") }
                    Spacer()
                    Button { showStrength = false } label: { Image(systemName: "checkmark") }
                }
                .font(.system(size: 18, weight: .light))
                .foregroundStyle(.white)
            }
            .padding(.horizontal, 22).padding(.top, 8)
        } else {
            VStack(spacing: 4) {
                ChipRow(items: collections, selected: $col)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        if col == "Mis looks" {
                            tile(name: "Guardar", colors: ["#1c1c20", "#1c1c20"], selected: false, icon: "plus") {
                                newName = ""; askName = true
                            }
                            ForEach(own.looks) { l in
                                tile(name: l.name, colors: ["#3a3a40", "#8a8a90"], selected: false) { model.applyOwnLook(l) }
                                    .contextMenu {
                                        Button(role: .destructive) { own.remove(l.id) } label: { Label("Eliminar look", systemImage: "trash") }
                                    }
                            }
                        } else {
                            tile(name: "Ninguno", colors: ["#2a2a2e", "#55555c"], selected: model.edit.filterId == nil) {
                                model.edit.filterId = nil; model.commit()
                            }
                            ForEach(items, id: \.id) { f in
                                tile(name: f.name, colors: f.colors, selected: model.edit.filterId == f.id) {
                                    if model.edit.filterId == f.id { showStrength = true }
                                    else { model.edit.filterId = f.id; model.edit.strength = 1; model.commit() }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                }
            }
            .alert("Guardar look", isPresented: $askName) {
                TextField("Nombre", text: $newName)
                Button("Guardar") {
                    let n = newName.trimmingCharacters(in: .whitespaces)
                    own.add(name: n.isEmpty ? "Look \(own.looks.count + 1)" : n, edit: model.edit)
                }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Guarda todos los ajustes actuales; al aplicarlo se cargan en los deslizadores.")
            }
        }
    }

    private struct Item { let id: String; let name: String; let colors: [String] }

    private var items: [Item] {
        if let c = LookLibrary.collections.first(where: { $0.title == col }) {
            return (LookLibrary.all[c.key] ?? []).map { Item(id: LookLibrary.id(c.key, $0.name), name: $0.name, colors: $0.c) }
        }
        return lib.filters.filter { $0.col == col }.map { Item(id: $0.id, name: $0.name, colors: $0.c) }
    }

    private func tile(name: String, colors: [String], selected: Bool, icon: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(LinearGradient(colors: colors.map { Color(hex: $0) }, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 58, height: 58)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(selected ? Color.white : Color.clear, lineWidth: 1.5))
                    .overlay {
                        if selected { Image(systemName: "slider.horizontal.3").font(.system(size: 14, weight: .light)).foregroundStyle(.white) }
                        else if let icon { Image(systemName: icon).font(.system(size: 20, weight: .light)).foregroundStyle(.white) }
                    }
                Text(name).font(.system(size: 10.5, weight: selected ? .regular : .light)).lineLimit(1).frame(width: 62)
                    .foregroundStyle(selected ? Color.white : Color.soft)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Curvas (el editor va encima de la foto)

struct CurveChannelRow: View {
    @ObservedObject var model: EditorModel
    @Binding var ch: Int
    private let names = ["RGB", "Rojo", "Verde", "Azul"]
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 6) {
                ForEach(0..<4, id: \.self) { i in
                    Button { ch = i } label: {
                        Text(names[i])
                            .font(.system(size: 12.5, weight: ch == i ? .regular : .light))
                            .padding(.horizontal, 12).frame(height: 26)
                            .background(ch == i ? Color(white: 0.95) : Color.clear, in: Capsule())
                            .foregroundStyle(ch == i ? Color.black : Color.soft)
                    }
                    .buttonStyle(.plain)
                }
            }
            HStack(spacing: 28) {
                Button { model.edit.curves[ch] = CurveSet.identity; model.commit() } label: {
                    Label("Restablecer canal", systemImage: "arrow.counterclockwise")
                }
                Button { model.edit.curves = CurveSet(); model.commit() } label: {
                    Label("Todas", systemImage: "trash")
                }
            }
            .font(.system(size: 12, weight: .light))
            .foregroundStyle(Color.soft)
            Text("Toca para añadir un punto · arrástralo fuera para quitarlo")
                .font(.system(size: 10, weight: .light)).foregroundStyle(Color.dim)
        }
        .padding(.top, 4)
    }
}

struct CurvesOverlay: View {
    @ObservedObject var model: EditorModel
    let ch: Int
    @State private var drag: Int?
    private let colors: [Color] = [.white, Color(red: 1, green: 0.35, blue: 0.35), Color(red: 0.35, green: 0.9, blue: 0.4), Color(red: 0.4, green: 0.6, blue: 1)]

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height) * 0.86
            Canvas { ctx, size in
                let s = size.width
                ctx.fill(Path(CGRect(x: 0, y: 0, width: s, height: s)), with: .color(.black.opacity(0.35)))
                var grid = Path()
                for i in 1..<4 {
                    let t = s * CGFloat(i) / 4
                    grid.move(to: CGPoint(x: t, y: 0)); grid.addLine(to: CGPoint(x: t, y: s))
                    grid.move(to: CGPoint(x: 0, y: t)); grid.addLine(to: CGPoint(x: s, y: t))
                }
                ctx.stroke(grid, with: .color(.white.opacity(0.15)), lineWidth: 0.5)
                ctx.stroke(Path(CGRect(x: 0, y: 0, width: s, height: s)), with: .color(.white.opacity(0.35)), lineWidth: 0.5)
                let pts = model.edit.curves[ch]
                let f = CurveSet.evaluator(pts)
                var path = Path()
                for i in 0...96 {
                    let x = Float(i) / 96
                    let p = CGPoint(x: CGFloat(x) * s, y: (1 - CGFloat(min(1, max(0, f(x))))) * s)
                    if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
                }
                ctx.stroke(path, with: .color(colors[ch]), lineWidth: 1.5)
                for p in pts {
                    let c = CGPoint(x: CGFloat(p[0]) * s, y: (1 - CGFloat(p[1])) * s)
                    ctx.stroke(Path(ellipseIn: CGRect(x: c.x - 7, y: c.y - 7, width: 14, height: 14)), with: .color(colors[ch]), lineWidth: 1.5)
                }
            }
            .frame(width: side, height: side)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { v in move(v.location, side) }
                .onEnded { v in finish(v.location, side) })
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }

    private func move(_ loc: CGPoint, _ side: CGFloat) {
        let x = Float(min(1, max(0, loc.x / side))), y = Float(min(1, max(0, 1 - loc.y / side)))
        var pts = model.edit.curves[ch].sorted { $0[0] < $1[0] }
        if drag == nil {
            var best = -1, bd: Float = 0.08
            for (i, p) in pts.enumerated() {
                let d = ((p[0] - x) * (p[0] - x) + (p[1] - y) * (p[1] - y)).squareRoot()
                if d < bd { bd = d; best = i }
            }
            if best < 0 {
                pts.append([x, y]); pts.sort { $0[0] < $1[0] }
                best = pts.firstIndex { $0[0] == x && $0[1] == y } ?? 0
            }
            drag = best
        }
        guard let i = drag, i < pts.count else { return }
        if i == 0 || i == pts.count - 1 { pts[i][1] = y }
        else { pts[i] = [min(pts[i + 1][0] - 0.01, max(pts[i - 1][0] + 0.01, x)), y] }
        model.edit.curves[ch] = pts
    }

    private func finish(_ loc: CGPoint, _ side: CGFloat) {
        let out = loc.x < -side * 0.1 || loc.x > side * 1.1 || loc.y < -side * 0.1 || loc.y > side * 1.1
        var pts = model.edit.curves[ch]
        if out, let i = drag, i > 0, i < pts.count - 1 { pts.remove(at: i); model.edit.curves[ch] = pts }
        drag = nil
        model.commit()
    }
}

// MARK: - Recortar

struct CropPanel: View {
    @ObservedObject var model: EditorModel
    @State private var aspect = "orig"

    var body: some View {
        VStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Geometry.aspects) { a in
                        let on = model.edit.geo.aspect == a.id
                        Button {
                            model.edit.geo.aspect = a.id; model.edit.geo.resetCrop(); model.commit()
                        } label: {
                            Text(a.label)
                                .font(.system(size: 12.5, weight: on ? .regular : .light))
                                .padding(.horizontal, 12).frame(height: 26)
                                .background(on ? Color(white: 0.95) : Color.clear, in: Capsule())
                                .foregroundStyle(on ? Color.black : Color.soft)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
            }
            .frame(height: 34)
            HStack(spacing: 12) {
                Text("Enderezar").font(.system(size: 12, weight: .light)).foregroundStyle(Color.soft)
                Slider(value: Binding(get: { model.edit.geo.angle },
                                      set: { model.edit.geo.angle = ($0 * 10).rounded() / 10; model.edit.geo.resetCrop() }),
                       in: -45...45) { editing in if !editing { model.commit() } }
                    .tint(.white)
                Text(String(format: "%+.1f°", model.edit.geo.angle)).font(.system(size: 12, weight: .light)).monospacedDigit()
                    .frame(width: 48, alignment: .trailing)
            }
            .padding(.horizontal, 18)
            HStack(spacing: 34) {
                Button { model.edit.geo.quarter = (model.edit.geo.quarter + 1) % 4; model.edit.geo.resetCrop(); model.commit() } label: {
                    Image(systemName: "rotate.right")
                }
                Button { model.edit.geo.flip.toggle(); model.edit.geo.resetCrop(); model.commit() } label: {
                    Image(systemName: "arrow.left.and.right.righttriangle.left.righttriangle.right")
                }
                Button { model.edit.geo = Geometry(); model.commit() } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
            }
            .font(.system(size: 20, weight: .light))
            .foregroundStyle(.white)
        }
        .padding(.top, 4)
    }
}

/// Marco de recorte encima del encuadre completo: se mueve arrastrando dentro y se redimensiona desde las esquinas.
struct CropOverlay: View {
    @ObservedObject var model: EditorModel
    @State private var mode = 0              // 0 nada, 1 mover, 2 esquina
    @State private var start = (w: Float(0), h: Float(0), ox: Float(0), oy: Float(0))
    @State private var fixed = (x: Float(0), y: Float(0))
    @State private var sign = (x: Float(1), y: Float(1))

    var body: some View {
        GeometryReader { geo in
            let g = model.edit.geo
            let fr = g.frame(model.photoW, model.photoH)
            let fit = min(geo.size.width / CGFloat(fr.0), geo.size.height / CGFloat(fr.1))   // puntos por píxel de la foto
            let cx = geo.size.width / 2, cy = geo.size.height / 2
            let r = g.resolved(model.photoW, model.photoH, showAll: false)
            let rect = CGRect(x: cx + CGFloat(r.ox - r.w / 2) * fit, y: cy + CGFloat(r.oy - r.h / 2) * fit,
                              width: CGFloat(r.w) * fit, height: CGFloat(r.h) * fit)
            ZStack {
                Path { p in
                    p.addRect(CGRect(origin: .zero, size: geo.size))
                    p.addRect(rect)
                }
                .fill(Color.black.opacity(0.55), style: FillStyle(eoFill: true))
                Path { p in
                    for i in 1..<3 {
                        let x = rect.minX + rect.width * CGFloat(i) / 3, y = rect.minY + rect.height * CGFloat(i) / 3
                        p.move(to: CGPoint(x: x, y: rect.minY)); p.addLine(to: CGPoint(x: x, y: rect.maxY))
                        p.move(to: CGPoint(x: rect.minX, y: y)); p.addLine(to: CGPoint(x: rect.maxX, y: y))
                    }
                }
                .stroke(Color.white.opacity(0.35), lineWidth: 0.5)
                Rectangle().path(in: rect).stroke(Color.white, lineWidth: 1)
                ForEach(0..<4, id: \.self) { i in
                    let px = i % 2 == 0 ? rect.minX : rect.maxX, py = i < 2 ? rect.minY : rect.maxY
                    Path { p in
                        let dx: CGFloat = i % 2 == 0 ? 16 : -16, dy: CGFloat = i < 2 ? 16 : -16
                        p.move(to: CGPoint(x: px + dx, y: py)); p.addLine(to: CGPoint(x: px, y: py)); p.addLine(to: CGPoint(x: px, y: py + dy))
                    }
                    .stroke(Color.white, lineWidth: 3)
                }
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { v in changed(v, rect: rect, fit: Float(fit), r: r) }
                .onEnded { _ in mode = 0; model.commit() })
        }
    }

    private func changed(_ v: DragGesture.Value, rect: CGRect, fit: Float, r: (w: Float, h: Float, ox: Float, oy: Float)) {
        let W = model.photoW, H = model.photoH
        if mode == 0 {
            start = r
            let corners = [CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
                           CGPoint(x: rect.minX, y: rect.maxY), CGPoint(x: rect.maxX, y: rect.maxY)]
            var best = -1, bd: CGFloat = 36
            for (i, c) in corners.enumerated() {
                let d = hypot(c.x - v.startLocation.x, c.y - v.startLocation.y)
                if d < bd { bd = d; best = i }
            }
            if best >= 0 {
                mode = 2
                sign = (best % 2 == 0 ? -1 : 1, best < 2 ? -1 : 1)
                fixed = (r.ox - sign.x * r.w / 2, r.oy - sign.y * r.h / 2)   // esquina opuesta
            } else if rect.contains(v.startLocation) {
                mode = 1
            } else { mode = -1 }
        }
        var g = model.edit.geo
        let tx = Float(v.translation.width) / fit, ty = Float(v.translation.height) / fit
        if mode == 1 {
            // mover: la mayor fracción del desplazamiento que deja el recorte dentro de la foto
            var lo: Float = 0, hi: Float = 1
            if g.fits(W, H, cx: start.ox + tx, cy: start.oy + ty, a: start.w / 2, b: start.h / 2) { lo = 1 }
            else { for _ in 0..<14 { let m = (lo + hi) / 2; if g.fits(W, H, cx: start.ox + tx * m, cy: start.oy + ty * m, a: start.w / 2, b: start.h / 2) { lo = m } else { hi = m } } }
            g.w = start.w; g.h = start.h; g.ox = start.ox + tx * lo; g.oy = start.oy + ty * lo
        } else if mode == 2 {
            let qx = start.ox + sign.x * start.w / 2 + tx, qy = start.oy + sign.y * start.h / 2 + ty
            var w = max(64, (qx - fixed.x) * sign.x), h = max(64, (qy - fixed.y) * sign.y)
            if let ar = g.ratio(W, H) { if w / h > ar { w = h * ar } else { h = w / ar } }
            func place(_ k: Float) -> (Float, Float, Float, Float) {
                let ww = w * k, hh = h * k
                return (ww, hh, fixed.x + sign.x * ww / 2, fixed.y + sign.y * hh / 2)
            }
            var k: Float = 1
            var c = place(1)
            if !g.fits(W, H, cx: c.2, cy: c.3, a: c.0 / 2, b: c.1 / 2) {
                var lo: Float = 0.02, hi: Float = 1
                for _ in 0..<16 { let m = (lo + hi) / 2; let t = place(m); if g.fits(W, H, cx: t.2, cy: t.3, a: t.0 / 2, b: t.1 / 2) { lo = m } else { hi = m } }
                k = lo; c = place(k)
            }
            g.w = c.0; g.h = c.1; g.ox = c.2; g.oy = c.3
        } else { return }
        model.edit.geo = g
    }
}

// MARK: - Historial

struct HistoryPanel: View {
    @ObservedObject var model: EditorModel

    private struct Row: Identifiable {
        let id: String
        let title: String
        let value: String
        let reset: () -> Void
    }

    private var rows: [Row] {
        var out: [Row] = []
        let e = model.edit
        if let f = e.filterId {
            let name = LookLibrary.displayName(f)
            out.append(Row(id: "filter", title: "Filtro · \(name)", value: String(format: "%.0f", e.strength * 100)) {
                model.edit.filterId = nil; model.commit()
            })
        }
        for (i, d) in ParamTable.defs.enumerated() where abs(e.v[i] - d.def) > 1e-4 {
            out.append(Row(id: d.id, title: "\(d.group) · \(d.label)", value: formatValue(e.v[i], d)) {
                model.edit[i] = d.def; model.commit()
            })
        }
        if !e.curves.isIdentity {
            out.append(Row(id: "curves", title: "Curvas", value: "") { model.edit.curves = CurveSet(); model.commit() })
        }
        if !e.geo.isIdentity {
            var parts: [String] = []
            if e.geo.angle != 0 { parts.append(String(format: "%+.1f°", e.geo.angle)) }
            if e.geo.quarter % 4 != 0 { parts.append("\(e.geo.quarter * 90)°") }
            if e.geo.flip { parts.append("espejo") }
            if e.geo.w > 0 || e.geo.aspect != "orig" { parts.append(Geometry.aspects.first { $0.id == e.geo.aspect }?.label ?? "") }
            out.append(Row(id: "geo", title: "Recorte", value: parts.joined(separator: " · ")) { model.edit.geo = Geometry(); model.commit() })
        }
        return out
    }

    var body: some View {
        let r = rows
        if r.isEmpty {
            Text("Sin ajustes aplicados").font(.system(size: 13, weight: .light)).foregroundStyle(Color.dim)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(r) { row in
                        HStack {
                            Text(row.title).font(.system(size: 13, weight: .light))
                            Spacer()
                            Text(row.value).font(.system(size: 13, weight: .light)).monospacedDigit().foregroundStyle(Color.soft)
                            Button(action: row.reset) {
                                Image(systemName: "xmark").font(.system(size: 12, weight: .light)).foregroundStyle(Color.dim)
                                    .frame(width: 32, height: 32)
                            }
                        }
                        .padding(.horizontal, 18)
                        Divider().overlay(Color.white.opacity(0.06)).padding(.horizontal, 18)
                    }
                }
            }
        }
    }
}
