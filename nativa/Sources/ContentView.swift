import PhotosUI
import SwiftUI

/// Formato del valor de un ajuste, como en el editor web: ±100 para los de -1…1, grados para los tonos.
func formatValue(_ v: Float, _ d: ParamDef) -> String {
    if d.step >= 1 { return String(format: "%.0f", v) }
    if d.max - d.min > 2.5 {
        let t = String(format: "%.2f", abs(v))
        return v < -0.005 ? "−" + t : (d.min < 0 && v > 0.005 ? "+" + t : t)
    }
    let x = Int((v * 100).rounded())
    return d.min < 0 && x > 0 ? "+\(x)" : (x < 0 ? "−\(-x)" : "\(x)")
}

/// Funciones guardadas «en el baúl» hasta el final: el código sigue aquí, pero no se enseñan ni se aplican.
enum Features {
    static let layers = false        // Capas y Pincel
}

enum PanelTab: String, CaseIterable, Identifiable {
    case filters, adjust, fx, dream, layers, crop, hist
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .filters: return "i-filters"
        case .adjust: return "i-adjust"
        case .fx: return "i-fx"
        case .dream: return "i-dream"
        case .layers: return "i-layers"
        case .crop: return "i-crop"
        case .hist: return "i-hist"
        }
    }
}

/// Herramienta abierta («modo foco»): la foto crece y abajo quedan solo sus deslizadores con ✕ · nombre · ✓.
struct Focus {
    enum Special { case none, strength, hsl, split, frameStyle, frameColor, curves, layer, brush }
    var title: String
    var items: [ToolItem]
    var options: OptionRow? = nil
    var seed: String? = nil
    var special: Special = .none
    var siblings: [ToolItem] = []      // para el menú del nombre (herramientas del mismo grupo)
    var layerId: UUID? = nil           // capa abierta (special == .layer)
}

/// Raíz: galería o editor.
struct ContentView: View {
    @StateObject private var model = EditorModel()
    @ObservedObject private var updates = UpdateChecker.shared
    @ObservedObject private var mejoras = ContentUpdater.shared
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 0) {
            if let v = updates.newVersion {
                HStack {
                    Text("Hay una versión nueva: v\(v)").font(.system(size: 12))
                    Spacer()
                    Button("Descargar") { if let u = updates.downloadURL { openURL(u) } }
                        .font(.system(size: 12, weight: .semibold))
                    Button { updates.newVersion = nil } label: { Icon("i-x", size: 14, lw: 2) }
                        .padding(.leading, 8)
                }
                .foregroundStyle(Color.txt)
                .padding(.horizontal, 16).padding(.vertical, 7)
                .background(Color.raise)
            }
            if mejoras.ready && !mejoras.dismissed {
                HStack {
                    Text("Mejoras descargadas: cierra y abre la app para aplicarlas").font(.system(size: 12))
                    Spacer()
                    Button { mejoras.dismissed = true } label: { Icon("i-x", size: 14, lw: 2) }
                        .padding(.leading, 8)
                }
                .foregroundStyle(Color.txt)
                .padding(.horizontal, 16).padding(.vertical, 7)
                .background(Color.raise)
            }
            if model.openItem != nil {
                EditorScreen(model: model)
            } else {
                GalleryView(model: model)
            }
        }
        .background(Color.bg.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .task { await mejoras.check() }     // busca mejoras en silencio al abrir
    }
}

// MARK: - Editor

