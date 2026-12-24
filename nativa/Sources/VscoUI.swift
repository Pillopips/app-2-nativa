import SwiftUI

// MARK: - Preferencias del editor: favoritos de Preajustes y orden de Herramientas (se recuerdan)

@MainActor
final class EditorPrefs: ObservableObject {
    static let shared = EditorPrefs()
    @Published private(set) var favorites: [String]
    @Published private(set) var toolOrder: [String]
    /// Veces que se ha guardado una foto con cada filtro. La primera vez se cuenta lo que ya hay en la galería.
    @Published private(set) var uses: [String: Int]

    init() {
        if let u = UserDefaults.standard.dictionary(forKey: "ed.uses") as? [String: Int] {
            uses = u
        } else {
            let u = Library.shared.items.compactMap { $0.edit.filterId }.reduce(into: [String: Int]()) { $0[$1, default: 0] += 1 }
            uses = u
            UserDefaults.standard.set(u, forKey: "ed.uses")
        }
        favorites = Self.renew(UserDefaults.standard.stringArray(forKey: "ed.favs") ?? [])
        var saved = UserDefaults.standard.stringArray(forKey: "ed.tools2") ?? []
        // Tono se separó en 4 herramientas: van donde estaba Tono en la barra del usuario
        if let i = saved.firstIndex(of: "tone") { saved.replaceSubrange(i...i, with: ["highlights", "shadows", "whites", "blacks"]) }
        var o = saved.filter { EdTools.tool($0) != nil }
        // herramientas nuevas: entran en su sitio de fábrica
        for (k, id) in EdTools.all.map(\.id).enumerated() where !o.contains(id) { o.insert(id, at: min(k, o.count)) }
        toolOrder = o
    }

    func isFav(_ id: String?) -> Bool { id.map { favorites.contains($0) } ?? false }

    func toggleFav(_ id: String) {
        if let i = favorites.firstIndex(of: id) { favorites.remove(at: i) } else { favorites.append(id) }
        UserDefaults.standard.set(favorites, forKey: "ed.favs")
    }

    /// Los filtros que más se usan, de más a menos (como mucho 20).
    var mostUsed: [String] {
        let order = uses.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }
        return Array(Self.renew(order.map { $0.key }).prefix(20))
    }

    /// Los looks retirados salen de las listas y los renovados pasan a su versión nueva (sin repetir).
    private static func renew(_ ids: [String]) -> [String] {
        var seen = Set<String>()
        return ids.compactMap { LookLibrary.current($0) }.filter { seen.insert($0).inserted }
    }

    func countUse(_ id: String) {
        uses[id, default: 0] += 1
        UserDefaults.standard.set(uses, forKey: "ed.uses")
    }

    func moveFavs(_ from: IndexSet, _ to: Int) {
        favorites.move(fromOffsets: from, toOffset: to)
        UserDefaults.standard.set(favorites, forKey: "ed.favs")
    }

    func moveTools(_ from: IndexSet, _ to: Int) {
        var o = visibleTools.map(\.id)
        o.move(fromOffsets: from, toOffset: to)
        toolOrder = o + toolOrder.filter { !o.contains($0) }
        UserDefaults.standard.set(toolOrder, forKey: "ed.tools2")
    }

    func resetTools() {
        toolOrder = EdTools.all.map(\.id)
        UserDefaults.standard.removeObject(forKey: "ed.tools2")
    }

    var visibleTools: [EdTool] { toolOrder.compactMap(EdTools.tool).filter { $0.id != "brush" || Features.brush } }
}

// MARK: - Herramientas (como la fila de VSCO)

struct EdTool: Identifiable {
    let id: String
    let name: String
    let icon: String
}

