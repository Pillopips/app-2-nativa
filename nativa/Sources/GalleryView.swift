import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// Documento de la copia de seguridad para el exportador de archivos.
struct BackupFile: FileDocument {
    static var readableContentTypes: [UTType] { [UTType(filenameExtension: "efotos") ?? .data, .data] }
    let url: URL
    init(url: URL) { self.url = url }
    init(configuration: ReadConfiguration) throws { throw CocoaError(.fileReadUnsupportedScheme) }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { try FileWrapper(url: url, options: .immediate) }
}

/// Hoja de compartir de iOS.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

/// Galería de la app (como el «Estudio» de VSCO): ☰ · Estudio · + arriba y las fotos en dos columnas.
/// Tocar una foto la selecciona (otro toque la quita; al quitar la última se sale solo) → abajo ✕ · Compartir · Guardar · ⋯
/// y, flotando, «Fórmulas» (y «Editar» con una sola foto). Mantener pulsada una foto la muestra a pantalla completa.
/// Las fotos editadas llevan un botón que abre el editor directamente.
struct GalleryView: View {
    @ObservedObject var model: EditorModel
    @ObservedObject var library = Library.shared
    @ObservedObject var looks = OwnLookStore.shared
    @State private var picks: [PhotosPickerItem] = []
    @State private var selecting = false
    @State private var autoSel = false           // se entró tocando una foto: al quitar la última se sale solo
    @State private var selected: [UUID] = []
    @State private var askDelete = false
    @State private var showFormulas = false
    @State private var askFormula = false
    @State private var formulaName = ""
    @State private var backupURL: URL?
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var showCamera = false
    // vista previa al mantener pulsado
    @GestureState private var held: UUID?
    @State private var pvId: UUID?
    @State private var pvImage: UIImage?
    @State private var swallowTap = false