/// Posición de cada sección en una tira continua, para encender el chip de la sección que está a la vista.
struct SectionPosKey: PreferenceKey {
    static var defaultValue: [String: CGFloat] = [:]
    static func reduce(value: inout [String: CGFloat], nextValue: () -> [String: CGFloat]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

struct EditorScreen: View {
    @ObservedObject var model: EditorModel
    @ObservedObject private var own = OwnLookStore.shared
    @State private var tab: PanelTab = .filters
    @State private var adjustGroup = "Luz"
    @State private var fxGroup = "Efectos"
    @State private var dreamGroup = "Looks"
    @State private var layersGroup = "Capas"
    @State private var filterCat = "all"
    @State private var focus: Focus?
    @State private var focusMark = 0
    @State private var focusIdx = 0           // dentro del foco: banda del HSL o zona del tono dividido
    @State private var askLook = false
    @State private var lookName = ""
    @State private var askExport = false
    @State private var scrollTarget: String?  // chip pulsado: la tira salta a esa sección
    @State private var chipLock = Date.distantPast   // mientras salta, el chip pulsado no cambia
    @State private var canvasReset = 0
    @State private var showExportOpts = false                // vuelve la foto a «ajustar» (al cambiar el recorte)

    private let adjustSections = ["Luz", "Color", "Detalle", "Look", "Tono dividido", "Curvas", "Grano"]   // como la web (HSL va dentro de Color)
    private let fxSections = ["Efectos", "Marco"]

    var body: some View {
        VStack(spacing: 0) {
            if focus == nil { topBar }
            ZStack {
                // gestos como en la web: pellizco = ampliar y mover, doble toque = ajustar / ampliar, mantener = original
                MetalCanvas(image: model.preview, tick: model.previewTick, interactive: !(tab == .crop && focus == nil),
                            resetToken: canvasReset, onCompare: { on in model.comparing = on },
                            paintMode: model.brushOn,
                            onPaint: { phase, n in
                                switch phase {
                                case 0: model.brushBegin(n)
                                case 1: model.brushMove(n)
                                case 2: model.brushEnd()
                                default: model.brushCancel()
                                }
                            })
                if tab == .crop && focus == nil && !model.comparing { CropOverlay(model: model) }
                if model.busy { ProgressView().tint(.white) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if !model.info.isEmpty && focus == nil {
                Text(model.info)
                    .font(.system(size: 10.5))
                    .foregroundStyle(Color.dim)
                    .lineLimit(1)
                    .padding(.vertical, 3)
            }
            if let f = focus {
                FocusPanel(model: model, focus: f, idx: $focusIdx,
                           cancel: { model.revert(to: focusMark); focus = nil },
                           done: { model.commit(); focus = nil },
                           switchTo: { it in focusMark = model.focusMark(); focus?.items = [it]; focus?.title = it.label })
            } else {
                chipRow.frame(height: 32)
                strip.frame(height: stripHeight)
                rail
            }
        }
        .background(Color.bg.ignoresSafeArea())
        .onChange(of: tab) { t in model.cropMode = (t == .crop); model.brushOn = brushActive }
        .onChange(of: layersGroup) { _ in model.brushOn = brushActive }
        .onChange(of: focus?.title) { _ in model.brushOn = brushActive }
        .onAppear { model.brushOn = brushActive }
        .alert("Guardar look", isPresented: $askLook) {
            TextField("Nombre", text: $lookName)
            Button("Guardar") { model.saveLook(lookName) }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Guarda todos los ajustes de esta foto; al aplicarlo se cargan en los deslizadores.")
        }
        .confirmationDialog("Guardar en Fotos", isPresented: $askExport, titleVisibility: .visible) {
            if model.hdrCapable {
                Button(model.hdrView ? "HDR (HEIC) · recomendado" : "HDR (HEIC)") { Task { await model.export(hdr: true) } }
            }
            let sdr = model.exportPNG ? "SDR (PNG)" : "SDR (JPEG)"
            Button(model.hdrView ? sdr : "\(sdr) · recomendado") { Task { await model.export(hdr: false) } }
            Button("Opciones de exportación…") { showExportOpts = true }
        }
        .sheet(isPresented: $showExportOpts) { ExportOptionsSheet(model: model) }
    }

    /// El pincel pinta cuando su tira está a la vista (o uno de sus ajustes abierto).
    private var brushActive: Bool {
        tab == .layers && layersGroup == "Pincel" && (focus == nil || focus?.special == .brush)
    }

    private var stripHeight: CGFloat {
        switch tab {
        case .hist: return 260
        case .layers: return 92
        case .crop: return 140
        case .filters, .dream: return 100
        default: return 92
        }
    }

    // MARK: barra superior (← nombre · deshacer · rehacer · HDR · exportar · más)

    private var topBar: some View {
        HStack(spacing: 0) {
            Button { model.close() } label: { Icon("i-back", size: 28, lw: 1.5).frame(width: 44, height: 44) }
            Text(model.photoName)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.soft)
                .lineLimit(1)
                .padding(.leading, 2)
            Spacer(minLength: 4)
            Button { model.undo() } label: { Icon("i-undo", lw: 1.5).frame(width: 44, height: 44) }
                .disabled(!model.canUndo).opacity(model.canUndo ? 1 : 0.35)
            Button { model.redo() } label: { Icon("i-redo", lw: 1.5).frame(width: 44, height: 44) }
                .disabled(!model.canRedo).opacity(model.canRedo ? 1 : 0.35)
            if model.hdrCapable {
                Button { model.hdrView.toggle() } label: {
                    Text("HDR")
                        .font(.system(size: 10.5, weight: .bold))
                        .padding(.horizontal, 6).frame(height: 20)
                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(model.hdrView ? Color.txt : Color.dim, lineWidth: 1.2))
                        .foregroundStyle(model.hdrView ? Color.txt : Color.dim)
                        .frame(width: 44, height: 44)
                }
            }
            Button { askExport = true } label: { Icon("i-export", lw: 1.5).frame(width: 44, height: 44) }
                .disabled(model.busy)
            Menu {
                Button { lookName = ""; askLook = true } label: { Label("Guardar look", systemImage: "bookmark") }
                Button { showExportOpts = true } label: { Label("Opciones de exportación", systemImage: "square.and.arrow.up") }
                Button(role: .destructive) { model.resetAll() } label: { Label("Restablecer todo", systemImage: "arrow.counterclockwise") }
            } label: { Icon("i-more", lw: 1.5).frame(width: 44, height: 44) }
        }
        .foregroundStyle(Color.soft)
        .padding(.horizontal, 4)
        .frame(height: 44)
    }

    // MARK: barra de navegación (solo iconos)

    private var rail: some View {
        HStack(spacing: 0) {
            ForEach(PanelTab.allCases.filter { $0 != .layers || Features.layers }) { t in
                Button { tab = t } label: {
                    Icon(t.icon, size: 26, lw: 1.5)
                        .foregroundStyle(tab == t ? Color.white : Color.railOff)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .overlay(alignment: .top) {
                            if dot(t) {
                                Circle().fill(Color.white).frame(width: 6, height: 6)
                                    .overlay(Circle().stroke(Color.bg, lineWidth: 2))
                                    .offset(x: 16, y: 9)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .frame(height: 48)
    }

    /// ¿Alguno de estos ajustes está tocado? (`manual`: solo tus ajustes, sin lo que aporta el look).
    private func changed(_ ids: [String], manual: Bool = false) -> Bool {
        ids.contains { id in
            guard let i = ParamTable.index[id] else { return false }
            let v = manual ? model.edit[i] : model.shown(i)
            return abs(v - ParamTable.defs[i].def) > 1e-4
        }
    }

    private var adjustIds: [String] {
        UIData.adjust.flatMap { $0.items.map { $0.id } } + ParamTable.defs.map { $0.id }.filter { $0.hasPrefix("hsl") } + grainIds
    }

    private func dot(_ t: PanelTab) -> Bool {
        let e = model.edit
        let dreamLook = e.filterId?.hasPrefix("look:dream:") ?? false
        switch t {
        case .filters: return e.filterId != nil && !dreamLook
        case .adjust: return changed(adjustIds, manual: true) || !e.curves.isIdentity
        case .fx: return changed(UIData.fx.flatMap { $0.items.map { $0.id } } + ["frStyle", "leakType"], manual: true)
        case .dream: return changed(ParamTable.group("Dream").map { $0.def.id }, manual: true) || dreamLook
        case .crop: return !e.geo.isIdentity
        case .layers: return !e.layers.isEmpty
        case .hist: return false
        }
    }

    // MARK: fila de chips + acción

    private var chipRow: some View {
        HStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) { chips }
                    .padding(.leading, 14).padding(.trailing, 12)
            }
            action
        }
    }

    @ViewBuilder private var chips: some View {
        switch tab {
        case .filters:
            ForEach(filterCats, id: \.0) { c in WebChip(title: c.1, on: filterCat == c.0) { filterCat = c.0 } }
        case .adjust:
            ForEach(adjustSections, id: \.self) { g in
                WebChip(title: g, on: adjustGroup == g) { adjustGroup = g; chipLock = Date().addingTimeInterval(0.8); scrollTarget = g }
            }
        case .fx:
            ForEach(fxSections, id: \.self) { g in
                WebChip(title: g, on: fxGroup == g) { fxGroup = g; chipLock = Date().addingTimeInterval(0.8); scrollTarget = g }
            }
        case .dream:
            ForEach(["Looks"] + UIData.dream.map(\.name), id: \.self) { g in
                WebChip(title: g, on: dreamGroup == g) { dreamGroup = g; chipLock = Date().addingTimeInterval(0.8); scrollTarget = g }
            }
        case .layers:
            ForEach(["Capas", "Pincel"], id: \.self) { g in WebChip(title: g, on: layersGroup == g) { layersGroup = g } }
        case .crop:
            WebChip(title: "Recortar", on: true) {}
        case .hist:
            WebChip(title: "Historial", on: true) {}
        }
    }

    @ViewBuilder private var action: some View {
        if tab == .filters || tab == .hist || tab == .dream {
            ActionPill(icon: "i-bookmark", title: "Guardar look") { lookName = ""; askLook = true }.padding(.trailing, 12)
        } else if tab == .crop {
            ActionPill(icon: "i-reset", title: "Restablecer") { model.edit.geo = Geometry(); model.commit() }.padding(.trailing, 12)
        } else if tab == .layers && layersGroup == "Pincel" {
            ActionPill(icon: "i-clear", title: "Borrar trazos") { model.clearMask() }.padding(.trailing, 12)
        } else if tab == .layers && !model.edit.layers.isEmpty {
            ActionPill(icon: "i-clear", title: "Quitar todas") { model.edit.layers = []; model.commit() }.padding(.trailing, 12)
        } else if tab == .adjust {
            ActionPill(icon: "i-reset", title: "Restablecer") {
                model.edit.curves = CurveSet()
                model.reset(adjustIds)
            }.padding(.trailing, 12)
        }
    }

    private var filterCats: [(String, String)] {
        var c = [("all", "Todos"), ("real", "Copias"), ("vsco", "VSCO"), ("film", "Película"), ("trend", "Tendencia"), ("look", "Looks")]
        if !own.looks.isEmpty { c.append(("mine", "Míos")) }
        return c
    }

    private var grainIds: [String] { ParamTable.group("Grano").map { $0.def.id } + ParamTable.group("Grano avanzado").map { $0.def.id } }

    // MARK: tiras

    @ViewBuilder private var strip: some View {
        switch tab {
        case .filters: FilterStrip(model: model, cat: filterCat) { title in open(Focus(title: title, items: [], special: .strength)) }
        case .adjust: adjustStrip
        case .fx: fxStrip
        case .dream: dreamStrip
        case .layers:
            if layersGroup == "Pincel" {
                BrushStrip(model: model) { name in open(Focus(title: name, items: [], special: .brush)) }
            } else {
                LayersStrip(model: model) { id in
                    let name = model.edit.layers.first { $0.id == id }?.name ?? "Capa"
                    open(Focus(title: name, items: [], special: .layer, layerId: id))
                }
            }
        case .crop: CropPanel(model: model)
        case .hist: HistoryPanel(model: model)
        }
    }

    private func open(_ f: Focus, at i: Int = 0) {
        focusMark = model.focusMark()
        focusIdx = i
        focus = f
    }

    private func knob(_ it: ToolItem, siblings: [ToolItem]) -> some View {
        let def = it.def
        let v = model.shown(it.index)
        let mod = def.map { abs(v - $0.def) > 1e-4 } ?? false
        return ToolKnob(icon: UIData.icon(it.id, it.label), label: it.label, modified: mod, value: def.map { formatValue(v, $0) }) {
            open(Focus(title: it.label, items: [it], siblings: siblings))
        }
    }

    /// Piezas de un grupo de Ajustes: las parejas de la web (Balance de blancos, Tono de piel) van juntas en una sola pieza.
    private struct Piece: Identifiable { let id: String; let name: String; let icon: String; let items: [ToolItem] }
    private func adjustPieces(_ g: ToolGroup) -> [Piece] {
        let pairs: [(String, String, String, String)] = [("temp", "tint", "Balance de blancos", "t-temp"), ("skin", "skinRange", "Tono de piel", "t-skin")]
        var out: [Piece] = []
        var used = Set<String>()
        for it in g.items where !used.contains(it.id) {
            if let p = pairs.first(where: { $0.0 == it.id }), let b = g.items.first(where: { $0.id == p.1 }) {
                out.append(Piece(id: it.id, name: p.2, icon: p.3, items: [it, b])); used.insert(b.id)
            } else {
                out.append(Piece(id: it.id, name: it.label, icon: UIData.icon(it.id, it.label), items: [it]))
            }
            used.insert(it.id)
        }
        return out
    }

    private func pieceKnob(_ g: ToolGroup) -> some View {
        ToolKnob(icon: g.icon, label: g.name, modified: changed(g.items.map { $0.id } + [g.options?.id].compactMap { $0 })) {
            open(Focus(title: g.name, items: g.items, options: g.options, seed: g.seed))
        }
    }

    private func items(_ group: String) -> [ToolItem] {
        ParamTable.group(group).map { ToolItem(id: $0.def.id, label: $0.def.label) }
    }

    /// Separador entre secciones de una tira continua; informa de su posición para encender su chip.
    private func sectionHeader(_ name: String, onShow: @escaping () -> Void = {}) -> some View {
        VerticalHeader(text: name)
            .padding(.leading, 6)
            .id(name)
            .background(GeometryReader { g in
                Color.clear.preference(key: SectionPosKey.self, value: [name: g.frame(in: .named("strip")).minX])
            })
    }

    /// Tira continua con anclas: se desliza hasta el final y los chips saltan a cada sección.
    private func continuous<C: View>(onSection: @escaping (String) -> Void, @ViewBuilder _ c: () -> C) -> some View {
        let content = c()
        return ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .center, spacing: 8) { content }
                    .padding(.leading, 8).padding(.trailing, 18)
                    .frame(maxHeight: .infinity)
            }
            .coordinateSpace(name: "strip")
            .onPreferenceChange(SectionPosKey.self) { pos in
                // la sección encendida es la última cuyo comienzo ya ha pasado el primer tercio de la pantalla
                let visible = pos.filter { $0.value < 130 }
                if let cur = visible.max(by: { $0.value < $1.value })?.key { onSection(cur) }
                else if let first = pos.min(by: { $0.value < $1.value })?.key { onSection(first) }
            }
            .onChange(of: scrollTarget) { t in
                guard let t else { return }
                withAnimation(.easeOut(duration: 0.25)) { proxy.scrollTo(t, anchor: .leading) }
                scrollTarget = nil
            }
        }
    }

    private var adjustStrip: some View {
        continuous(onSection: { g in if adjustGroup != g && Date() > chipLock { adjustGroup = g } }) {
            ForEach(UIData.adjust) { g in
                sectionHeader(g.name)
                if g.name == "Tono dividido" {
                    // una sola pieza (como el «Tono» de VSCO y la web): zona, tono, intensidad y una fila de colores
                    ToolKnob(icon: "t-split", label: "Tono dividido", modified: changed(g.items.map { $0.id })) {
                        open(Focus(title: "Tono dividido", items: [], special: .split))
                    }
                } else {
                    ForEach(adjustPieces(g)) { pc in
                        if pc.items.count == 2 {
                            // parejas de la web: una sola pieza con dos deslizadores
                            ToolKnob(icon: pc.icon, label: pc.name, modified: changed(pc.items.map { $0.id })) {
                                open(Focus(title: pc.name, items: pc.items))
                            }
                        } else if let it = pc.items.first {
                            knob(it, siblings: g.items)
                        }
                    }
                }
                if g.name == "Color" {
                    // HSL: en la tira es una sola pieza junto a Color (como en la web y en VSCO)
                    ToolKnob(icon: "t-hsl", label: "HSL", modified: changed(ParamTable.defs.map { $0.id }.filter { $0.hasPrefix("hsl") })) {
                        open(Focus(title: "HSL", items: [], special: .hsl))
                    }
                }
            }
            sectionHeader("Curvas")
            ToolKnob(icon: "i-curves", label: "Curvas", modified: !model.edit.curves.isIdentity) {
                open(Focus(title: "Curvas", items: [], special: .curves))
            }
            sectionHeader("Grano")
            ForEach(items("Grano")) { it in knob(it, siblings: items("Grano")) }
            ForEach(UIData.grainTypes) { gt in
                Button { model.applyGrainType(gt) } label: {
                    Text(gt.name)
                        .font(.system(size: 11.5, weight: .semibold))
                        .lineLimit(2).multilineTextAlignment(.leading)
                        .padding(.horizontal, 9).frame(width: 112, height: 56, alignment: .leading)
                        .background(Color.raise, in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(Color.soft)
                }
                .buttonStyle(.plain)
            }
            ForEach(items("Grano avanzado")) { it in knob(it, siblings: items("Grano avanzado")) }
        }
    }

    private var fxStrip: some View {
        continuous(onSection: { g in if fxGroup != g && Date() > chipLock { fxGroup = g } }) {
            sectionHeader("Efectos")
            ForEach(UIData.fx) { g in pieceKnob(g) }
            sectionHeader("Marco")
            ToolKnob(icon: "i-frame", label: "Estilo", modified: changed(["frStyle", "frThick", "frFit"])) {
                open(Focus(title: "Estilo", items: [ToolItem(id: "frThick", label: "Grosor")], special: .frameStyle))
            }
            ToolKnob(icon: "t-hue", label: "Color", modified: changed(["frHue", "frSat", "frLum"])) {
                open(Focus(title: "Color", items: [ToolItem(id: "frHue", label: "Tono"), ToolItem(id: "frSat", label: "Intensidad"),
                                                    ToolItem(id: "frLum", label: "Brillo")], special: .frameColor))
            }
            ToolKnob(icon: "t-vig", label: "Forma", modified: changed(["frRound", "frShadow"])) {
                open(Focus(title: "Forma", items: [ToolItem(id: "frRound", label: "Esquinas"), ToolItem(id: "frShadow", label: "Sombra")]))
            }
            ToolKnob(icon: "t-rough", label: "Variación", modified: changed(["frRough"])) {
                open(Focus(title: "Variación", items: [ToolItem(id: "frRough", label: "Irregularidad")], seed: "frSeed"))
            }
        }
    }

    /// Dream como en la web: una sola tira (Looks y después Desenfoque, Zona, Grano, Resplandor, Halación y Color) con sus chips.
    private var dreamStrip: some View {
        continuous(onSection: { g in if dreamGroup != g && Date() > chipLock { dreamGroup = g } }) {
            sectionHeader("Looks")
            FilterStrip(model: model, cat: "dream", bare: true) { title in open(Focus(title: title, items: [], special: .strength)) }
            ForEach(UIData.dream) { g in
                sectionHeader(g.name)
                pieceKnob(g)
            }
        }
    }
}

// MARK: - Modo herramienta (foco)

struct FocusPanel: View {
    @ObservedObject var model: EditorModel
    let focus: Focus
    @Binding var idx: Int
    let cancel: () -> Void
    let done: () -> Void
    let switchTo: (ToolItem) -> Void

    private func binding(_ i: Int) -> Binding<Float> {
        Binding(get: { model.shown(i) }, set: { model.setShown(i, $0) })
    }

    private func slider(_ it: ToolItem, label: String?, tint: Color? = nil) -> some View {
        let d = it.def ?? ParamTable.defs[0]
        let i = it.index
        let isHue = d.id.hasSuffix("Hue") || d.id == "frHue"
        return WebSlider(value: binding(i), range: d.min...d.max, origin: d.def, hue: isHue,
                         tint: tint, label: label, valueText: formatValue(model.shown(i), d), onEnd: { model.commit() })
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 6) { content }
                    .padding(.horizontal, 26).padding(.top, 6)
            }
            .frame(maxHeight: 330)
            .fixedSize(horizontal: false, vertical: true)
            bar
        }
    }

    @ViewBuilder private var content: some View {
        switch focus.special {
        case .strength:
            // como en la web en el móvil: solo la intensidad del filtro (0–150 %)
            WebSlider(value: Binding(get: { model.edit.strength * 100 }, set: { model.edit.strength = $0 / 100 }), range: 0...150, origin: 100,
                      valueText: "\(Int((model.edit.strength * 100).rounded()))%", onEnd: { model.commit() })
        case .hsl:
            hslContent
        case .curves:
            CurvesPanel(model: model)
        case .split:
            splitContent
        case .frameStyle:
            frameStyleContent
        case .layer:
            if let id = focus.layerId { LayerControls(model: model, id: id, onRemove: done) }
        case .brush:
            BrushControls(model: model, setting: focus.title)
        case .frameColor:
            ForEach(focus.items) { it in slider(it, label: it.label) }
            HStack(spacing: 6) {
                ForEach(UIData.frColors, id: \.name) { c in
                    WebPill(title: c.name, on: abs(model.edit[P.frHue] - c.hsl[0]) < 0.6 && abs(model.edit[P.frSat] - c.hsl[1]) < 0.006
                                                && abs(model.edit[P.frLum] - c.hsl[2]) < 0.006, height: 34) {
                        model.edit[P.frHue] = c.hsl[0]; model.edit[P.frSat] = c.hsl[1]; model.edit[P.frLum] = c.hsl[2]; model.commit()
                    }
                }
                Spacer()
            }
        case .none:
            plainContent
        }
    }

    /// HSL como en VSCO: la fila de colores arriba y, para el color elegido, Tono, Saturación y Luminosidad a la vez.
    @ViewBuilder private var hslContent: some View {
        let k = min(max(idx, 0), max(UIData.bands.count - 1, 0))
        let b = UIData.bands.indices.contains(k) ? UIData.bands[k] : (name: "", color: "#ffffff")
        HStack(spacing: 0) {
            ForEach(UIData.bands.indices, id: \.self) { j in
                Button { idx = j } label: {
                    Circle().fill(Color(hex: UIData.bands[j].color))
                        .frame(width: 28, height: 28)
                        .overlay(Circle().stroke(Color.white, lineWidth: idx == j ? 2 : 0).padding(-4))
                        .overlay(alignment: .bottom) {
                            if bandChanged(j) { Circle().fill(Color.white).frame(width: 4, height: 4).offset(y: 10) }
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 2)
        slider(ToolItem(id: "hslH\(k)", label: "Tono"), label: "Tono", tint: Color(hex: b.color))
        slider(ToolItem(id: "hslS\(k)", label: "Saturación"), label: "Saturación", tint: Color(hex: b.color))
        slider(ToolItem(id: "hslL\(k)", label: "Luminosidad"), label: "Luminosidad", tint: Color(hex: b.color))
    }

    private func bandChanged(_ j: Int) -> Bool {
        ["H", "S", "L"].contains { c in
            guard let i = ParamTable.index["hsl\(c)\(j)"] else { return false }
            return abs(model.edit[i]) > 1e-4
        }
    }

    @ViewBuilder private var splitContent: some View {
        let z = ["sh", "mid", "hi"][min(max(idx, 0), 2)]
        HStack(spacing: 6) {
            ForEach(Array(["Sombras", "Medios", "Luces"].enumerated()), id: \.0) { k, n in
                WebPill(title: n, on: idx == k, height: 34) { idx = k }.frame(maxWidth: 116)
            }
        }
        .padding(.bottom, 4)
        slider(ToolItem(id: "\(z)Hue", label: "Tono"), label: "Tono")
        slider(ToolItem(id: "\(z)Sat", label: "Intensidad"), label: "Intensidad")
    }

    @ViewBuilder private var frameStyleContent: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(UIData.frVisible, id: \.self) { k in
                    WebPill(title: UIData.frStyles.indices.contains(k) ? UIData.frStyles[k] : "\(k)",
                            on: Int(model.edit[P.frStyle].rounded()) == k, height: 34) { pickFrame(k) }
                }
            }
        }
        HStack(spacing: 6) {
            ForEach(Array(["Mantener formato", "Bordes iguales"].enumerated()), id: \.0) { k, n in
                WebPill(title: n, on: Int(model.edit[P.frFit].rounded()) == k, height: 34) { model.edit[P.frFit] = Float(k); model.commit() }
            }
            Spacer()
        }
        ForEach(focus.items) { it in slider(it, label: it.label) }
    }

    @ViewBuilder private var plainContent: some View {
        let multi = focus.items.count > 1
        ForEach(focus.items) { it in slider(it, label: multi ? it.label : nil) }
        if let o = focus.options {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Array(o.names.enumerated()), id: \.0) { k, n in
                        WebPill(title: n, on: optionIndex(o) == k, height: 34) { setOption(o, k) }
                    }
                }
            }
            .padding(.vertical, 6)
        }
        if let sd = focus.seed, let si = ParamTable.index[sd] {
            HStack(spacing: 14) {
                Text("Semilla").font(.system(size: 12.5)).foregroundStyle(Color.mut)
                Button { model.edit[si] = max(0, model.edit[si] - 1); model.commit() } label: { Icon("i-minus", size: 20) }
                Text(String(format: "%.0f", model.edit[si])).font(.system(size: 15, weight: .semibold)).monospacedDigit().frame(minWidth: 44)
                Button { model.edit[si] = min(9999, model.edit[si] + 1); model.commit() } label: { Icon("i-plus", size: 20) }
                Button { model.edit[si] = Float(Int.random(in: 1...9999)); model.commit() } label: { Icon("i-dice", size: 22) }
            }
            .foregroundStyle(Color.soft)
            .frame(height: 48)
        }
    }

    private func optionIndex(_ o: OptionRow) -> Int {
        guard let i = ParamTable.index[o.id] else { return 0 }
        let v = Int(model.shown(i).rounded())
        if o.zeroIs > 0 { return (v < 1 ? o.zeroIs : v) - 1 }
        return v
    }

    private func setOption(_ o: OptionRow, _ k: Int) {
        guard let i = ParamTable.index[o.id] else { return }
        model.setShown(i, Float(o.zeroIs > 0 ? k + 1 : k))
        model.commit()
    }

    /// Cambiar de estilo: si el color no se había tocado, se pone el que sugiere el estilo; los estilos irregulares sacan semilla nueva.
    private func pickFrame(_ k: Int) {
        let prev = Int(model.edit[P.frStyle].rounded())
        let cur = [model.edit[P.frHue], model.edit[P.frSat], model.edit[P.frLum]]
        var untouched = prev == 0
        if UIData.frSugg.indices.contains(prev) {
            let s = UIData.frSugg[prev]
            if abs(cur[0] - s[0]) < 0.6 && abs(cur[1] - s[1]) < 0.006 && abs(cur[2] - s[2]) < 0.006 { untouched = true }
        }
        if k > 0, untouched, UIData.frSugg.indices.contains(k) {
            model.edit[P.frHue] = UIData.frSugg[k][0]; model.edit[P.frSat] = UIData.frSugg[k][1]; model.edit[P.frLum] = UIData.frSugg[k][2]
        }
        if k >= 6 { model.edit[P.frSeed] = Float(Int.random(in: 1...9999)) }
        model.edit[P.frStyle] = Float(k)
        model.commit()
    }

    private var bar: some View {
        HStack {
            Button(action: cancel) { Icon("i-x", size: 26, lw: 1.7).frame(width: 48, height: 48) }
                .foregroundStyle(.white)
            Spacer()
            if focus.siblings.count > 1 {
                Menu {
                    ForEach(focus.siblings) { s in
                        Button("\(s.label)  \(s.def.map { formatValue(model.shown(s.index), $0) } ?? "")") { switchTo(s) }
                    }
                } label: { titlePill(chevron: true) }
            } else {
                titlePill(chevron: false)
            }
            Spacer()
            Button { reset() } label: { Icon("i-reset", size: 22, lw: 1.6).frame(width: 48, height: 48) }
                .foregroundStyle(Color.soft)
            Button(action: done) { Icon("i-check", size: 26, lw: 1.7).frame(width: 48, height: 48) }
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 8)
        .frame(height: 58)
    }

    private func titlePill(chevron: Bool) -> some View {
        HStack(spacing: 6) {
            Text(focus.title).font(.system(size: 14, weight: .semibold)).lineLimit(1)
            if chevron { Icon("i-chev", size: 16, lw: 2.2) }
        }
        .padding(.leading, 18).padding(.trailing, chevron ? 13 : 18).frame(height: 38)
        .background(Color.chipOn, in: Capsule())
        .foregroundStyle(Color.chipOnTxt)
    }

    /// Restablece lo que enseña el foco.
    private func reset() {
        switch focus.special {
        case .strength:
            model.edit.strength = 1
        case .hsl:
            for c in ["H", "S", "L"] { if let i = ParamTable.index["hsl\(c)\(idx)"] { model.edit[i] = 0 } }
        case .curves:
            model.edit.curves = CurveSet()
        case .split:
            let z = ["sh", "mid", "hi"][min(max(idx, 0), 2)]
            for id in ["\(z)Hue", "\(z)Sat"] { if let i = ParamTable.index[id] { model.edit[i] = ParamTable.defs[i].def } }
        default:
            var ids = focus.items.map { $0.id }
            if let o = focus.options { ids.append(o.id) }
            if focus.special == .frameStyle { ids += ["frStyle", "frFit"] }
            for id in ids { if let i = ParamTable.index[id] { model.setShown(i, ParamTable.defs[i].def) } }
        }
        model.commit()
    }
}

