import PhotosUI
import SwiftUI

/// Valor de un ajuste como en VSCO: los que van a los dos lados, de −6 a +6; los que solo suben, de 0 a 12; con una cifra decimal («+6,1»).
/// Los que van por pasos enteros (semillas, tonos en grados) se enseñan tal cual.
func formatValue(_ v: Float, _ d: ParamDef) -> String {
    if d.step >= 1 { return String(format: "%.0f", v) }
    let bipolar = d.def > d.min + 1e-6 && d.def < d.max - 1e-6
    var x: Float
    if bipolar {
        x = v >= d.def ? (v - d.def) / (d.max - d.def) * 6 : (v - d.def) / (d.def - d.min) * 6
    } else {
        x = (v - d.min) / max(1e-6, d.max - d.min) * 12
    }
    x = (x * 10).rounded() / 10
    if abs(x) < 0.05 { return "0" }
    let s = String(format: "%.1f", abs(x)).replacingOccurrences(of: ".", with: ",")
    if x < 0 { return "−" + s }
    return bipolar ? "+" + s : s
}

/// Funciones guardadas «en el baúl» hasta el final: el código sigue aquí, pero no se enseñan ni se aplican.
enum Features {
    static let layers = false        // Capas
    static let brush = true          // Sub y sobreexposición (pincel)
}

/// Herramienta abierta («modo foco»): la foto crece y abajo quedan solo sus controles con ✕ · nombre · ✓.
struct Focus {
    enum Special { case none, strength, hsl, split, frameStyle, frameColor, curves, layer, brush, crop, grain, history, borders, double }
    var title: String
    var items: [ToolItem]
    var options: OptionRow? = nil
    var seed: String? = nil
    var special: Special = .none
    var layerId: UUID? = nil           // capa abierta (special == .layer)
}

/// Raíz: galería o editor.
struct ContentView: View {
    @StateObject private var model = EditorModel()
    @ObservedObject private var updates = UpdateChecker.shared
    @ObservedObject private var mejoras = ContentUpdater.shared
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var phase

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
        .task { await model.receiveShared() }                                  // fotos llegadas por «Compartir»
        .onOpenURL { _ in Task { await model.receiveShared() } }
        .onChange(of: phase) { p in if p == .active { Task { await model.receiveShared() } } }
    }
}

// MARK: - Editor (como VSCO: ✕ · deshacer/rehacer · HDR · Siguiente arriba; Preajustes · Herramientas · Efectos · Fórmulas · Más abajo)

enum EdTab: String, CaseIterable, Identifiable {
    case presets, tools, effects, formulas
    var id: String { rawValue }
}

enum EdSheet: String, Identifiable {
    case next, more, organize, exportOpts
    var id: String { rawValue }
}

struct EditorScreen: View {
    @ObservedObject var model: EditorModel
    @ObservedObject private var own = OwnLookStore.shared
    @ObservedObject private var prefs = EditorPrefs.shared
    @State private var tab: EdTab = .presets
    @State private var presetCat = "all"
    @State private var fxCat = "fx"
    @State private var focus: Focus?
    @State private var focusMark = 0
    @State private var focusIdx = 0           // dentro del foco: banda del HSL o zona del tono dividido
    @State private var askLook = false
    @State private var askExit = false
    @State private var lookName = ""
    @State private var sheet: EdSheet?
    @State private var organizeTab = "tools"
    @State private var canvasReset = 0        // vuelve la foto a «ajustar» (al cerrar Ajustar)
    @State private var toast: String?
    @State private var lastCell: String?      // última herramienta o efecto abierto (para volver a esa altura de la fila)
    @State private var toastToken = 0

    private let panelHeight: CGFloat = 128