enum EdTools {
    static let all: [EdTool] = [
        EdTool(id: "crop", name: "Ajustar", icon: "i-crop"),
        EdTool(id: "double", name: "Doble exposición", icon: "i-layers"),
        EdTool(id: "exposure", name: "Exposición", icon: "t-exp"),
        EdTool(id: "contrast", name: "Contraste", icon: "t-contrast"),
        EdTool(id: "sharpen", name: "Afilar", icon: "t-sharp"),
        EdTool(id: "clarity", name: "Claridad", icon: "t-clar"),
        EdTool(id: "saturation", name: "Saturación", icon: "t-sat"),
        EdTool(id: "vibrance", name: "Vibrance", icon: "t-vib"),
        EdTool(id: "highlights", name: "Altas luces", icon: "t-high"),      // Tono separado como en VSCO: una herramienta por ajuste
        EdTool(id: "shadows", name: "Sombras", icon: "t-shadows"),
        EdTool(id: "whites", name: "Blancos", icon: "t-whites"),
        EdTool(id: "blacks", name: "Negros", icon: "t-blacks"),
        EdTool(id: "moon", name: "Luna", icon: "t-moon"),
        EdTool(id: "wb", name: "Balance de blancos", icon: "t-temp"),
        EdTool(id: "skin", name: "Tono de piel", icon: "t-skin"),
        EdTool(id: "vignette", name: "Estampa", icon: "t-vig"),
        EdTool(id: "grain", name: "Grano", icon: "i-grain"),
        EdTool(id: "fade", name: "Descoloración", icon: "t-fade"),
        EdTool(id: "rolloff", name: "Suavizar luces", icon: "t-roll"),
        EdTool(id: "split", name: "Tono dividido", icon: "t-split"),
        EdTool(id: "borders", name: "Bordes", icon: "i-frame"),
        EdTool(id: "hsl", name: "HSL", icon: "t-hsl"),
        EdTool(id: "curves", name: "Curvas", icon: "i-curves"),
        EdTool(id: "brush", name: "Sub y sobreexposición", icon: "i-brush"),
    ]

    static func tool(_ id: String) -> EdTool? { all.first { $0.id == id } }

    static let grainIds: [String] = ParamTable.group("Grano").map { $0.def.id } + ParamTable.group("Grano avanzado").map { $0.def.id }
    static let splitIds = ["shHue", "shSat", "midHue", "midSat", "hiHue", "hiSat"]
    static let hslIds: [String] = ParamTable.defs.map(\.id).filter { $0.hasPrefix("hsl") }
    static let borderIds = ["frStyle", "frThick", "frFit", "frHue", "frSat", "frLum", "frRound", "frShadow", "frRough", "frSeed"]

    /// Ajustes que mueve cada herramienta.
    static let params: [String: [String]] = [
        "exposure": ["exposure"], "contrast": ["contrast"], "sharpen": ["sharpen"], "clarity": ["clarity"],
        "saturation": ["saturation"], "vibrance": ["vibrance"], "highlights": ["highlights"], "shadows": ["shadows"], "whites": ["whites"], "blacks": ["blacks"],
        "wb": ["temp", "tint"], "skin": ["skin", "skinRange"], "vignette": ["vignette"], "fade": ["fade"], "rolloff": ["rolloff"],
        "grain": grainIds, "split": splitIds, "hsl": hslIds, "borders": borderIds,
    ]

    /// Todo lo de la pestaña Herramientas (para el punto de la barra de abajo).
    static var allParams: [String] { params.values.flatMap { $0 } }
}

/// Herramienta de la fila (como VSCO): icono de trazo sin círculo, nombre debajo y un punto si está tocada.
struct VscoToolCell: View {
    let icon: String
    let label: String
    let modified: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Icon(icon, size: 28, lw: 1.35)
                    .foregroundStyle(modified ? Color.white : Color.soft)
                    .overlay(alignment: .topTrailing) {
                        if modified { Circle().fill(Color.white).frame(width: 5, height: 5).offset(x: 6, y: -3) }
                    }
                Text(label)
                    .font(.system(size: 10.5, weight: modified ? .medium : .regular))
                    .foregroundStyle(modified ? Color.txt : Color.mut)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(width: 76, height: 28, alignment: .top)
            }
            .frame(width: 76, height: 84)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Pestañas de texto (como las categorías de VSCO): la elegida en blanco y en negrita.
struct TextTabs: View {
    let items: [(String, String)]
    let sel: String
    var center = false
    let pick: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 22) {
                ForEach(items, id: \.0) { it in
                    Button { pick(it.0) } label: {
                        Text(it.1)
                            .font(.system(size: 13, weight: sel == it.0 ? .semibold : .regular))
                            .foregroundStyle(sel == it.0 ? Color.white : Color.mut)
                            .frame(height: 32)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .frame(minWidth: center ? UIScreen.main.bounds.width : nil)
        }
        .frame(height: 32)
    }
}

// MARK: - Colores

enum HexColor {
    static func rgb(_ s: String) -> (Double, Double, Double) {
        var h = s.trimmingCharacters(in: .whitespaces)
        if h.hasPrefix("#") { h.removeFirst() }
        if h.count == 3 { h = h.map { "\($0)\($0)" }.joined() }
        guard h.count >= 6, let v = UInt32(h.prefix(6), radix: 16) else { return (0.5, 0.5, 0.5) }
        return (Double((v >> 16) & 255) / 255, Double((v >> 8) & 255) / 255, Double(v & 255) / 255)
    }