// MARK: - Filtros (la propia foto con cada filtro)

struct FilterStrip: View {
    @ObservedObject var model: EditorModel
    @ObservedObject var own = OwnLookStore.shared
    let cat: String
    var bare = false            // solo las miniaturas, para meterlas dentro de otra tira (Dream)
    let openStrength: (String) -> Void
    private let lib = FilterLibrary.shared

    struct Entry: Identifiable {
        let fid: String?
        let name: String
        let colors: [String]
        var id: String { fid ?? "" }
    }
    struct Group: Identifiable {
        let id: String
        let title: String
        let entries: [Entry]
    }

    private func looks(_ key: String) -> [Entry] {
        (LookLibrary.all[key] ?? []).map { Entry(fid: LookLibrary.id(key, $0.name), name: $0.name, colors: $0.c) }
    }

    private var groups: [Group] {
        let real = Group(id: "real", title: "Copias exactas", entries: lib.filters.filter { $0.custom == true }.map { Entry(fid: $0.id, name: $0.name, colors: $0.c) })
        let film = Group(id: "film", title: "Película analógica", entries: looks("film"))
        let trend = Group(id: "trend", title: "Tendencia", entries: looks("trend"))
        let look = Group(id: "look", title: "Looks", entries: looks("looks"))
        switch cat {
        case "real": return [real]
        case "film": return [film]
        case "trend": return [trend]
        case "look": return [look]
        case "vsco":
            return lib.collections.filter { $0 != "Copias exactas" }.map { col in
                Group(id: col, title: col, entries: lib.filters.filter { $0.col == col }.map { Entry(fid: $0.id, name: $0.name, colors: $0.c) })
            }
        case "dream":
            var gs: [String] = []
            for l in UIData.dreamLooks where !gs.contains(l.group) { gs.append(l.group) }
            return gs.map { g in
                Group(id: g, title: g, entries: UIData.dreamLooks.filter { $0.group == g }.map { Entry(fid: LookLibrary.id("dream", $0.name), name: $0.name, colors: $0.c) })
            }
        case "mine": return []
        default: return [real, film, trend, look]
        }
    }

