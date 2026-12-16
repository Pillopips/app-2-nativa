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
}

enum PanelTab: String, CaseIterable, Identifiable {
    case filters = "Filtros"
    case adjust = "Ajustes"
    case effects = "Efectos"
    case grain = "Grano"
    case curves = "Curvas"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .filters: return "camera.filters"
        case .adjust: return "slider.horizontal.3"
        case .effects: return "sparkles"
        case .grain: return "circle.dotted"
        case .curves: return "chart.line.uptrend.xyaxis"
        }
    }
}

struct ContentView: View {
    @StateObject private var model = EditorModel()
    @State private var pick: PhotosPickerItem?
    @State private var tab: PanelTab = .filters
    @StateObject private var updates = UpdateChecker()
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 6) {
            header
            if let v = updates.newVersion {
                HStack {
                    Text("Hay una versión nueva: v\(v)").font(.caption)
                    Spacer()
                    Button("Descargar") { if let u = updates.downloadURL { openURL(u) } }
                        .font(.caption.weight(.semibold))
                }
                .padding(.horizontal, 14).padding(.vertical, 6)
                .background(Color.yellow.opacity(0.18))
            }
            MetalCanvas(image: model.preview, tick: model.previewTick)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay { if model.busy { ProgressView().tint(.white) } }
            Text(model.info)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
            if model.hasPhoto {
                Group {
                    switch tab {
                    case .filters: FiltersPanel(model: model)
                    case .adjust: AdjustPanel(model: model)
                    case .effects: EffectsPanel(model: model)
                    case .grain: GrainPanel(model: model)
                    case .curves: CurvesPanel(model: model)
                    }
                }
                .frame(height: 210)
                toolbar
            }
        }
        .padding(.bottom, 4)
        .background(Color(red: 0.06, green: 0.06, blue: 0.07).ignoresSafeArea())
        .preferredColorScheme(.dark)
        .task { await updates.check() }
        .onChange(of: pick) { item in
            guard let item else { return }
            Task { await model.load(item) }
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            Text("Editor 2 · v\(AppInfo.version)").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            Spacer()
            if model.hasPhoto {
                Button { model.undo() } label: { Image(systemName: "arrow.uturn.backward") }
                    .disabled(!model.canUndo)
                Button { model.redo() } label: { Image(systemName: "arrow.uturn.forward") }
                    .disabled(!model.canRedo)
                Image(systemName: "eye")
                    .foregroundStyle(model.comparing ? Color.yellow : Color.white)
                    .onLongPressGesture(minimumDuration: 0, maximumDistance: 200, pressing: { model.comparing = $0 }, perform: {})
                Button { model.resetAll() } label: { Image(systemName: "arrow.counterclockwise") }
            }
            PhotosPicker(selection: $pick, matching: .images, photoLibrary: .shared()) {
                Image(systemName: "photo.badge.plus")
            }
            Menu {
                Button("Guardar SDR (JPEG)") { Task { await model.export(hdr: false) } }
                Button("Guardar HDR (HEIC)") { Task { await model.export(hdr: true) } }
            } label: {
                Image(systemName: "square.and.arrow.up")
            }
            .disabled(!model.hasPhoto || model.busy)
        }
        .font(.title3)
        .foregroundStyle(.white)
        .padding(.horizontal, 14)
        .padding(.top, 4)
    }

    private var toolbar: some View {
        HStack {
            ForEach(PanelTab.allCases) { t in
                Button { tab = t } label: {
                    VStack(spacing: 2) {
                        Image(systemName: t.icon).font(.title3)
                        Text(t.rawValue).font(.system(size: 10))
                    }
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(tab == t ? Color.white : Color.white.opacity(0.45))
                }
            }
        }
        .padding(.top, 2)
    }
}

// MARK: - Controles reutilizables

struct Chip: View {
    let title: String
    let selected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(selected ? Color.white : Color.white.opacity(0.12), in: Capsule())
                .foregroundStyle(selected ? Color.black : Color.white)
        }
        .buttonStyle(.plain)
    }
}

struct SliderRows: View {
    @ObservedObject var model: EditorModel
    let items: [ParamItem]
    var body: some View {
        VStack(spacing: 2) {
            ForEach(items) { item in
                let b = Binding<Float>(get: { model.edit[item.index] }, set: { model.edit[item.index] = $0 })
                HStack {
                    Text(item.def.label).font(.caption).frame(width: 112, alignment: .leading)
                        .onTapGesture(count: 2) { b.wrappedValue = item.def.def; model.commit() }
                    Slider(value: b, in: item.def.min...item.def.max) { editing in
                        if !editing { model.commit() }
                    }
                    Text(String(format: "%.2f", b.wrappedValue)).font(.caption.monospacedDigit()).frame(width: 44, alignment: .trailing)
                }
            }
        }
        .padding(.horizontal, 12)
    }
}

// MARK: - Paneles

struct FiltersPanel: View {
    @ObservedObject var model: EditorModel
    @State private var col = "Instant"
    private let lib = FilterLibrary.shared