    private var sorted: [LibraryItem] { library.items.sorted { $0.added > $1.added } }

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                header
                if library.items.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Icon("i-grid", size: 44, lw: 1.1).foregroundStyle(Color.mut)
                        Text("Aquí aparecerán tus fotos").font(.system(size: 17, weight: .semibold)).foregroundStyle(Color.txt)
                        Text("Toca el botón + para añadir una. Se guardará con sus ajustes para que puedas volver a retocarla cuando quieras.")
                            .font(.system(size: 13.5)).foregroundStyle(Color.mut)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .frame(maxWidth: .infinity)
                    Spacer(); Spacer()
                } else {
                    ScrollView {
                        let n = library.items.count
                        Text("\(n) foto\(n == 1 ? "" : "s") · \(ByteCountFormatter.string(fromByteCount: library.totalBytes, countStyle: .file)) en este dispositivo")
                            .font(.system(size: 11.5)).foregroundStyle(Color.dim)
                            .frame(maxWidth: .infinity).padding(.bottom, 8)
                        // rejilla como la de VSCO: cada foto entera, en dos columnas que se van llenando por la más corta
                        let cols = columns()
                        HStack(alignment: .top, spacing: 3) {
                            ForEach(0..<cols.count, id: \.self) { c in
                                LazyVStack(spacing: 3) { ForEach(cols[c]) { it in cell(it) } }
                            }
                        }
                        .padding(.horizontal, 3)
                        .id(library.thumbTick)
                        .padding(.bottom, selecting ? 150 : 180)
                    }
                    .scrollDisabled(pvId != nil)
                }
                if !model.info.isEmpty && !selecting {
                    Text(model.info).font(.system(size: 10.5)).foregroundStyle(Color.dim).lineLimit(1)
                        .frame(maxWidth: .infinity).padding(.vertical, 3)
                }
            }
            if selecting {
                selectionUI
            } else {
                HStack {
                    Spacer()
                    VStack(spacing: 14) {
                    Button { showCamera = true } label: {
                        Icon("i-camera", size: 30, lw: 1.5)
                            .foregroundStyle(Color.white)
                            .frame(width: 64, height: 64)
                            .background(Color(hex: "#2c2c31"), in: Circle())
                            .shadow(color: .black.opacity(0.6), radius: 13, y: 8)
                    }
                    PhotosPicker(selection: $picks, maxSelectionCount: 50, selectionBehavior: .ordered, matching: .images,
                                 preferredItemEncoding: .current, photoLibrary: .shared()) {
                        Icon("i-plus", size: 30, lw: 1.5)
                            .foregroundStyle(Color.white)
                            .frame(width: 64, height: 64)
                            .background(Color(hex: "#2c2c31"), in: Circle())
                            .shadow(color: .black.opacity(0.6), radius: 13, y: 8)
                    }
                    }
                    .padding(.trailing, 20).padding(.bottom, 24)
                }
            }
            if let id = pvId { previewOverlay(id) }
        }
        .background(Color.bg.ignoresSafeArea())
        .overlay { if model.busy && model.batchMsg.isEmpty { ProgressView().tint(.white) } }
        .onChange(of: held) { h in
            if let h { openPreview(h) } else { closePreview() }
        }
        .onChange(of: picks) { items in
            guard !items.isEmpty else { return }
            picks = []
            Task { await model.importPhotos(items) }
        }
        .onChange(of: library.items) { _ in
            selected.removeAll { id in library.item(id) == nil }
            if selecting && autoSel && selected.isEmpty { exitSelection() }
        }
        .sheet(isPresented: $showFormulas) { formulaSheet }
        .fullScreenCover(isPresented: $showCamera) { CameraScreen(model: model) { showCamera = false } }
        .sheet(isPresented: Binding(get: { !model.shareURLs.isEmpty }, set: { if !$0 { model.shareURLs = [] } })) {
            ShareSheet(items: model.shareURLs)
        }
        .confirmationDialog(selected.count == 1 ? "¿Eliminar esta foto?" : "¿Eliminar \(selected.count) fotos?",
                            isPresented: $askDelete, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) { deleteSelected() }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Se borran de la app (con sus ajustes). Las fotos originales de tu fototeca no se tocan.")
        }
        .alert("Nueva fórmula", isPresented: $askFormula) {
            TextField("Nombre", text: $formulaName)
            Button("Guardar") {
                if let id = selected.first { let n = formulaName; Task { await model.saveLook(from: id, name: n) } }
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Guarda los ajustes de esta foto para aplicarlos a otras.")
        }
        .fileMover(isPresented: $showExporter, file: backupURL) { res in
            if case .success = res { model.info = "Copia guardada" }
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.data, .item]) { res in
            if case .success(let url) = res {
                model.busy = true
                model.info = "Restaurando…"
                Task {
                    defer { model.busy = false }
                    do {
                        let l = try await library.restore(from: url)
                        var all = looks.looks
                        for x in l where !all.contains(where: { $0.id == x.id }) { all.append(x) }
                        looks.replaceAll(all)
                        model.info = "Copia restaurada"
                        await model.ensureThumbnails()
                    } catch { model.info = "No se pudo restaurar: \(error.localizedDescription)" }
                }
            }
        }
        .task { await model.ensureThumbnails() }
    }

    // MARK: cabecera (☰ · Estudio · +)

    private var header: some View {
        ZStack {
            if selecting {
                Text(selected.isEmpty ? "Elige fotos" : "\(selected.count) seleccionada\(selected.count == 1 ? "" : "s")")
                    .font(.system(size: 16, weight: .semibold))
            } else {
                Text("Estudio").font(.system(size: 17, weight: .bold))
            }
            HStack(spacing: 0) {
                if selecting {
                    Spacer()
                    Button {
                        let all = !selected.isEmpty && selected.count == library.items.count
                        selected = all ? [] : sorted.map(\.id)
                        if autoSel && selected.isEmpty { exitSelection() }
                    } label: {
                        Text(!selected.isEmpty && selected.count == library.items.count ? "Ninguna" : "Todas")
                            .font(.system(size: 14)).foregroundStyle(Color.soft)
                            .padding(.horizontal, 14).frame(height: 44)
                    }
                    .disabled(model.busy)
                } else {
                    Menu {
                        Button { makeBackup() } label: { Label("Hacer copia de seguridad", systemImage: "externaldrive") }
                        Button { showImporter = true } label: { Label("Restaurar copia", systemImage: "arrow.down.doc") }
                        Button { checkUpdates() } label: { Label("Buscar actualizaciones", systemImage: "arrow.down.circle") }
                        Text("Editor 2 · v\(AppInfo.version) · contenido \(AppContent.currentVersion)")
                    } label: { Icon("i-menu", size: 24, lw: 1.6).frame(width: 48, height: 48) }
                    Spacer()
                }
            }
        }
        .foregroundStyle(Color.txt)
        .padding(.horizontal, 6)
        .frame(height: 52)
    }

    // MARK: rejilla

    /// Reparte las fotos en 2 columnas según su proporción (siempre a la más corta), de la más nueva a la más antigua.
    private func columns() -> [[LibraryItem]] {
        var cols: [[LibraryItem]] = [[], []]
        var h: [CGFloat] = [0, 0]
        for it in sorted {
            let k = h[0] <= h[1] ? 0 : 1
            cols[k].append(it)
            h[k] += aspect(it) + 0.02
        }
        return cols
    }

    /// Alto / ancho de la miniatura (1 si aún no hay miniatura).
    private func aspect(_ it: LibraryItem) -> CGFloat {
        guard let t = library.thumbnail(it.id), t.size.width > 0 else { return 1 }
        return min(3, max(0.33, t.size.height / t.size.width))
    }

    private func isRaw(_ it: LibraryItem) -> Bool {
        guard let s = it.typeId, let t = UTType(s) else { return false }
        return t.conforms(to: .rawImage)
    }

    private func cell(_ it: LibraryItem) -> some View {
        let on = selected.contains(it.id)
        let img = library.thumbnail(it.id)
        return ZStack {
            if let img {
                Image(uiImage: img).resizable().scaledToFit()
            } else {
                Color.raise.aspectRatio(1, contentMode: .fit)
                    .overlay(Icon("i-open", size: 36, lw: 1.2).foregroundStyle(Color.dim))
            }
        }
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottomTrailing) {
            if it.edit != Edit() && !selecting {
                // el icono de ajustes (foto editada) lleva directo al editor
                Button { Task { await model.open(it.id) } } label: {
                    Icon("i-adjust", size: 18, lw: 1.8).foregroundStyle(Color.white)
                        .shadow(color: .black.opacity(0.7), radius: 2, y: 1)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
            }
        }
        .overlay(alignment: .bottomLeading) {
            if isRaw(it) {
                Text("R").font(.system(size: 12, weight: .bold)).foregroundStyle(Color.white)
                    .frame(width: 20, height: 20)
                    .background(Color.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 5))
                    .padding(6)
                    .allowsHitTesting(false)
            }
        }
        .overlay { if on { Rectangle().strokeBorder(Color.white, lineWidth: 4) } }
        .contentShape(Rectangle())
        .onTapGesture { tap(it.id) }
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.32, maximumDistance: 9)
                .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .global))
                .updating($held) { v, st, _ in
                    if case .second(true, _) = v { st = it.id }
                }
        )
    }

    // MARK: selección

    private func tap(_ id: UUID) {
        if swallowTap { swallowTap = false; return }
        if model.busy { return }
        if !selecting { selecting = true; autoSel = true; model.info = "" }
        if let i = selected.firstIndex(of: id) { selected.remove(at: i) } else { selected.append(id) }
        if autoSel && selected.isEmpty { exitSelection() }
    }

    private func exitSelection() {
        selecting = false; autoSel = false; selected = []
    }

    // MARK: vista previa (mantener pulsado)

    private func openPreview(_ id: UUID) {
        guard pvId == nil else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        swallowTap = true
        pvImage = library.thumbnail(id)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.86)) { pvId = id }
        Task {
            let big = await model.bigPreview(id)
            if pvId == id, let big { pvImage = big }
        }
    }

    private func closePreview() {
        guard pvId != nil else { return }
        withAnimation(.easeOut(duration: 0.25)) { pvId = nil }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { swallowTap = false; if pvId == nil { pvImage = nil } }
    }

    private func previewOverlay(_ id: UUID) -> some View {
        ZStack {
            Color.black.opacity(0.92).ignoresSafeArea()
            if let im = pvImage {
                Image(uiImage: im).resizable().scaledToFit()
            }
        }
        .transition(.opacity.combined(with: .scale(scale: 0.9)))
        .allowsHitTesting(false)
        .zIndex(10)
    }

    // MARK: barra de la selección (✕ · Compartir · Guardar · ⋯) y botones flotantes (Editar · Fórmulas)

    private var selectionUI: some View {
        VStack(spacing: 12) {
            let msg = model.batchMsg.isEmpty ? model.info : model.batchMsg
            if !msg.isEmpty {
                Text(msg).font(.system(size: 13.5, weight: .medium)).foregroundStyle(Color.soft).lineLimit(1)
                    .padding(.horizontal, 16).padding(.vertical, 8)
                    .background(Color(hex: "#28282c").opacity(0.96), in: Capsule())
            }
            HStack(spacing: 10) {
                Spacer()
                if selected.count == 1 {
                    floatButton("Editar", "i-adjust", light: false) {
                        if let f = selected.first { exitSelection(); Task { await model.open(f) } }
                    }
                }
                floatButton("Fórmulas", "i-bookmark", light: true) { showFormulas = true }
                    .disabled(selected.isEmpty)
            }
            .padding(.horizontal, 16)
            .disabled(model.busy).opacity(model.busy ? 0.4 : 1)
            HStack(spacing: 0) {
                Button { exitSelection() } label: { barIcon("i-x") }
                Menu {
                    Section("Guardar en Fotos") {
                        if hdrOK { Button("HDR (HEIC)") { saveSelected(hdr: true) } }
                        Button("SDR (\(model.exportPNG ? "PNG" : "JPEG"))") { saveSelected(hdr: false) }
                    }
                    Section("Compartir") {
                        if hdrOK { Button("HDR (HEIC)") { let s = selected; Task { await model.share(s, hdr: true); exitSelection() } } }
                        Button("SDR (\(model.exportPNG ? "PNG" : "JPEG"))") { let s = selected; Task { await model.share(s, hdr: false); exitSelection() } }
                    }
                } label: { barIcon("i-export") }
                .disabled(selected.isEmpty)
                Button { askDelete = true } label: { barIcon("i-trash") }
                    .disabled(selected.isEmpty)
            }
            .disabled(model.busy)
            .opacity(model.busy ? 0.4 : 1)
            .padding(.horizontal, 8).padding(.top, 4)
            .background(TopRounded(radius: 18).fill(Color(hex: "#141416")).ignoresSafeArea(edges: .bottom))   // pegada al borde de abajo
            .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.08)).frame(height: 1).padding(.horizontal, 18) }
        }
        .frame(maxWidth: .infinity)
    }

    /// Guardar en HDR (HEIC con mapa de ganancia) necesita iOS 18: antes no se ofrece.
    private var hdrOK: Bool {
        if #available(iOS 18.0, *) { return true }
        return false
    }

    private func barIcon(_ icon: String) -> some View {
        Icon(icon, size: 26, lw: 1.5)
            .foregroundStyle(Color.txt)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .contentShape(Rectangle())
    }

    private func floatButton(_ t: String, _ icon: String, light: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Icon(icon, size: 18, lw: 1.8)
                Text(t).font(.system(size: 14.5, weight: .semibold))
            }
            .padding(.horizontal, 18).frame(height: 44)
            .background(light ? Color.chipOn : Color(hex: "#2c2c31"), in: Capsule())
            .foregroundStyle(light ? Color.chipOnTxt : Color.white)
            .shadow(color: .black.opacity(0.5), radius: 10, y: 5)
        }
    }

    private func deleteSelected() {
        guard !selected.isEmpty else { return }
        let n = selected.count
        model.delete(Set(selected))
        exitSelection()
        model.info = n == 1 ? "Foto eliminada" : "\(n) fotos eliminadas"
    }

    private func saveSelected(hdr: Bool) {
        let ids = selected
        Task {
            let ok = await model.saveToPhotos(ids, hdr: hdr)
            exitSelection()
            model.info = ok == ids.count ? "Guardada\(ok == 1 ? "" : "s") en «\(Library.albumName)» (\(ok))"
                                         : "\(ok) de \(ids.count) guardadas\(hdr ? " (solo las fotos HDR se pueden guardar en HDR)" : "")"
        }
    }

    // MARK: Fórmulas para las fotos elegidas

    private var formulaSheet: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Fórmulas").font(.system(size: 20, weight: .bold)).foregroundStyle(Color.txt)
            Text(looks.looks.isEmpty
                 ? "Todavía no tienes fórmulas. Crea una con «+» (con una foto elegida) o desde el editor, en Fórmulas."
                 : "Se aplicará a \(selected.count) foto\(selected.count == 1 ? "" : "s"). Los ajustes que ya tengan se mantienen.")
                .font(.system(size: 13)).foregroundStyle(Color.mut)
                .padding(.bottom, 8)
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 10)], alignment: .leading, spacing: 14) {
                    Button {
                        showFormulas = false
                        formulaName = ""
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { askFormula = true }
                    } label: { NewFormulaTile(side: 96, title: "Desde esta foto") }
                    .buttonStyle(.plain)
                    .disabled(selected.count != 1).opacity(selected.count == 1 ? 1 : 0.35)
                    ForEach(looks.looks) { l in
                        Button { runFormula(l) } label: { FormulaTile(look: l, side: 96) }
                            .buttonStyle(.plain)
                    }
                }
            }
            Button("Cancelar") { showFormulas = false }
                .font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.mut)
                .frame(maxWidth: .infinity).frame(height: 40)
        }
        .padding(.horizontal, 20).padding(.top, 22)
        .background(Color(hex: "#171719").ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func runFormula(_ l: OwnLook) {
        let ids = selected
        showFormulas = false
        Task {
            let ok = await model.applyLook(l, to: ids)
            exitSelection()
            model.info = ok == ids.count ? "Fórmula «\(l.name)» aplicada a \(ok) foto\(ok == 1 ? "" : "s")"
                                         : "\(ok) de \(ids.count) fotos con la fórmula «\(l.name)»"
        }
    }

    private func checkUpdates() {
        model.info = "Buscando actualizaciones…"
        Task {
            let u = UpdateChecker.shared
            await u.check()
            let c = await ContentUpdater.shared.check()
            if let v = u.newVersion { model.info = "Hay una versión nueva: v\(v) (hay que reinstalar)" }
            else if c == .downloaded { model.info = "Mejoras descargadas: cierra y abre la app para aplicarlas" }
            else if c == .needsReinstall { model.info = "Hay mejoras que necesitan reinstalar la app" }
            else if u.checkedOK || c == .upToDate { model.info = "Está todo al día (v\(AppInfo.version) · contenido \(AppContent.currentVersion))" }
            else { model.info = "No se pudo comprobar (¿sin conexión?)" }
        }
    }

    private func makeBackup() {
        model.info = "Preparando la copia…"
        model.busy = true
        Task {
            defer { model.busy = false }
            do {
                backupURL = try await library.makeBackup(looks: looks.looks)
                model.info = ""
                showExporter = true
            } catch { model.info = "No se pudo crear la copia: \(error.localizedDescription)" }
        }
    }
}

/// Rectángulo con solo las esquinas de arriba redondeadas (iOS 16 no tiene UnevenRoundedRectangle).
struct TopRounded: Shape {
    var radius: CGFloat
    func path(in r: CGRect) -> Path {
        Path(UIBezierPath(roundedRect: r, byRoundingCorners: [.topLeft, .topRight],
                          cornerRadii: CGSize(width: radius, height: radius)).cgPath)
    }
}