    var body: some View {
        if bare {
            tiles
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 8) { tiles }
                    .padding(.leading, 14).padding(.trailing, 18).padding(.top, 2)
            }
        }
    }

    @ViewBuilder private var tiles: some View {
                tile(Entry(fid: nil, name: "Ninguno", colors: ["#2a2a2e", "#55555c"]))
                if cat == "mine" || cat == "all" {
                    if cat == "all" && !own.looks.isEmpty { VerticalHeader(text: "Míos") }
                    ForEach(own.looks) { l in
                        Button { model.applyOwnLook(l) } label: { tileBody(name: l.name, image: nil, colors: ["#3a3a40", "#8a8a90"], on: false) }
                            .buttonStyle(.plain)
                            .contextMenu { Button(role: .destructive) { own.remove(l.id) } label: { Label("Eliminar look", systemImage: "trash") } }
                    }
                }
                if cat != "mine" {
                    ForEach(groups) { g in
                        VerticalHeader(text: g.title)
                        ForEach(g.entries) { e in tile(e) }
                    }
                }
    }

    private func tile(_ e: Entry) -> some View {
        let on = model.edit.filterId == e.fid
        return Button {
            if on, e.fid != nil { openStrength(e.name) }
            else { model.pickFilter(e.fid) }
        } label: {
            tileBody(name: e.name, image: model.thumb(e.fid), colors: e.colors, on: on)
        }
        .buttonStyle(.plain)
        .task { await model.loadThumb(e.fid) }
    }

    private func tileBody(name: String, image: UIImage?, colors: [String], on: Bool) -> some View {
        VStack(spacing: 5) {
            ZStack(alignment: .bottomTrailing) {
                if let im = image {
                    Image(uiImage: im).resizable().scaledToFill().frame(width: 66, height: 66).clipped()
                } else {
                    LinearGradient(colors: colors.map { Color(hex: $0) }, startPoint: .topLeading, endPoint: .bottomTrailing)
                }
                if on {
                    Icon("i-adjust", size: 13, lw: 2).foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(Color.black.opacity(0.62), in: Circle())
                        .padding(4)
                }
            }
            .frame(width: 66, height: 66)
            .clipShape(RoundedRectangle(cornerRadius: 11))
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(on ? Color.white : Color.clear, lineWidth: 2))
            Text(name).font(.system(size: 10.5)).lineLimit(1).frame(width: 66)
                .foregroundStyle(on ? Color.white : Color.mut)
        }
    }
}