    static func luma(_ s: String) -> Double {
        let c = rgb(s)
        return 0.299 * c.0 + 0.587 * c.1 + 0.114 * c.2
    }

    /// Tono 0…1 del color.
    static func hue(_ s: String) -> Double {
        let (r, g, b) = rgb(s)
        let mx = max(r, g, b), mn = min(r, g, b), d = mx - mn
        guard d > 1e-6 else { return 0 }
        var h: Double
        if mx == r { h = (g - b) / d } else if mx == g { h = (b - r) / d + 2 } else { h = (r - g) / d + 4 }
        h /= 6
        return h < 0 ? h + 1 : h
    }
}

// MARK: - Miniaturas de Preajustes y Fórmulas

/// Preajuste como en VSCO: la foto con el filtro y debajo su nombre sobre el color del filtro.
struct PresetTile: View {
    let name: String
    let image: UIImage?
    let colors: [String]
    let on: Bool
    var fav = false

    var body: some View {
        let band = colors.first ?? "#3a3a40"
        VStack(spacing: 0) {
            ZStack {
                if let im = image {
                    Image(uiImage: im).resizable().scaledToFill()
                } else {
                    LinearGradient(colors: colors.map { Color(hex: $0) }, startPoint: .topLeading, endPoint: .bottomTrailing)
                }
                if on {
                    Color.black.opacity(0.28)
                    Icon("i-adjust", size: 24, lw: 1.8).foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.5), radius: 3, y: 1)
                }
            }
            .frame(width: 70, height: 70)
            .clipped()
            Text(name)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(HexColor.luma(band) > 0.62 ? Color.black.opacity(0.85) : Color.white)
                .lineLimit(1).minimumScaleFactor(0.6)
                .padding(.horizontal, 4)
                .frame(width: 70, height: 22)
                .background(Color(hex: band))
        }
        .clipShape(RoundedRectangle(cornerRadius: 3))
        .overlay(alignment: .topTrailing) {
            if fav {
                Image(systemName: "star.fill").font(.system(size: 9, weight: .bold)).foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.6), radius: 2).padding(4)
            }
        }
    }
}

/// Fórmula: miniatura partida (antes | después) y su nombre.
struct FormulaTile: View {
    let look: OwnLook
    var side: CGFloat = 70
    var showName = true
    @ObservedObject private var store = OwnLookStore.shared

    var body: some View {
        VStack(spacing: 5) {
            ZStack {
                if let im = store.thumb(look.id) {
                    Image(uiImage: im).resizable().scaledToFill()
                } else {
                    LinearGradient(colors: [Color(hex: "#3a3a40"), Color(hex: "#7c7c84")], startPoint: .topLeading, endPoint: .bottomTrailing)
                    Text(String(look.name.prefix(2)).uppercased()).font(.system(size: 18, weight: .bold)).foregroundStyle(.white.opacity(0.85))
                }
            }
            .frame(width: side, height: side)
            .clipShape(RoundedRectangle(cornerRadius: 3))
            if showName { Text(look.name).font(.system(size: 10.5)).foregroundStyle(Color.soft).lineLimit(1).frame(width: side) }
        }
        .id(store.thumbTick)
    }
}

/// «+»: guarda la edición actual como fórmula.
struct NewFormulaTile: View {
    var side: CGFloat = 70
    var title = "Nueva"

    var body: some View {
        VStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 3)
                .strokeBorder(Color.mut, style: StrokeStyle(lineWidth: 1.3, dash: [4, 3]))
                .frame(width: side, height: side)
                .overlay(Icon("i-plus", size: 26, lw: 1.6).foregroundStyle(Color.soft))
            Text(title).font(.system(size: 10.5)).foregroundStyle(Color.soft).lineLimit(1).frame(width: side)
        }
    }
}

// MARK: - Hoja de filas (Siguiente, Más)

struct SheetRow: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    var detail: String? = nil
    var destructive = false
    var enabled = true
    let action: () -> Void
}

struct RowSheet: View {
    let title: String
    let rows: [SheetRow]
    @Environment(\.dismiss) private var dismiss

    private var sheetHeight: CGFloat {
        let n = CGFloat(rows.count)
        return 136 + n * 56
    }