    var body: some View {
        VStack(spacing: 0) {
            if focus == nil { topBar }
            ZStack {
                // gestos como en la web: pellizco = ampliar y mover, doble toque = ajustar / ampliar, mantener = original
                MetalCanvas(image: model.preview, tick: model.previewTick, interactive: !cropOpen,
                            resetToken: canvasReset, onCompare: { on in model.comparing = on },
                            paintMode: model.brushOn || focus?.special == .double,
                            onPaint: { phase, n in
                                if focus?.special == .double { dragTake(phase, n); return }
                                switch phase {
                                case 0: model.brushBegin(n)
                                case 1: model.brushMove(n)
                                case 2: model.brushEnd()
                                default: model.brushCancel()
                                }
                            },
                            brushFraction: CGFloat(model.brushDiameterFraction))
                if cropOpen && !model.comparing { CropOverlay(model: model) }
                if model.busy { ProgressView().tint(.white) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottom) {
                if let t = toast, focus == nil {
                    Text(t)
                        .font(.system(size: 12, weight: .medium)).foregroundStyle(Color.soft).lineLimit(1)
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(Color.black.opacity(0.62), in: Capsule())
                        .padding(.bottom, 10).padding(.horizontal, 16)
                        .transition(.opacity)
                        .allowsHitTesting(false)
                }
            }
            .sheet(isPresented: Binding(get: { !model.shareURLs.isEmpty }, set: { if !$0 { model.shareURLs = [] } })) {
                ShareSheet(items: model.shareURLs)
            }
            if let f = focus {
                FocusPanel(model: model, focus: f, idx: $focusIdx, mark: focusMark,
                           cancel: { model.revert(to: focusMark); closeFocus() },
                           done: { model.commit(); closeFocus() })
            } else {
                panel.frame(height: panelHeight)
                nav
            }
        }
        .background(Color.bg.ignoresSafeArea())
        .onChange(of: focus?.special) { s in
            model.cropMode = (s == .crop)
            model.brushOn = (s == .brush)
        }
        .onAppear { model.cropMode = false; model.brushOn = false; showToast(model.info) }
        .onChange(of: model.info) { showToast($0) }
        .onChange(of: prefs.favorites.isEmpty) { empty in if empty && presetCat == "fav" { presetCat = "all" } }
        .confirmationDialog("¿Guardar los cambios?", isPresented: $askExit, titleVisibility: .visible) {
            Button("Guardar borrador") { model.close() }
            Button("Descartar cambios", role: .destructive) { model.discardAndClose() }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Si los descartas, la foto se queda como estaba antes de entrar a editar.")
        }
        .alert("Nueva fórmula", isPresented: $askLook) {
            TextField("Nombre", text: $lookName)
            Button("Guardar") { model.saveLook(lookName) }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Guarda todos los ajustes de esta foto para aplicarlos a otras.")
        }
        .sheet(item: $sheet) { s in sheetView(s) }
    }

    private var cropOpen: Bool { focus?.special == .crop }

    /// Doble exposición abierta: un dedo mueve la toma elegida sobre la foto.
    @State private var dragStart: (CGPoint, Float, Float)?
    private func dragTake(_ phase: Int, _ n: CGPoint) {
        let tk = model.takes
        guard !tk.isEmpty else { return }
        let L = tk[min(max(focusIdx, 0), tk.count - 1)]
        switch phase {
        case 0: dragStart = (n, L.x, L.y)
        case 1:
            guard let s0 = dragStart else { return }
            model.updateTake(L.id) { $0.x = s0.1 + Float(n.x - s0.0.x); $0.y = s0.2 - Float(n.y - s0.0.y) }
        default:
            dragStart = nil
            model.commit()
        }
    }

    /// Los avisos (medidas de la foto, «Guardada en…») salen un momento encima de la foto en vez de ocupar una línea.
    private func showToast(_ s: String) {
        guard !s.isEmpty else { withAnimation(.easeIn(duration: 0.25)) { toast = nil }; return }
        toastToken += 1
        let k = toastToken
        withAnimation(.easeOut(duration: 0.2)) { toast = s }
        let long = s.hasPrefix("Exportando") || s.hasPrefix("Preparando")
        DispatchQueue.main.asyncAfter(deadline: .now() + (long ? 30 : 3.2)) {
            if toastToken == k { withAnimation(.easeIn(duration: 0.3)) { toast = nil } }
        }
    }

    private func closeFocus() {
        if focus?.special == .crop { canvasReset += 1 }
        focus = nil
    }

    private func open(_ f: Focus, at i: Int = 0) {
        focusMark = model.focusMark()
        focusIdx = i
        focus = f
    }

    // MARK: barra superior

    private var topBar: some View {
        ZStack {
            HStack(spacing: 22) {
                Button { model.undo() } label: { Icon("i-undo", size: 24, lw: 1.5).frame(width: 44, height: 44) }
                    .disabled(!model.canUndo).opacity(model.canUndo ? 1 : 0.3)
                Button { model.redo() } label: { Icon("i-redo", size: 24, lw: 1.5).frame(width: 44, height: 44) }
                    .disabled(!model.canRedo).opacity(model.canRedo ? 1 : 0.3)
            }
            HStack(spacing: 0) {
                Button { if model.hasChanges { askExit = true } else { model.close() } } label: { Icon("i-x", size: 26, lw: 1.6).frame(width: 48, height: 48) }
                Spacer()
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
                Button { sheet = .next } label: {
                    Text("Siguiente").font(.system(size: 15, weight: .semibold))
                        .padding(.horizontal, 12).frame(height: 44)
                }
                .disabled(model.busy)
            }
        }
        .foregroundStyle(Color.txt)
        .padding(.horizontal, 4)
        .frame(height: 46)
    }

    // MARK: barra de abajo (iconos con su nombre)

    private var nav: some View {
        HStack(spacing: 0) {
            navButton(.presets, "i-filters", "Preajustes")
            navButton(.tools, "i-adjust", "Herramientas")
            navButton(.effects, "i-fx", "Efectos")
            navButton(.formulas, "i-bookmark", "Fórmulas")
            Button { sheet = .more } label: { navLabel("i-more", "Más", on: false, dot: false) }
                .buttonStyle(.plain)
        }
        .frame(height: 50)
    }

    private func navButton(_ t: EdTab, _ icon: String, _ title: String) -> some View {
        Button { tab = t } label: { navLabel(icon, title, on: tab == t, dot: dot(t)) }
            .buttonStyle(.plain)
    }

    private func navLabel(_ icon: String, _ title: String, on: Bool, dot: Bool) -> some View {
        VStack(spacing: 3) {
            Icon(icon, size: 23, lw: 1.5)
                .overlay(alignment: .topTrailing) {
                    if dot { Circle().fill(Color.white).frame(width: 5, height: 5).offset(x: 5, y: -2) }
                }
            Text(title).font(.system(size: 10, weight: on ? .semibold : .regular)).lineLimit(1).minimumScaleFactor(0.8)
        }
        .foregroundStyle(on ? Color.white : Color.railOff)
        .frame(maxWidth: .infinity, minHeight: 50)
        .contentShape(Rectangle())
    }

    /// ¿Alguno de estos ajustes está tocado? (`manual`: solo tus ajustes, sin lo que aporta el preajuste).
    private func changed(_ ids: [String], manual: Bool = false) -> Bool {
        ids.contains { id in
            guard let i = ParamTable.index[id] else { return false }
            let v = manual ? model.edit[i] : model.shown(i)
            return abs(v - ParamTable.defs[i].def) > 1e-4
        }
    }

    private var fxIds: [String] {
        UIData.fx.flatMap { $0.items.map { $0.id } } + ["leakType"] + ParamTable.group("Dream").map { $0.def.id }
    }

    private func dot(_ t: EdTab) -> Bool {
        let e = model.edit
        let dreamLook = (e.filterId?.hasPrefix("look:dream:") ?? false) || StyleFXKind.from(e.filterId) != nil
        switch t {
        case .presets: return e.filterId != nil && !dreamLook
        case .tools: return changed(EdTools.allParams, manual: true) || !e.curves.isIdentity || !e.geo.isIdentity
        case .effects: return changed(fxIds, manual: true) || dreamLook
        case .formulas: return false
        }
    }

    // MARK: paneles

    @ViewBuilder private var panel: some View {
        switch tab {
        case .presets:
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    TextTabs(items: presetCats, sel: presetCat) { presetCat = $0 }
                    favButton
                }
                FilterStrip(model: model, cat: presetCat) { title in open(Focus(title: title, items: [], special: .strength)) }
                    .frame(maxHeight: .infinity)
            }
        case .tools:
            // al volver de una herramienta, la fila sigue donde la dejaste
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 2) {
                        ForEach(prefs.visibleTools) { t in
                            VscoToolCell(icon: t.icon, label: t.name, modified: toolModified(t.id)) { lastCell = t.id; openTool(t.id) }
                                .id(t.id)
                        }
                    }
                    .padding(.horizontal, 10)
                    .frame(maxHeight: .infinity)
                }
                .onAppear { if let l = lastCell { proxy.scrollTo(l, anchor: .center) } }
            }
        case .effects:
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    TextTabs(items: [("fx", "Efectos"), ("dream", "Dream")], sel: fxCat) { fxCat = $0 }
                    if fxCat == "dream" { favButton }
                }
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(alignment: .center, spacing: fxCat == "dream" ? 8 : 2) { effectsRow }
                            .padding(.horizontal, 10)
                            .frame(maxHeight: .infinity)
                    }
                    .onAppear { if let l = lastCell { proxy.scrollTo(l, anchor: .center) } }
                }
                .id(fxCat)
            }
        case .formulas:
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 8) {
                    Button { lookName = ""; askLook = true } label: { NewFormulaTile(title: "Nueva fórmula") }
                        .buttonStyle(.plain)
                    ForEach(own.looks) { l in
                        Button { model.applyOwnLook(l) } label: { FormulaTile(look: l) }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) { own.remove(l.id) } label: { Label("Eliminar fórmula", systemImage: "trash") }
                            }
                    }
                }
                .padding(.horizontal, 14)
                .frame(maxHeight: .infinity)
            }
        }
    }

    /// Estrella a la vista, junto a las pestañas: añade o quita de favoritos el filtro que está puesto.
    @ViewBuilder private var favButton: some View {
        let f = model.edit.filterId
        let on = prefs.isFav(f)
        Button {
            guard let f else { return }
            prefs.toggleFav(f)
            showToast(on ? "Quitado de favoritos" : "Añadido a favoritos")
        } label: {
            Image(systemName: on ? "star.fill" : "star").font(.system(size: 17))
                .foregroundStyle(on ? Color.white : Color.soft)
                .frame(width: 48, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(f == nil).opacity(f == nil ? 0.3 : 1)
        .accessibilityLabel(on ? "Quitar de favoritos" : "Añadir a favoritos")
    }

    private var presetCats: [(String, String)] {
        var c = [("all", "Todos")]
        if !prefs.favorites.isEmpty { c.append(("fav", "Favoritos")) }
        if !prefs.uses.isEmpty { c.append(("used", "Más usados")) }
        c += [("real", "Copias"), ("vsco", "VSCO"), ("film", "Película"), ("trend", "Tendencia"), ("look", "Looks")]
        return c
    }

    @ViewBuilder private var effectsRow: some View {
        switch fxCat {
        case "dream":
            // Dream como en la web: sus looks y después sus piezas (Desenfoque, Zona, Grano, Resplandor, Halación, Color)
            FilterStrip(model: model, cat: "dream", bare: true) { title in open(Focus(title: title, items: [], special: .strength)) }
            VerticalHeader(text: "Ajustes")
            ForEach(UIData.dream) { g in pieceCell(g) }
        default:
            ForEach(UIData.fx) { g in pieceCell(g) }
        }
    }

    private func pieceCell(_ g: ToolGroup) -> some View {
        VscoToolCell(icon: g.icon, label: g.name, modified: changed(g.items.map { $0.id } + [g.options?.id].compactMap { $0 })) {
            lastCell = "fx-" + g.name
            open(Focus(title: g.name, items: g.items, options: g.options, seed: g.seed))
        }
        .id("fx-" + g.name)
    }

    private func items(_ group: String) -> [ToolItem] {
        ParamTable.group(group).map { ToolItem(id: $0.def.id, label: $0.def.label) }
    }

    private func toolModified(_ id: String) -> Bool {
        switch id {
        case "brush": return model.maskHasStrokes
        case "double": return !model.takes.isEmpty
        case "crop": return !model.edit.geo.isIdentity
        case "curves": return !model.edit.curves.isIdentity
        case "borders": return FrameCanvas.isOn(model.edit)
        default: return changed(EdTools.params[id] ?? [], manual: true)
        }
    }

    private func openTool(_ id: String) {
        guard let t = EdTools.tool(id) else { return }
        switch id {
        case "brush": open(Focus(title: t.name, items: [], special: .brush))
        case "crop": open(Focus(title: t.name, items: [], special: .crop))
        case "double": open(Focus(title: t.name, items: [], special: .double))
        case "split": open(Focus(title: t.name, items: [], special: .split))
        case "hsl": open(Focus(title: t.name, items: [], special: .hsl))
        case "curves": open(Focus(title: t.name, items: [], special: .curves))
        case "grain": open(Focus(title: t.name, items: items("Grano"), special: .grain))
        case "borders":
            open(Focus(title: t.name, items: [ToolItem(id: "frThick", label: "Grosor")], special: .borders))
            if model.edit[P.frStyle] < 0.5 {
                // como VSCO: al abrir Bordes ya se ve un borde blanco liso en un lienzo cuadrado (✕ lo quita)
                model.edit[P.frStyle] = 1; model.edit[P.frFit] = 2
                model.edit[P.frHue] = 40; model.edit[P.frSat] = 0; model.edit[P.frLum] = 1
            }
        default:
            let ids = EdTools.params[id] ?? []
            open(Focus(title: t.name, items: ids.map { ToolItem(id: $0, label: ParamTable.index[$0].map { ParamTable.defs[$0].label } ?? $0) }))
        }
    }

    // MARK: hojas (Siguiente y Más)

    @ViewBuilder private func sheetView(_ s: EdSheet) -> some View {
        switch s {
        case .next: RowSheet(title: "Guardar y compartir", rows: nextRows)
        case .more: RowSheet(title: "Más", rows: moreRows)
        case .organize: OrganizeSheet(tab: organizeTab)
        case .exportOpts: ExportOptionsSheet(model: model)
        }
    }

    /// Cierra la hoja abierta y abre otra cuando ha terminado de bajar.
    private func switchSheet(_ next: EdSheet) {
        sheet = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { sheet = next }
    }

    private var nextRows: [SheetRow] {
        let sdr = model.exportPNG ? "SDR · PNG" : "SDR · JPG"
        let hdrRec = model.hdrCapable && model.hdrView
        var r: [SheetRow] = []
        let saveSDR = SheetRow(icon: "i-down", title: "Guardar en Fotos", detail: sdr + (hdrRec ? "" : " · recomendado")) {
            sheet = nil; Task { await model.export(hdr: false) }
        }
        if model.hdrCapable {
            let saveHDR = SheetRow(icon: "i-down", title: "Guardar en HDR", detail: "HEIC" + (hdrRec ? " · recomendado" : "")) {
                sheet = nil; Task { await model.export(hdr: true) }
            }
            r += hdrRec ? [saveHDR, saveSDR] : [saveSDR, saveHDR]
        } else {
            r.append(saveSDR)
        }
        r.append(SheetRow(icon: "i-export", title: "Compartir", detail: hdrRec ? "HDR · HEIC" : sdr) {
            sheet = nil; Task { await model.shareCurrent(hdr: hdrRec) }
        })
        r.append(SheetRow(icon: "i-bookmark", title: "Guardar borrador", detail: "Vuelve al Estudio con la edición guardada, sin exportar") {
            sheet = nil; model.close()
        })
        r.append(SheetRow(icon: "i-adjust", title: "Opciones de exportación") { switchSheet(.exportOpts) })
        return r
    }

    private var moreRows: [SheetRow] {
        [
            SheetRow(icon: "i-hist", title: "Historial de ediciones") {
                sheet = nil; open(Focus(title: "Historial", items: [], special: .history))
            },
            SheetRow(icon: "i-menu", title: "Organizar barra de herramientas", detail: "Herramientas, preajustes favoritos y fórmulas") {
                organizeTab = "tools"; switchSheet(.organize)
            },
            SheetRow(icon: "i-export", title: "Opciones de exportación") { switchSheet(.exportOpts) },
            SheetRow(icon: "i-reset", title: "Restablecer todo", destructive: true) { sheet = nil; model.resetAll() },
        ]
    }
}

// MARK: - Modo herramienta (foco)

struct FocusPanel: View {
    @ObservedObject var model: EditorModel
    let focus: Focus
    @Binding var idx: Int
    let mark: Int
    let cancel: () -> Void
    let done: () -> Void
    @State private var fineGrain = false
    @State private var customColor = false
    @State private var moreBorder = false

    private func binding(_ i: Int) -> Binding<Float> {
        Binding(get: { model.shown(i) }, set: { model.setShown(i, $0) })
    }

    private func slider(_ it: ToolItem, label: String?, gradient: [Color]? = nil) -> some View {
        let d = it.def ?? ParamTable.defs[0]
        let i = it.index
        let isHue = d.id.hasSuffix("Hue")
        return WebSlider(value: binding(i), range: d.min...d.max, origin: d.def, hue: isHue && gradient == nil,
                         gradient: gradient, label: label, valueText: formatValue(model.shown(i), d), onEnd: { model.commit() })
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 6) { content }
                    .padding(.horizontal, 26).padding(.top, 8)
            }
            .frame(maxHeight: 340)
            .fixedSize(horizontal: false, vertical: true)
            bar
        }
    }

    private static func subText(_ v: Float) -> String { v == 0 ? "0" : String(format: "%+.1f", v) }

    @ViewBuilder private var content: some View {
        switch focus.special {
        case .strength:
            // intensidad del filtro (0–12, como en VSCO; 12 = filtro completo) y, en los filtros medidos en VSCO, Carácter y Calidez (−6…+6)
            let sup = FilterLibrary.shared.subSupport(model.edit.filterId)
            WebSlider(value: Binding(get: { model.edit.strength * 12 }, set: { model.edit.strength = (($0 * 10).rounded() / 10) / 12 }), range: 0...12, origin: 12,
                      label: sup.char || StyleFXKind.from(model.edit.filterId) != nil || (model.edit.filterId?.hasPrefix("look:dream:") ?? false) ? "Intensidad" : nil,
                      valueText: String(format: "%.1f", model.edit.strength * 12), onEnd: { model.commit() })
            if sup.char {
                WebSlider(value: Binding(get: { model.edit.fChar }, set: { model.edit.fChar = ($0 * 10).rounded() / 10 }), range: -6...6, origin: 0,
                          label: "Carácter", valueText: Self.subText(model.edit.fChar), onEnd: { model.commit() })
            }
            if sup.warm {
                WebSlider(value: Binding(get: { model.edit.fWarm }, set: { model.edit.fWarm = ($0 * 10).rounded() / 10 }), range: -6...6, origin: 0,
                          label: "Calidez", valueText: Self.subText(model.edit.fWarm), onEnd: { model.commit() })
            }
            if StyleFXKind.from(model.edit.filterId) != nil || (model.edit.filterId?.hasPrefix("look:dream:") ?? false) {
                // cuánto desenfoca el look (a 0, nada): en todos los Dream
                WebSlider(value: Binding(get: { model.edit.fxBlur * 100 }, set: { model.edit.fxBlur = $0.rounded() / 100 }), range: 0...100, origin: 100,
                          label: "Desenfoque", valueText: "\(Int((model.edit.fxBlur * 100).rounded()))", onEnd: { model.commit() })
            }
            if let fk = StyleFXKind.from(model.edit.filterId) {
                let pals = StyleFXKind.palettes(model.edit.filterId)
                if !pals.isEmpty { palettesRow(pals) }
                // el sujeto nítido (máscara del sujeto del iPhone)
                WebSlider(value: Binding(get: { model.edit.fxSharp * 100 }, set: { model.edit.fxSharp = $0.rounded() / 100 }), range: 0...100, origin: StyleFXKind.startSharp(model.edit.filterId) * 100,
                          label: "Sujeto nítido", valueText: "\(Int((model.edit.fxSharp * 100).rounded()))", onEnd: { model.commit() })
                if fk == .dream {
                    // las personas como sombras oscuras
                    WebSlider(value: Binding(get: { model.edit.fxSil * 100 }, set: { model.edit.fxSil = $0.rounded() / 100 }), range: 0...100, origin: 0,
                              label: "Silueta", valueText: "\(Int((model.edit.fxSil * 100).rounded()))", onEnd: { model.commit() })
                }
            }
        case .hsl:
            hslContent
        case .curves:
            CurvesPanel(model: model)
        case .split:
            splitContent
        case .frameStyle:
            frameStyleContent
        case .frameColor:
            frameColorContent
        case .layer:
            if let id = focus.layerId { LayerControls(model: model, id: id, onRemove: done) }
        case .brush:
            BrushFocus(model: model, mark: mark)
        case .crop:
            CropPanel(model: model).padding(.horizontal, -26)
        case .grain:
            grainContent
        case .borders:
            bordersContent
        case .double:
            DoubleExposurePanel(model: model, idx: $idx)
        case .history:
            HistoryPanel(model: model).frame(height: 250).padding(.horizontal, -26)
        case .none:
            plainContent
        }
    }

    /// Paletas del look (Dream y el arcoíris de Impreso 70): fichas de color con su nombre.
    private func palettesRow(_ pals: [(String, [String])]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(pals.indices, id: \.self) { k in
                    let on = min(max(model.edit.fxPal, 0), pals.count - 1) == k
                    Button { model.edit.fxPal = k; model.commit() } label: {
                        VStack(spacing: 7) {
                            Circle().fill(LinearGradient(colors: pals[k].1.map { Color(hex: $0) }, startPoint: .top, endPoint: .bottom))
                                .frame(width: 30, height: 30)
                                .overlay(Circle().stroke(Color.white, lineWidth: on ? 2 : 0).padding(-4))
                            Text(pals[k].0).font(.system(size: 11, weight: on ? .semibold : .regular)).foregroundStyle(on ? Color.white : Color.mut)
                                .lineLimit(1).fixedSize()
                        }
                        .frame(minWidth: 48)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 6).padding(.horizontal, 4)
        }
    }

    // MARK: HSL como VSCO: Tono, Saturación y Luminosidad con pistas de color; debajo, la fila de colores

    @ViewBuilder private var hslContent: some View {
        let k = min(max(idx, 0), max(UIData.bands.count - 1, 0))
        let hex = UIData.bands.indices.contains(k) ? UIData.bands[k].color : "#ffffff"
        let h = HexColor.hue(hex)
        let c = Color(hex: hex)
        slider(ToolItem(id: "hslH\(k)", label: "H"), label: "H",
               gradient: [Color(hue: (h - 0.09 + 1).truncatingRemainder(dividingBy: 1), saturation: 0.8, brightness: 0.95), c,
                          Color(hue: (h + 0.09).truncatingRemainder(dividingBy: 1), saturation: 0.8, brightness: 0.95)])
        slider(ToolItem(id: "hslS\(k)", label: "S"), label: "S",
               gradient: [Color(white: 0.55), c])
        slider(ToolItem(id: "hslL\(k)", label: "L"), label: "L",
               gradient: [Color(hue: h, saturation: 0.9, brightness: 0.22), c, Color(hue: h, saturation: 0.25, brightness: 1)])
        HStack(spacing: 0) {
            ForEach(UIData.bands.indices, id: \.self) { j in
                Button { idx = j } label: {
                    Circle().fill(Color(hex: UIData.bands[j].color))
                        .frame(width: 26, height: 26)
                        .overlay(Circle().stroke(Color.white, lineWidth: idx == j ? 2 : 0).padding(-4))
                        .overlay(alignment: .bottom) {
                            if bandChanged(j) { Circle().fill(Color.white).frame(width: 4, height: 4).offset(y: 10) }
                        }
                        .frame(maxWidth: .infinity, minHeight: 46)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 2)
    }

    private func bandChanged(_ j: Int) -> Bool {
        ["H", "S", "L"].contains { c in
            guard let i = ParamTable.index["hsl\(c)\(j)"] else { return false }
            return abs(model.edit[i]) > 1e-4
        }
    }

    // MARK: Tono dividido como VSCO: zona, fila de colores e intensidad (y el tono fino debajo)

    private static let splitColors: [(String, Float)] = [("#e5484d", 0), ("#f5873b", 28), ("#f2c94c", 50), ("#7cc46b", 100),
                                                         ("#3cc4c4", 180), ("#4a7de8", 220), ("#8e5ae0", 270), ("#d94fb0", 320)]

    @ViewBuilder private var splitContent: some View {
        let z = ["sh", "hi"][min(max(idx, 0), 1)]
        let hi = ParamTable.index["\(z)Hue"], si = ParamTable.index["\(z)Sat"]
        let sat = si.map { model.edit[$0] } ?? 0
        let hue = hi.map { model.edit[$0] } ?? 0
        HStack(spacing: 26) {
            ForEach(Array(["Tono de sombras", "Tono de resaltos"].enumerated()), id: \.0) { k, n in
                Button { idx = k } label: {
                    Text(n).font(.system(size: 13, weight: idx == k ? .semibold : .regular))
                        .foregroundStyle(idx == k ? Color.white : Color.mut)
                        .frame(height: 32)
                }
                .buttonStyle(.plain)
            }
        }
        HStack(spacing: 0) {
            Button {
                if let si { model.edit[si] = 0; model.commit() }
            } label: {
                Circle().stroke(Color.mut, lineWidth: 1.5).frame(width: 24, height: 24)
                    .overlay(Rectangle().fill(Color.mut).frame(width: 1.5, height: 26).rotationEffect(.degrees(45)))
                    .overlay(Circle().stroke(Color.white, lineWidth: sat < 0.005 ? 2 : 0).padding(-4))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.plain)
            ForEach(Self.splitColors, id: \.0) { c in
                let on = sat >= 0.005 && abs(Self.hueDist(hue, c.1)) < 6
                Button {
                    guard let hi, let si else { return }
                    model.edit[hi] = c.1
                    if model.edit[si] < 0.005 { model.edit[si] = 0.5 }
                    model.commit()
                } label: {
                    Circle().fill(Color(hex: c.0)).frame(width: 24, height: 24)
                        .overlay(Circle().stroke(Color.white, lineWidth: on ? 2 : 0).padding(-4))
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
        slider(ToolItem(id: "\(z)Sat", label: "Intensidad"), label: "Intensidad")
        slider(ToolItem(id: "\(z)Hue", label: "Tono"), label: "Tono")
    }

    private static func hueDist(_ a: Float, _ b: Float) -> Float {
        var d = (a - b).truncatingRemainder(dividingBy: 360)
        if d > 180 { d -= 360 }
        if d < -180 { d += 360 }
        return d
    }

    // MARK: Bordes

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

    /// Color del borde como VSCO: círculos de color y, debajo, el ajuste fino.
    @ViewBuilder private var frameColorContent: some View {
        HStack(spacing: 18) {
            ForEach(UIData.frColors, id: \.name) { c in
                let on = abs(model.edit[P.frHue] - c.hsl[0]) < 0.6 && abs(model.edit[P.frSat] - c.hsl[1]) < 0.006 && abs(model.edit[P.frLum] - c.hsl[2]) < 0.006
                Button {
                    model.edit[P.frHue] = c.hsl[0]; model.edit[P.frSat] = c.hsl[1]; model.edit[P.frLum] = c.hsl[2]; model.commit()
                } label: {
                    VStack(spacing: 5) {
                        Circle().fill(Color(hue: Double(c.hsl[0]) / 360, saturation: Double(c.hsl[1]) * 0.6, brightness: Double(c.hsl[2])))
                            .frame(width: 30, height: 30)
                            .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))
                            .overlay(Circle().stroke(Color.white, lineWidth: on ? 2 : 0).padding(-4))
                        Text(c.name).font(.system(size: 10.5)).foregroundStyle(on ? Color.white : Color.mut)
                    }
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(.vertical, 4)
        ForEach(focus.items) { it in slider(it, label: it.label) }
    }

    // MARK: Bordes como VSCO: grosor, círculos de color y, debajo, el estilo, el formato y el número de variante

    private static let borderColors: [(String, [Float])] = [("Blanco", [40, 0, 1]), ("Negro", [40, 0, 0]), ("Gris claro", [40, 0, 0.8]),
                                                            ("Gris", [40, 0, 0.5]), ("Crema", [45, 0.3, 0.94]), ("Amarillo", [46, 0.9, 0.6]),
                                                            ("Naranja", [26, 0.9, 0.55])]

    private static func hsl(_ c: [Float]) -> Color {
        let h = Double(c[0]) / 360, s = Double(c[1]), l = Double(c[2])
        let q = l < 0.5 ? l * (1 + s) : l + s - l * s, p = 2 * l - q
        func f(_ t0: Double) -> Double {
            var t = t0; if t < 0 { t += 1 }; if t > 1 { t -= 1 }
            if t < 1 / 6 { return p + (q - p) * 6 * t }
            if t < 1 / 2 { return q }
            if t < 2 / 3 { return p + (q - p) * (2 / 3 - t) * 6 }
            return p
        }
        return Color(red: f(h + 1 / 3), green: f(h), blue: f(h - 1 / 3))
    }

    private func sameColor(_ c: [Float]) -> Bool {
        abs(model.edit[P.frHue] - c[0]) < 0.6 && abs(model.edit[P.frSat] - c[1]) < 0.006 && abs(model.edit[P.frLum] - c[2]) < 0.006
    }

    @ViewBuilder private var bordersContent: some View {
        let st = Int(model.edit[P.frStyle].rounded())
        slider(ToolItem(id: "frThick", label: "Grosor"), label: nil)
        HStack(spacing: 0) {
            Button { withAnimation(.easeOut(duration: 0.2)) { customColor.toggle() } } label: {
                Circle().stroke(Color.soft, lineWidth: 1.4).frame(width: 28, height: 28)
                    .overlay(Icon("i-plus", size: 16, lw: 1.8).foregroundStyle(Color.soft))
                    .overlay(Circle().stroke(Color.white, lineWidth: customColor ? 2 : 0).padding(-4))
                    .frame(maxWidth: .infinity, minHeight: 46)
            }
            .buttonStyle(.plain)
            ForEach(Self.borderColors, id: \.0) { c in
                Button {
                    model.edit[P.frHue] = c.1[0]; model.edit[P.frSat] = c.1[1]; model.edit[P.frLum] = c.1[2]
                    if model.edit[P.frStyle] < 0.5 { model.edit[P.frStyle] = 1 }
                    model.commit()
                } label: {
                    Circle().fill(Self.hsl(c.1)).frame(width: 28, height: 28)
                        .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 1))
                        .overlay(Circle().stroke(Color.white, lineWidth: sameColor(c.1) ? 2 : 0).padding(-4))
                        .frame(maxWidth: .infinity, minHeight: 46)
                }
                .buttonStyle(.plain)
            }
        }
        if customColor {
            slider(ToolItem(id: "frHue", label: "Tono"), label: "Tono")
            slider(ToolItem(id: "frSat", label: "Intensidad"), label: "Intensidad")
            slider(ToolItem(id: "frLum", label: "Brillo"), label: "Brillo")
        }
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(UIData.frVisible.filter { $0 > 0 }, id: \.self) { k in
                    WebPill(title: UIData.frStyles.indices.contains(k) ? UIData.frStyles[k] : "\(k)", on: st == k, height: 34) { pickFrame(k) }
                }
            }
        }
        .padding(.top, 4)
        HStack(spacing: 6) {
            ForEach(Array(["Mantener formato", "Bordes iguales", "Cuadrado"].enumerated()), id: \.0) { k, n in
                WebPill(title: n, on: Int(model.edit[P.frFit].rounded()) == k, height: 34) { model.edit[P.frFit] = Float(k); model.commit() }
            }
            Spacer(minLength: 0)
        }
        if st >= 6 { seedRow("frSeed", title: "Variante") }
        Button { withAnimation(.easeOut(duration: 0.2)) { moreBorder.toggle() } } label: {
            HStack(spacing: 6) {
                Text("Más ajustes").font(.system(size: 13, weight: .semibold))
                Icon("i-chev", size: 14, lw: 2).rotationEffect(.degrees(moreBorder ? 180 : 0))
                Spacer()
            }
            .foregroundStyle(Color.soft).frame(height: 36).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        if moreBorder {
            slider(ToolItem(id: "frRound", label: "Esquinas"), label: "Esquinas")
            slider(ToolItem(id: "frShadow", label: "Sombra"), label: "Sombra")
            if st >= 6 { slider(ToolItem(id: "frRough", label: "Irregularidad"), label: "Irregularidad") }
        }
    }

    /// Semilla con − número + y dado (la «variante» de los marcos irregulares: se puede volver a una que gustó).
    private func seedRow(_ id: String, title: String) -> some View {
        let si = ParamTable.index[id] ?? 0
        return HStack(spacing: 14) {
            Text(title).font(.system(size: 12.5)).foregroundStyle(Color.mut)
            Spacer()
            Button { model.edit[si] = max(0, model.edit[si] - 1); model.commit() } label: { Icon("i-minus", size: 20).frame(width: 36, height: 40) }
            Text(String(format: "%.0f", model.edit[si])).font(.system(size: 15, weight: .semibold)).monospacedDigit().frame(minWidth: 48)
            Button { model.edit[si] = min(9999, model.edit[si] + 1); model.commit() } label: { Icon("i-plus", size: 20).frame(width: 36, height: 40) }
            Button { model.edit[si] = Float(Int.random(in: 1...9999)); model.commit() } label: { Icon("i-dice", size: 22).frame(width: 40, height: 40) }
        }
        .foregroundStyle(Color.soft)
        .frame(height: 44)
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

    // MARK: Grano: cantidad, tamaño, nitidez y color; los tipos; y el ajuste fino

    /// Como VSCO: Intensidad, Tamaño y Color a la vista; Nitidez, los tipos de grano y el resto en «Ajustes avanzados».
    @ViewBuilder private var grainContent: some View {
        slider(ToolItem(id: "grain", label: "Intensidad"), label: "Intensidad")
        slider(ToolItem(id: "grainSize", label: "Tamaño"), label: "Tamaño")
        slider(ToolItem(id: "grainColor", label: "Color"), label: "Color")
        Button { withAnimation(.easeOut(duration: 0.2)) { fineGrain.toggle() } } label: {
            HStack(spacing: 6) {
                Text("Ajustes avanzados").font(.system(size: 13, weight: .semibold))
                Icon("i-chev", size: 14, lw: 2).rotationEffect(.degrees(fineGrain ? 180 : 0))
                Spacer()
            }
            .foregroundStyle(Color.soft).frame(height: 36).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        if fineGrain {
            slider(ToolItem(id: "grainRough", label: "Nitidez"), label: "Nitidez")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(UIData.grainTypes) { gt in
                        WebPill(title: gt.name, on: false, height: 34) { model.applyGrainType(gt) }
                    }
                }
            }
            .padding(.vertical, 4)
            ForEach(ParamTable.group("Grano avanzado").map { ToolItem(id: $0.def.id, label: $0.def.label) }) { it in slider(it, label: it.label) }
        }
    }

    // MARK: deslizadores sueltos (con sus opciones y semilla)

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

    // MARK: barra ✕ · ● nombre · ✓ (el nombre abre «Restablecer»)

    private var bar: some View {
        HStack {
            Button(action: cancel) { Icon("i-x", size: 26, lw: 1.7).frame(width: 52, height: 52) }
                .foregroundStyle(.white)
            Spacer()
            Menu {
                Button(role: .destructive) { reset() } label: {
                    Label(focus.special == .history ? "Restablecer todo" : "Restablecer", systemImage: "arrow.counterclockwise")
                }
            } label: {
                HStack(spacing: 8) {
                    Circle().fill(modified ? Color.white : Color.clear)
                        .overlay(Circle().stroke(Color.white.opacity(modified ? 0 : 0.5), lineWidth: 1.2))
                        .frame(width: 7, height: 7)
                    Text(focus.title).font(.system(size: 14, weight: .semibold)).lineLimit(1)
                }
                .padding(.horizontal, 16).frame(height: 36)
                .background(Color.raise2, in: Capsule())
                .foregroundStyle(Color.txt)
            }
            Spacer()
            Button(action: done) { Icon("i-check", size: 26, lw: 1.7).frame(width: 52, height: 52) }
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 6)
        .frame(height: 60)
    }

    private func ids(_ list: [String]) -> Bool {
        list.contains { id in
            guard let i = ParamTable.index[id] else { return false }
            return abs(model.shown(i) - ParamTable.defs[i].def) > 1e-4
        }
    }

    /// ¿Está tocado lo que enseña el foco? (el punto del nombre)
    private var modified: Bool {
        switch focus.special {
        case .strength: return abs(model.edit.strength - 1) > 1e-3 || model.edit.fChar != 0 || model.edit.fWarm != 0 || model.edit.fxSil != 0 || model.edit.fxBlur != 1 || model.edit.fxSharp != StyleFXKind.startSharp(model.edit.filterId) || model.edit.fxPal != 0
        case .curves: return !model.edit.curves.isIdentity
        case .crop: return !model.edit.geo.isIdentity
        case .hsl: return ids(EdTools.hslIds)
        case .split: return ids(EdTools.splitIds)
        case .grain: return ids(EdTools.grainIds)
        case .brush: return model.maskHasStrokes
        case .history: return model.canUndo
        case .frameStyle: return ids(["frStyle", "frThick", "frFit"])
        case .frameColor: return ids(["frHue", "frSat", "frLum"])
        case .borders: return FrameCanvas.isOn(model.edit)
        case .double: return !model.takes.isEmpty
        case .layer: return true
        case .none: return ids(focus.items.map(\.id) + [focus.options?.id].compactMap { $0 })
        }
    }

    /// Restablece lo que enseña el foco.
    private func reset() {
        switch focus.special {
        case .strength:
            model.edit.strength = 1
            model.edit.fChar = 0
            model.edit.fWarm = 0
            model.edit.fxSil = 0
            model.edit.fxBlur = 1
            model.edit.fxSharp = StyleFXKind.startSharp(model.edit.filterId)
            model.edit.fxPal = 0
        case .hsl:
            for c in ["H", "S", "L"] { if let i = ParamTable.index["hsl\(c)\(idx)"] { model.edit[i] = 0 } }
        case .curves:
            model.edit.curves = CurveSet()
        case .split:
            let z = ["sh", "hi"][min(max(idx, 0), 1)]
            for id in ["\(z)Hue", "\(z)Sat"] { if let i = ParamTable.index[id] { model.edit[i] = ParamTable.defs[i].def } }
        case .crop:
            model.edit.geo = Geometry()
        case .grain:
            model.reset(EdTools.grainIds); return
        case .brush:
            model.clearMask(); return
        case .history:
            model.resetAll(); return
        case .double:
            for t in model.takes { model.updateTake(t.id) { $0.x = 0; $0.y = 0; $0.s = 0; $0.rot = 0; $0.mono = false } }
            model.setTakeMode(15); return
        case .borders:
            for id in EdTools.borderIds { if let i = ParamTable.index[id] { model.edit[i] = ParamTable.defs[i].def } }
        case .layer:
            return
        default:
            var ids = focus.items.map { $0.id }
            if let o = focus.options { ids.append(o.id) }
            if focus.special == .frameStyle { ids += ["frStyle", "frFit"] }
            for id in ids { if let i = ParamTable.index[id] { model.setShown(i, ParamTable.defs[i].def) } }
        }
        model.commit()
    }
}

/// Sub y sobreexposición como en VSCO: tamaño del pincel con deshacer / rehacer y dos interruptores, Subexponer y Sobreexponer.
/// Mientras está abierto, un dedo pinta sobre la foto (se ve el círculo del pincel) y dos la amplían y la mueven.
struct BrushFocus: View {
    @ObservedObject var model: EditorModel
    let mark: Int

    var body: some View {
        HStack(spacing: 2) {
            WebSlider(value: $model.brushSize, range: 0...1, label: "Tamaño")
            Button { model.undo() } label: { Icon("i-undo", size: 22, lw: 1.5).frame(width: 42, height: 44) }
                .disabled(model.historyIndex <= mark).opacity(model.historyIndex <= mark ? 0.3 : 1)
            Button { model.redo() } label: { Icon("i-redo", size: 22, lw: 1.5).frame(width: 42, height: 44) }
                .disabled(!model.canRedo).opacity(model.canRedo ? 1 : 0.3)
        }
        .foregroundStyle(Color.txt)
        HStack(spacing: 0) {
            toggle("Subexponer", .dark)
            toggle("Sobreexponer", .light)
        }
        .padding(.top, 8).padding(.bottom, 4)
    }

    private func toggle(_ title: String, _ mode: BrushMask.Mode) -> some View {
        let on = model.brushMode == mode
        return Button { model.brushMode = mode } label: {
            VStack(spacing: 8) {
                ZStack(alignment: on ? .trailing : .leading) {
                    Capsule().fill(on ? Color(white: 0.55) : Color(white: 0.22)).frame(width: 46, height: 26)
                    Circle().fill(on ? Color.white : Color(white: 0.36))
                        .overlay(Circle().stroke(Color.black.opacity(0.35), lineWidth: 1))
                        .frame(width: 24, height: 24).padding(.horizontal, 1)
                }
                .frame(width: 46, height: 26)
                Text(title).font(.system(size: 12.5)).foregroundStyle(on ? Color.txt : Color.dim)
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Filtros (la propia foto con cada filtro)

struct FilterStrip: View {
    @ObservedObject var model: EditorModel
    @ObservedObject private var prefs = EditorPrefs.shared
    let cat: String
    var bare = false            // solo las miniaturas, para meterlas dentro de otra tira (Dream)
    let openStrength: (String) -> Void

    private var groups: [PresetCatalog.Group] {
        if cat == "fav" {
            return [PresetCatalog.Group(id: "fav", title: "Favoritos", entries: prefs.favorites.compactMap { PresetCatalog.entry($0) })]
        }
        if cat == "used" {
            return [PresetCatalog.Group(id: "used", title: "Más usados", entries: prefs.mostUsed.compactMap { PresetCatalog.entry($0) })]
        }
        return PresetCatalog.groups(cat)
    }

    var body: some View {
        if bare {
            tiles
        } else {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .center, spacing: 6) { tiles }
                        .padding(.leading, 12).padding(.trailing, 18)
                }
                .onAppear { if let f = model.edit.filterId { proxy.scrollTo(f, anchor: .center) } }
            }
        }
    }

    @ViewBuilder private var tiles: some View {
        tile(PresetCatalog.Entry(fid: nil, name: "Ninguno", colors: ["#2a2a2e", "#55555c"]))
        let gs = groups
        ForEach(gs) { g in
            if gs.count > 1 || cat == "dream" { VerticalHeader(text: g.title) }
            ForEach(g.entries) { e in tile(e) }
        }
    }

    private func tile(_ e: PresetCatalog.Entry) -> some View {
        let on = model.edit.filterId == e.fid
        return Button {
            if on, e.fid != nil { openStrength(e.name) }
            else { model.pickFilter(e.fid) }
        } label: {
            PresetTile(name: e.name, image: model.thumb(e.fid), colors: e.colors, on: on, fav: cat != "fav" && prefs.isFav(e.fid))
        }
        .buttonStyle(.plain)
        .contextMenu {
            if let f = e.fid {
                Button { prefs.toggleFav(f) } label: {
                    prefs.isFav(f) ? Label("Quitar de favoritos", systemImage: "star.slash") : Label("Añadir a favoritos", systemImage: "star")
                }
            }
        }
        .task { await model.loadThumb(e.fid) }
        .id(e.fid ?? "none")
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
            out.append(Row(id: "filter", icon: "i-filters", title: LookLibrary.displayName(f), value: String(format: "%.1f", e.strength * 12)) {
                model.edit.filterId = nil; model.edit.fChar = 0; model.edit.fWarm = 0; model.edit.fxSil = 0; model.edit.fxBlur = 1; model.edit.fxSharp = 0; model.edit.fxPal = 0; model.commit()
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
        if Features.brush && model.maskHasStrokes {
            out.append(Row(id: "brush", icon: "i-brush", title: "Sub y sobreexposición", value: "") { model.clearMask() })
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
            out.append(Row(id: "geo", icon: "i-crop", title: "Ajustar", value: parts.joined(separator: " · ")) { model.edit.geo = Geometry(); model.commit() })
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
                 : "JPG en Display P3. El HDR se guarda en HEIC, algo más comprimido para que no pese tanto.")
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