// MARK: - Curvas: el gráfico a la izquierda y los canales a la derecha

struct CurvesPanel: View {
    @ObservedObject var model: EditorModel
    @State private var ch = 0
    @State private var drag: Int?
    private let names = ["RGB", "R", "G", "B"]
    private let colors: [Color] = [.white, Color(hex: "#ff5a5a"), Color(hex: "#4cc26b"), Color(hex: "#4a7de8")]

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            graph.frame(width: 180, height: 180)
            VStack(spacing: 8) {
                LazyVGrid(columns: [GridItem(.fixed(54)), GridItem(.fixed(54))], spacing: 0) {
                    ForEach(0..<4, id: \.self) { i in
                        Button { ch = i } label: {
                            Text(names[i]).font(.system(size: 12.5, weight: ch == i ? .semibold : .regular))
                                .frame(width: 54, height: 44)
                                .background(ch == i ? Color.raise2 : Color.clear, in: RoundedRectangle(cornerRadius: 10))
                                .foregroundStyle(ch == i ? colors[i] : Color.soft)
                        }
                        .buttonStyle(.plain)
                    }
                }
                Button { model.edit.curves[ch] = CurveSet.identity; model.commit() } label: {
                    HStack(spacing: 5) { Icon("i-reset", size: 16); Text("Este canal").font(.system(size: 12)) }
                        .frame(width: 112, height: 40)
                        .background(Color.raise, in: Capsule())
                        .foregroundStyle(Color.soft)
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
    }

    private var graph: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            Canvas { ctx, size in
                let s = size.width
                ctx.fill(Path(roundedRect: CGRect(x: 0, y: 0, width: s, height: s), cornerRadius: 8), with: .color(Color.raise))
                var grid = Path()
                for i in 1..<4 {
                    let t = s * CGFloat(i) / 4
                    grid.move(to: CGPoint(x: t, y: 0)); grid.addLine(to: CGPoint(x: t, y: s))
                    grid.move(to: CGPoint(x: 0, y: t)); grid.addLine(to: CGPoint(x: s, y: t))
                }
                ctx.stroke(grid, with: .color(.white.opacity(0.08)), lineWidth: 1)
                var diag = Path()
                diag.move(to: CGPoint(x: 0, y: s)); diag.addLine(to: CGPoint(x: s, y: 0))
                ctx.stroke(diag, with: .color(.white.opacity(0.12)), lineWidth: 1)
                let pts = model.edit.curves[ch]
                let f = CurveSet.evaluator(pts)
                var path = Path()
                for i in 0...96 {
                    let x = Float(i) / 96
                    let p = CGPoint(x: CGFloat(x) * s, y: (1 - CGFloat(min(1, max(0, f(x))))) * s)
                    if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
                }
                ctx.stroke(path, with: .color(colors[ch]), lineWidth: 2)
                for p in pts {
                    let c = CGPoint(x: CGFloat(p[0]) * s, y: (1 - CGFloat(p[1])) * s)
                    let r = CGRect(x: c.x - 5, y: c.y - 5, width: 10, height: 10)
                    ctx.fill(Path(ellipseIn: r), with: .color(Color.bg))
                    ctx.stroke(Path(ellipseIn: r), with: .color(colors[ch]), lineWidth: 2)
                }
            }
            .frame(width: side, height: side)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { v in move(v.location, side) }
                .onEnded { v in finish(v.location, side) })
        }
    }

    private func move(_ loc: CGPoint, _ side: CGFloat) {
        let x = Float(min(1, max(0, loc.x / side))), y = Float(min(1, max(0, 1 - loc.y / side)))
        var pts = model.edit.curves[ch].sorted { $0[0] < $1[0] }
        if drag == nil {
            var best = -1
            var bd: Float = 0.09
            for (i, p) in pts.enumerated() {
                let d = ((p[0] - x) * (p[0] - x) + (p[1] - y) * (p[1] - y)).squareRoot()
                if d < bd { bd = d; best = i }
            }
            if best < 0 {
                let nx = min(0.99, max(0.01, x))
                guard !pts.contains(where: { abs($0[0] - nx) < 0.01 }) else { return }
                pts.append([nx, y]); pts.sort { $0[0] < $1[0] }
                best = pts.firstIndex { $0[0] == nx && $0[1] == y } ?? 0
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

// MARK: - Recortar (proporciones como en la web; enderezar, giro y espejo como en la app)

struct CropPanel: View {
    @ObservedObject var model: EditorModel

    var body: some View {
        VStack(spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Geometry.aspects) { a in
                        WebPill(title: a.label, on: model.edit.geo.aspect == a.id) {
                            model.edit.geo.aspect = a.id; model.edit.geo.resetCrop(); model.commit()
                        }
                    }
                }
                .padding(.horizontal, 14)
            }
            HStack(spacing: 12) {
                Icon("t-angle", size: 20).foregroundStyle(Color.mut)
                Slider(value: Binding(get: { model.edit.geo.angle },
                                      set: { model.edit.geo.angle = ($0 * 10).rounded() / 10; model.edit.geo.resetCrop() }),
                       in: -45...45) { editing in if !editing { model.commit() } }
                    .tint(.white)
                Text(String(format: "%+.1f°", model.edit.geo.angle)).font(.system(size: 12)).monospacedDigit()
                    .foregroundStyle(Color.soft)
                    .frame(width: 48, alignment: .trailing)
            }
            .padding(.horizontal, 18)
            HStack(spacing: 30) {
                Button { model.edit.geo.quarter = (model.edit.geo.quarter + 3) % 4; model.edit.geo.resetCrop(); model.commit() } label: { Icon("i-rotl", size: 24) }
                Button { model.edit.geo.quarter = (model.edit.geo.quarter + 1) % 4; model.edit.geo.resetCrop(); model.commit() } label: { Icon("i-rotr", size: 24) }
                Button { model.edit.geo.flip.toggle(); model.edit.geo.resetCrop(); model.commit() } label: { Icon("i-flip", size: 24) }
            }
            .foregroundStyle(Color.soft)
        }
        .padding(.top, 6)
    }
}