    private func row(_ r: SheetRow) -> some View {
        let tint: Color = r.destructive ? Color(hex: "#ff7b72") : Color.txt
        return Button(action: r.action) {
            HStack(spacing: 16) {
                Icon(r.icon, size: 23, lw: 1.5)
                VStack(alignment: .leading, spacing: 2) {
                    Text(r.title).font(.system(size: 15.5, weight: .semibold))
                    if let d = r.detail { Text(d).font(.system(size: 12)).foregroundStyle(Color.mut) }
                }
                Spacer()
            }
            .foregroundStyle(tint)
            .padding(.horizontal, 22)
            .frame(height: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!r.enabled)
        .opacity(r.enabled ? 1 : 0.4)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.system(size: 18, weight: .bold)).foregroundStyle(Color.txt)
                .padding(.horizontal, 22).padding(.bottom, 10)
            ForEach(rows) { r in row(r) }
            Button("Cerrar") { dismiss() }
                .font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.mut)
                .frame(maxWidth: .infinity).frame(height: 46)
        }
        .padding(.top, 26)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color(hex: "#171719").ignoresSafeArea())
        .presentationDetents([.height(sheetHeight)])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Catálogo de preajustes (las mismas categorías de siempre)

enum PresetCatalog {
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

    private static func looks(_ key: String) -> [Entry] {
        (LookLibrary.all[key] ?? []).filter { $0.old != true }.map { Entry(fid: LookLibrary.id(key, $0.name), name: $0.title, colors: $0.c) }
    }

    static func groups(_ cat: String) -> [Group] {
        let lib = FilterLibrary.shared
        let real = Group(id: "real", title: "Copias exactas", entries: lib.filters.filter { $0.custom == true }.map { Entry(fid: $0.id, name: $0.name, colors: $0.c) })
        let film = Group(id: "film", title: "Película analógica", entries: looks("film"))
        let trend = Group(id: "trend", title: "Tendencia", entries: looks("trend"))
        let look = Group(id: "look", title: "Looks", entries: looks("looks"))
        // los filtros con Carácter y Calidez van los primeros (y salen de su colección para no repetirse)
        let subSet = Set(lib.subIds)
        let sub: [Group] = lib.subIds.isEmpty ? [] : [Group(id: "sub", title: "Carácter y Calidez", entries: lib.subIds.compactMap { id in
            lib.filters.first { $0.id == id }.map { Entry(fid: $0.id, name: $0.name, colors: $0.c) }
        })]
        let vsco = lib.collections.filter { $0 != "Copias exactas" }.map { col in
            Group(id: col, title: col, entries: lib.filters.filter { $0.col == col && !subSet.contains($0.id) }.map { Entry(fid: $0.id, name: $0.name, colors: $0.c) })
        }.filter { !$0.entries.isEmpty }
        switch cat {
        case "real": return [real]
        case "film": return [film]
        case "trend": return [trend]
        case "look": return [look]
        case "vsco": return sub + vsco
        case "every": return sub + [real] + vsco + [film, trend, look]
        case "dream":
            func only(_ p: String) -> [Entry] { StyleFXKind.entries.filter { $0.0.hasPrefix(p) }.map { Entry(fid: $0.0, name: $0.1, colors: $0.2) } }
            return [Group(id: "fx-dream", title: "Dream", entries: only("fx:dream")), Group(id: "fx-imp", title: "Impreso", entries: only("fx:impreso"))]
        default: return sub + [real, film, trend, look]
        }
    }

    /// En qué categoría sale un look retirado cuando la foto abierta lo lleva puesto.
    static func home(_ fid: String) -> String? {
        if fid.hasPrefix("fx:") || fid.hasPrefix("look:dream:") { return "dream" }
        if fid.hasPrefix("look:looks:") { return "look" }
        return fid.hasPrefix("look:") ? String(fid.dropFirst(5).prefix { $0 != ":" }) : nil
    }

    static func entry(_ fid: String) -> Entry? {
        for g in groups("every") { if let e = g.entries.first(where: { $0.fid == fid }) { return e } }
        if let l = LookLibrary.look(for: fid) { return Entry(fid: fid, name: l.title, colors: l.c) }
        if let f = StyleFXKind.entries.first(where: { $0.0 == fid }) { return Entry(fid: fid, name: f.1, colors: f.2) }
        return nil
    }
}

// MARK: - Organizar (Preajustes con estrella, orden de Herramientas, orden y borrado de Fórmulas)