    var body: some View {
        VStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(lib.collections, id: \.self) { c in Chip(title: c, selected: col == c) { col = c } }
                }
                .padding(.horizontal, 12)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    tile(name: "Sin filtro", colors: ["#333", "#999"], selected: model.edit.filterId == nil) {
                        model.edit.filterId = nil; model.commit()
                    }
                    ForEach(lib.filters.filter { $0.col == col }) { f in
                        tile(name: f.name, colors: f.c, selected: model.edit.filterId == f.id) {
                            model.edit.filterId = f.id; model.commit()
                        }
                    }
                }
                .padding(.horizontal, 12)
            }
            if model.edit.filterId != nil {
                HStack {
                    Text("Intensidad").font(.caption).frame(width: 80, alignment: .leading)
                    Slider(value: $model.edit.strength, in: 0...2) { editing in if !editing { model.commit() } }
                    Text(String(format: "%.0f%%", model.edit.strength * 100))
                        .font(.caption.monospacedDigit()).frame(width: 44, alignment: .trailing)
                }
                .padding(.horizontal, 12)
            }
            Spacer(minLength: 0)
        }
    }

    private func tile(name: String, colors: [String], selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(colors: colors.map { Color(hex: $0) }, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 64, height: 64)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(selected ? Color.white : Color.clear, lineWidth: 2))
                Text(name).font(.caption2).lineLimit(1).frame(width: 64)
            }
        }
        .buttonStyle(.plain)
    }
}

struct AdjustPanel: View {
    @ObservedObject var model: EditorModel
    @State private var group = "Luz"
    private let groups = ["Luz", "Detalle", "Color", "Look", "Tono dividido", "HSL"]
    private let hidden: Set<String> = ["skin", "skinRange"]

    var body: some View {
        VStack(spacing: 6) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(groups, id: \.self) { g in Chip(title: g, selected: group == g) { group = g } }
                }
                .padding(.horizontal, 12)
            }
            ScrollView {
                SliderRows(model: model, items: ParamTable.group(group).filter { !hidden.contains($0.def.id) })
            }
        }
    }
}

struct EffectsPanel: View {
    @ObservedObject var model: EditorModel
    // fugas de luz y polvo llegan en otra versión
    private var items: [ParamItem] {
        ParamTable.group("Efectos").filter { !$0.def.id.hasPrefix("leak") && !$0.def.id.hasPrefix("dust") }
    }
    var body: some View {
        ScrollView { SliderRows(model: model, items: items) }
    }
}

struct GrainPanel: View {
    @ObservedObject var model: EditorModel
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                SliderRows(model: model, items: ParamTable.group("Grano"))
                Text("Avanzado").font(.caption.weight(.semibold)).foregroundStyle(.secondary).padding(.horizontal, 12).padding(.top, 6)
                SliderRows(model: model, items: ParamTable.group("Grano avanzado"))
            }
        }
    }
}

struct CurvesPanel: View {
    @ObservedObject var model: EditorModel
    @State private var ch = 0
    @State private var drag: Int?
    private let names = ["RGB", "R", "G", "B"]
    private let colors: [Color] = [.white, .red, .green, .blue]

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                ForEach(0..<4, id: \.self) { i in Chip(title: names[i], selected: ch == i) { ch = i } }
                Spacer()
                Button("Restablecer") { model.edit.curves[ch] = CurveSet.identity; model.commit() }
                    .font(.caption)
            }
            .padding(.horizontal, 12)
            GeometryReader { geo in
                let side = min(geo.size.width, geo.size.height)
                ZStack { plot(side) }
                    .frame(width: side, height: side)
                    .contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 0)
                        .onChanged { v in move(v.location, side) }
                        .onEnded { v in finish(v.location, side) })
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func plot(_ side: CGFloat) -> some View {
        Canvas { ctx, size in
            let s = size.width
            var grid = Path()
            for i in 1..<4 {
                let t = s * CGFloat(i) / 4
                grid.move(to: CGPoint(x: t, y: 0)); grid.addLine(to: CGPoint(x: t, y: s))
                grid.move(to: CGPoint(x: 0, y: t)); grid.addLine(to: CGPoint(x: s, y: t))
            }
            ctx.stroke(grid, with: .color(.white.opacity(0.12)), lineWidth: 1)
            ctx.stroke(Path(CGRect(x: 0, y: 0, width: s, height: s)), with: .color(.white.opacity(0.3)), lineWidth: 1)
            let pts = model.edit.curves[ch]
            let f = CurveSet.evaluator(pts)
            var path = Path()
            for i in 0...64 {
                let x = Float(i) / 64
                let p = CGPoint(x: CGFloat(x) * s, y: (1 - CGFloat(min(1, max(0, f(x))))) * s)
                if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
            }
            ctx.stroke(path, with: .color(colors[ch]), lineWidth: 2)
            for p in pts {
                let c = CGPoint(x: CGFloat(p[0]) * s, y: (1 - CGFloat(p[1])) * s)
                ctx.fill(Path(ellipseIn: CGRect(x: c.x - 6, y: c.y - 6, width: 12, height: 12)), with: .color(colors[ch]))
            }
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
        // arrastrar un punto interior fuera del cuadro lo elimina
        let out = loc.x < -side * 0.12 || loc.x > side * 1.12 || loc.y < -side * 0.12 || loc.y > side * 1.12
        var pts = model.edit.curves[ch]
        if out, let i = drag, i > 0, i < pts.count - 1 { pts.remove(at: i); model.edit.curves[ch] = pts }
        drag = nil
        model.commit()
    }
}