// MARK: - Historial

struct HistoryPanel: View {
    @ObservedObject var model: EditorModel

    private struct Row: Identifiable {
        let id: String
        let icon: String
        let title: String
        let value: String
        let reset: () -> Void
    }

    private var rows: [Row] {
        var out: [Row] = []
        let e = model.edit
        if let f = e.filterId {
            out.append(Row(id: "filter", icon: "i-filters", title: LookLibrary.displayName(f), value: String(format: "%.0f", e.strength * 100)) {
                model.edit.filterId = nil; model.commit()
            })
        }
        for (i, d) in ParamTable.defs.enumerated() where abs(e.v[i] - d.def) > 1e-4 {
            out.append(Row(id: d.id, icon: UIData.icon(d.id, d.label), title: d.label, value: formatValue(e.v[i], d)) {
                model.edit[i] = d.def; model.commit()
            })
        }
        if !e.curves.isIdentity {
            out.append(Row(id: "curves", icon: "i-curves", title: "Curvas", value: "") { model.edit.curves = CurveSet(); model.commit() })
        }
        if Features.layers && !e.layers.isEmpty {
            out.append(Row(id: "layers", icon: "i-layers", title: "Capas", value: "\(e.layers.count)") { model.edit.layers = []; model.commit() })
        }
        if !e.geo.isIdentity {
            var parts: [String] = []
            if e.geo.angle != 0 { parts.append(String(format: "%+.1f°", e.geo.angle)) }
            if e.geo.quarter % 4 != 0 { parts.append("\(e.geo.quarter * 90)°") }
            if e.geo.flip { parts.append("espejo") }
            if e.geo.w > 0 || e.geo.aspect != "orig" { parts.append(Geometry.aspects.first { $0.id == e.geo.aspect }?.label ?? "") }
            out.append(Row(id: "geo", icon: "i-crop", title: "Recorte", value: parts.joined(separator: " · ")) { model.edit.geo = Geometry(); model.commit() })
        }
        return out
    }

    var body: some View {
        let r = rows
        if r.isEmpty {
            Text("Todavía no has cambiado ningún ajuste de esta foto.")
                .font(.system(size: 13)).foregroundStyle(Color.mut)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .padding(.top, 14)
        } else {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(r) { row in
                        HStack(spacing: 12) {
                            Icon(row.icon, size: 18, lw: 1.6).foregroundStyle(Color.mut)
                            Text(row.title).font(.system(size: 13.5)).foregroundStyle(Color.txt)
                            Spacer()
                            Text(row.value).font(.system(size: 13)).monospacedDigit().foregroundStyle(Color.soft)
                            Button(action: row.reset) { Icon("i-x", size: 16, lw: 2).foregroundStyle(Color.dim).frame(width: 32, height: 40) }
                        }
                        Divider().overlay(Color.white.opacity(0.07))
                    }
                }
                .padding(.horizontal, 18)
            }
        }
    }
}