struct OrganizeSheet: View {
    @ObservedObject private var prefs = EditorPrefs.shared
    @ObservedObject private var looks = OwnLookStore.shared
    @State var tab: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Organizar").font(.system(size: 20, weight: .bold)).foregroundStyle(Color.txt)
                Spacer()
                Button("Listo") { dismiss() }.font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.txt)
            }
            .padding(.horizontal, 20).padding(.top, 22).padding(.bottom, 4)
            TextTabs(items: [("presets", "Preajustes"), ("tools", "Herramientas"), ("formulas", "Fórmulas")], sel: tab) { tab = $0 }
            Divider().overlay(Color.white.opacity(0.08))
            switch tab {
            case "tools": toolsList
            case "formulas": formulasList
            default: presetsList
            }
        }
        .background(Color(hex: "#171719").ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private func styled<C: View>(_ c: C) -> some View {
        c.listStyle(.plain).scrollContentBackground(.hidden).background(Color(hex: "#171719"))
    }

    private var presetsList: some View {
        styled(List {
            if !prefs.favorites.isEmpty {
                Section {
                    ForEach(prefs.favorites, id: \.self) { fid in
                        if let e = PresetCatalog.entry(fid) { presetRow(e) }
                    }
                    .onMove { prefs.moveFavs($0, $1) }
                } header: { header("Favoritos") }
            }
            ForEach(PresetCatalog.groups("every")) { g in
                Section { ForEach(g.entries) { e in presetRow(e) } } header: { header(g.title) }
            }
        })
    }

    private func header(_ t: String) -> some View {
        Text(t.uppercased()).font(.system(size: 11, weight: .semibold)).tracking(0.5).foregroundStyle(Color.mut)
    }

    private func presetRow(_ e: PresetCatalog.Entry) -> some View {
        let fav = prefs.isFav(e.fid)
        return HStack(spacing: 12) {
            Text(e.name).font(.system(size: 11, weight: .bold))
                .foregroundStyle(HexColor.luma(e.colors.first ?? "#333") > 0.62 ? Color.black.opacity(0.85) : Color.white)
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(width: 46, height: 24)
                .background(Color(hex: e.colors.first ?? "#3a3a40"), in: RoundedRectangle(cornerRadius: 3))
            Text(e.name).font(.system(size: 14)).foregroundStyle(Color.txt).lineLimit(1)
            Spacer()
            Button { if let f = e.fid { prefs.toggleFav(f) } } label: {
                Image(systemName: fav ? "star.fill" : "star").font(.system(size: 17))
                    .foregroundStyle(fav ? Color.white : Color.dim).frame(width: 40, height: 36)
            }
            .buttonStyle(.plain)
        }
        .listRowBackground(Color(hex: "#171719"))
        .listRowSeparatorTint(Color.white.opacity(0.07))
    }

    private var toolsList: some View {
        VStack(spacing: 0) {
            styled(List {
                ForEach(prefs.visibleTools) { t in
                    HStack(spacing: 14) {
                        Icon(t.icon, size: 22, lw: 1.5).foregroundStyle(Color.soft)
                        Text(t.name).font(.system(size: 14.5)).foregroundStyle(Color.txt)
                    }
                    .listRowBackground(Color(hex: "#171719"))
                    .listRowSeparatorTint(Color.white.opacity(0.07))
                }
                .onMove { prefs.moveTools($0, $1) }
            }
            .environment(\.editMode, .constant(.active)))
            Button("Orden de fábrica") { prefs.resetTools() }
                .font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.mut)
                .frame(height: 46)
        }
    }

    private var formulasList: some View {
        Group {
            if looks.looks.isEmpty {
                Text("Todavía no tienes fórmulas. En el editor, Fórmulas → «+» guarda la edición de la foto.")
                    .font(.system(size: 13.5)).foregroundStyle(Color.mut).multilineTextAlignment(.center)
                    .padding(30).frame(maxHeight: .infinity, alignment: .top)
            } else {
                styled(List {
                    ForEach(looks.looks) { l in
                        HStack(spacing: 12) {
                            FormulaTile(look: l, side: 40, showName: false)
                            Text(l.name).font(.system(size: 14.5)).foregroundStyle(Color.txt)
                        }
                        .listRowBackground(Color(hex: "#171719"))
                        .listRowSeparatorTint(Color.white.opacity(0.07))
                    }
                    .onMove { looks.move($0, $1) }
                    .onDelete { idx in
                        let ids = idx.map { looks.looks[$0].id }
                        for id in ids { looks.remove(id) }
                    }
                }
                .environment(\.editMode, .constant(.active)))
            }
        }
    }
}