/// Opciones de exportación (como el desplegable de Exportar de la web): formato de la versión SDR y calidad. Se recuerdan.
struct ExportOptionsSheet: View {
    @ObservedObject var model: EditorModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Opciones de exportación").font(.system(size: 20, weight: .bold)).foregroundStyle(Color.txt)
            field("Formato (SDR)") {
                seg(["JPG", "PNG"], on: model.exportPNG ? 1 : 0) { model.exportPNG = $0 == 1 }
            }
            if !model.exportPNG || model.hdrCapable {
                field("Calidad") {
                    let qs: [Double] = [0.85, 0.95, 1]
                    seg(["Media", "Alta", "Máxima"], on: qs.firstIndex { abs($0 - model.exportQuality) < 0.001 } ?? 1) { model.exportQuality = qs[$0] }
                }
            }
            Text(model.exportPNG
                 ? "PNG: sin pérdida y en Display P3; ocupa mucho más. El HDR siempre se guarda en HEIC."
                 : "JPG en Display P3. El HDR se guarda en HEIC con la misma calidad.")
                .font(.system(size: 13)).foregroundStyle(Color.mut)
            Button("Listo") { dismiss() }
                .font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.mut)
                .frame(maxWidth: .infinity).frame(height: 40)
        }
        .padding(.horizontal, 20).padding(.top, 22)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color(hex: "#171719").ignoresSafeArea())
        .presentationDetents([.height(330)])
        .presentationDragIndicator(.visible)
    }

    private func field<C: View>(_ t: String, @ViewBuilder _ c: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(t).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.soft)
            c()
        }
    }

    private func seg(_ opts: [String], on: Int, _ pick: @escaping (Int) -> Void) -> some View {
        HStack(spacing: 4) {
            ForEach(opts.indices, id: \.self) { i in
                Button { pick(i) } label: {
                    Text(opts[i]).font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(i == on ? Color.chipOnTxt : Color.soft)
                        .frame(maxWidth: .infinity).frame(height: 36)
                        .background(i == on ? Color.chipOn : Color.raise, in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }
}

// MARK: - Capas

/// Tira de Capas (como en la web en el móvil): «Foto», «Fuga» y «Polvo» para añadir y, detrás, una tarjeta por capa
/// (de arriba abajo). Tocar una tarjeta abre sus controles en el modo herramienta (✕ deshace, ✓ guarda).
struct LayersStrip: View {
    @ObservedObject var model: EditorModel
    let openLayer: (UUID) -> Void
    @State private var pick: PhotosPickerItem?
    @State private var loading = false

    private var full: Bool { model.edit.layers.count >= Layer.maxCount }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                PhotosPicker(selection: $pick, matching: .images, photoLibrary: .shared()) { addLabel("Foto", "i-open") }
                    .disabled(full || loading)
                Button { add(Layer.leak()) } label: { addLabel("Fuga", "i-fx") }.disabled(full)
                Button { add(Layer.dust()) } label: { addLabel("Polvo", "i-grain") }.disabled(full)
                ForEach(Array(model.edit.layers.enumerated()).reversed(), id: \.element.id) { _, L in card(L) }
            }
            .padding(.leading, 14).padding(.trailing, 18)
            .frame(maxHeight: .infinity)
        }
        .opacity(loading ? 0.6 : 1)
        .onChange(of: pick) { item in
            guard let item else { return }
            pick = nil
            loading = true
            Task {
                defer { loading = false }
                guard let name = await LayerImport.load(item) else { model.info = "No se pudo leer esa imagen. Prueba con un JPG, PNG o HEIC."; return }
                add(Layer.photo(img: name, name: "Foto"))
            }
        }
    }

    private func addLabel(_ t: String, _ icon: String) -> some View {
        HStack(spacing: 7) {
            Icon(icon, size: 16, lw: 1.7)
            Text(t).font(.system(size: 13.5, weight: .semibold))
        }
        .foregroundStyle(full ? Color.dim : Color.txt)
        .padding(.horizontal, 14).frame(height: 44)
        .background(Color.raise, in: RoundedRectangle(cornerRadius: 12))
    }

    private func add(_ L: Layer) {
        guard model.edit.layers.count < Layer.maxCount else { return }
        model.edit.layers.append(L)
        model.commit()
        openLayer(L.id)
    }

    private func card(_ L: Layer) -> some View {
        HStack(spacing: 8) {
            Group {
                if L.kind == .photo, let n = L.img, let t = LayerImages.shared.thumb(n) {
                    Image(uiImage: t).resizable().scaledToFill()
                } else {
                    Icon(L.kind == .leak ? "i-fx" : L.kind == .dust ? "i-grain" : "i-open", size: 18, lw: 1.5).foregroundStyle(Color.soft)
                }
            }
            .frame(width: 38, height: 38).background(Color.bg).clipShape(RoundedRectangle(cornerRadius: 8))
            Text(L.name).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.txt).lineLimit(1)
            Spacer(minLength: 0)
            Button {
                if let i = model.edit.layers.firstIndex(where: { $0.id == L.id }) { model.edit.layers[i].vis.toggle(); model.commit() }
            } label: {
                Icon(L.vis ? "i-eye" : "i-eyeoff", size: 17, lw: 1.6).foregroundStyle(Color.mut).frame(width: 30, height: 44)
            }
        }
        .opacity(L.vis ? 1 : 0.5)
        .padding(.leading, 6)
        .frame(width: 150, height: 64)
        .background(Color.raise, in: RoundedRectangle(cornerRadius: 12))
        .contentShape(Rectangle())
        .onTapGesture { openLayer(L.id) }
    }
}

enum LayerImport {
    /// Copia la foto elegida como imagen de capa (orientada y a 3072 px como mucho). Devuelve el nombre del archivo.
    static func load(_ item: PhotosPickerItem) async -> String? {
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
        return await Task.detached(priority: .userInitiated) { LayerImages.shared.store(data) }.value
    }
}

/// Controles de una capa en el modo herramienta: ordenar, opacidad, modo de mezcla, posición en el revelado y los suyos propios.
struct LayerControls: View {
    @ObservedObject var model: EditorModel
    let id: UUID
    let onRemove: () -> Void
    @State private var pick: PhotosPickerItem?

    private var i: Int? { model.edit.layers.firstIndex { $0.id == id } }

    private func bind(_ kp: WritableKeyPath<Layer, Float>, _ k: Float = 1) -> Binding<Float> {
        Binding(get: { i.map { model.edit.layers[$0][keyPath: kp] * k } ?? 0 },
                set: { v in if let i { model.edit.layers[i][keyPath: kp] = v / k } })
    }

    private func change(_ f: (inout Layer) -> Void) {
        guard let i else { return }
        f(&model.edit.layers[i])
        model.commit()
    }

    var body: some View {
        if let i {
            let L = model.edit.layers[i]
            let n = model.edit.layers.count
            HStack(spacing: 6) {
                WebPill(title: "Subir", on: false, height: 34) { model.edit.layers.swapAt(i, i + 1); model.commit() }
                    .disabled(i == n - 1).opacity(i == n - 1 ? 0.35 : 1)
                WebPill(title: "Bajar", on: false, height: 34) { model.edit.layers.swapAt(i, i - 1); model.commit() }
                    .disabled(i == 0).opacity(i == 0 ? 0.35 : 1)
                WebPill(title: "Quitar", on: false, height: 34) { model.edit.layers.remove(at: i); model.commit(); onRemove() }
                Spacer()
            }
            WebSlider(value: bind(\.op, 100), range: 0...100, origin: 100, label: "Opacidad",
                      valueText: "\(Int((L.op * 100).rounded()))%", onEnd: { model.commit() })
            HStack {
                Text("Modo de mezcla").font(.system(size: 12.5)).foregroundStyle(Color.mut)
                Spacer()
                Menu {
                    ForEach(Layer.blends.indices, id: \.self) { k in
                        Button { change { $0.blend = k } } label: {
                            if k == L.blend { Label(Layer.blends[k], systemImage: "checkmark") } else { Text(Layer.blends[k]) }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(Layer.blends[min(max(L.blend, 0), Layer.blends.count - 1)]).font(.system(size: 13.5, weight: .semibold))
                        Icon("i-chev", size: 14, lw: 2)
                    }
                    .foregroundStyle(Color.txt).padding(.horizontal, 12).frame(height: 34)
                    .background(Color.raise2, in: Capsule())
                }
            }
            HStack(spacing: 6) {
                WebPill(title: "Bajo el filtro", on: !L.top, height: 34) { change { $0.top = false } }
                WebPill(title: "Sobre el filtro", on: L.top, height: 34) { change { $0.top = true } }
                Spacer()
            }
            switch L.kind {
            case .photo:
                WebSlider(value: bind(\.s), range: -2...2, origin: 0, label: "Tamaño",
                          valueText: String(format: "×%.2f", pow(2, L.s)), onEnd: { model.commit() })
                WebSlider(value: bind(\.rot), range: -180...180, origin: 0, label: "Giro",
                          valueText: "\(Int(L.rot.rounded()))°", onEnd: { model.commit() })
                WebSlider(value: bind(\.x), range: -1...1, origin: 0, label: "Posición horizontal",
                          valueText: "\(Int((L.x * 100).rounded()))%", onEnd: { model.commit() })
                WebSlider(value: bind(\.y), range: -1...1, origin: 0, label: "Posición vertical",
                          valueText: "\(Int((L.y * 100).rounded()))%", onEnd: { model.commit() })
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        WebPill(title: "↔ Espejo", on: L.fx, height: 34) { change { $0.fx.toggle() } }
                        WebPill(title: "↕ Espejo", on: L.fy, height: 34) { change { $0.fy.toggle() } }
                        WebPill(title: "Blanco y negro", on: L.mono, height: 34) { change { $0.mono.toggle() } }
                        WebPill(title: "Centrar", on: false, height: 34) { change { $0.s = 0; $0.rot = 0; $0.x = 0; $0.y = 0 } }
                        PhotosPicker(selection: $pick, matching: .images, photoLibrary: .shared()) {
                            Text("Cambiar foto").font(.system(size: 13.5, weight: .semibold)).foregroundStyle(Color.txt)
                                .padding(.horizontal, 14).frame(height: 34).background(Color.raise2, in: Capsule())
                        }
                    }
                }
                .onChange(of: pick) { item in
                    guard let item else { return }
                    pick = nil
                    Task { if let name = await LayerImport.load(item) { change { $0.img = name } } }
                }
            case .leak:
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(UIData.leakTypes.indices, id: \.self) { k in
                            WebPill(title: UIData.leakTypes[k], on: L.type == k, height: 34) { change { $0.type = k } }
                        }
                    }
                }
                WebSlider(value: bind(\.amt, 100), range: 0...100, origin: 80, label: "Intensidad",
                          valueText: "\(Int((L.amt * 100).rounded()))%", onEnd: { model.commit() })
                WebSlider(value: bind(\.hue), range: 0...360, origin: nil, hue: true, label: "Color",
                          valueText: "\(Int(L.hue.rounded()))°", onEnd: { model.commit() })
                WebSlider(value: bind(\.angle), range: 0...360, origin: nil, label: "Posición",
                          valueText: "\(Int(L.angle.rounded()))°", onEnd: { model.commit() })
                seedRow(L)
            case .dust:
                WebSlider(value: bind(\.amt, 100), range: 0...100, origin: 70, label: "Cantidad",
                          valueText: "\(Int((L.amt * 100).rounded()))%", onEnd: { model.commit() })
                seedRow(L)
            }
        }
    }

    private func seedRow(_ L: Layer) -> some View {
        HStack(spacing: 14) {
            Text("Semilla").font(.system(size: 12.5)).foregroundStyle(Color.mut)
            Spacer()
            Button { change { $0.seed = $0.seed - 1 < 0 ? 9999 : $0.seed - 1 } } label: { Icon("i-minus", size: 20) }
            Text("\(L.seed)").font(.system(size: 15, weight: .semibold)).monospacedDigit().frame(minWidth: 44)
            Button { change { $0.seed = $0.seed + 1 > 9999 ? 0 : $0.seed + 1 } } label: { Icon("i-plus", size: 20) }
            Button { change { $0.seed = Layer.randomSeed() } } label: { Icon("i-dice", size: 22) }
        }
        .foregroundStyle(Color.soft)
        .frame(height: 44)
    }
}

// MARK: - Pincel

/// Tira del Pincel (como en la web): Aclarar · Oscurecer · Piel · Borrar, sus ajustes (Tamaño, Suavidad, Flujo, Opacidad) y «Ver zonas».
/// Con esta tira a la vista, un dedo pinta sobre la foto; dos dedos la amplían y la mueven.
struct BrushStrip: View {
    @ObservedObject var model: EditorModel
    let openSetting: (String) -> Void

    private let modes: [(BrushMask.Mode, String, String)] = [(.light, "Aclarar", "#f3e6bf"), (.dark, "Oscurecer", "#33333a"),
                                                             (.skin, "Piel", "#59e08a"), (.erase, "Borrar", "#e0605a")]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(modes, id: \.1) { m in
                    Button {
                        model.brushMode = m.0
                        if m.0 == .skin && !model.brushShowMask { model.brushShowMask = true }    // al marcar la piel se ve la zona en verde
                    } label: {
                        HStack(spacing: 8) {
                            Circle().fill(Color(hex: m.2)).frame(width: 9, height: 9)
                                .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))
                            Text(m.1).font(.system(size: 13.5, weight: .medium))
                        }
                        .foregroundStyle(model.brushMode == m.0 ? Color.txt : Color.mut)
                        .padding(.horizontal, 14).frame(height: 44)
                        .background(model.brushMode == m.0 ? Color.raise2 : Color.clear, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
                VerticalHeader(text: "Pincel")
                ToolKnob(icon: "t-size", label: "Tamaño", modified: false, value: nil) { openSetting("Tamaño") }
                ToolKnob(icon: "t-soft", label: "Suavidad", modified: false, value: nil) { openSetting("Suavidad") }
                ToolKnob(icon: "t-flow", label: "Flujo", modified: false, value: nil) { openSetting("Flujo") }
                ToolKnob(icon: "t-op", label: "Opacidad", modified: false, value: nil) { openSetting("Opacidad") }
                ToolKnob(icon: model.brushShowMask ? "i-eye" : "i-eyeoff", label: "Ver zonas", modified: model.brushShowMask) {
                    model.brushShowMask.toggle()
                }
            }
            .padding(.leading, 14).padding(.trailing, 18)
            .frame(maxHeight: .infinity)
        }
    }
}

/// Un ajuste del pincel en el modo herramienta.
struct BrushControls: View {
    @ObservedObject var model: EditorModel
    let setting: String

    var body: some View {
        switch setting {
        case "Tamaño":
            WebSlider(value: $model.brushSize, range: 0...1, origin: 0.55, label: "Tamaño",
                      valueText: String(format: "%.1f %%", 0.4 * pow(90, model.brushSize)).replacingOccurrences(of: ".", with: ","))
        case "Suavidad":
            WebSlider(value: $model.brushSoft, range: 0...1, origin: 0.6, label: "Suavidad",
                      valueText: "\(Int((model.brushSoft * 100).rounded()))")
        case "Flujo":
            WebSlider(value: $model.brushFlow, range: 0.05...1, origin: 0.5, label: "Flujo",
                      valueText: "\(Int((model.brushFlow * 100).rounded()))")
        default:
            WebSlider(value: $model.brushOp, range: 0.05...1, origin: 1, label: "Opacidad",
                      valueText: "\(Int((model.brushOp * 100).rounded()))%")
        }
    }
}
