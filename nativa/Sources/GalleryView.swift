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

/// Galería de la app (como el «Estudio» de VSCO y como la galería de la web):
/// tocar una foto la selecciona (otro toque la quita; al quitar la última se sale solo) → barra con Editar imagen / Compartir / Look / Eliminar.
/// Mantener pulsada una foto la muestra a pantalla completa mientras se mantiene. Las fotos editadas llevan un botón que abre el editor directamente.
struct GalleryView: View {
    @ObservedObject var model: EditorModel
    @ObservedObject var library = Library.shared
    @ObservedObject var looks = OwnLookStore.shared
    @State private var pick: PhotosPickerItem?
    @State private var selecting = false
    @State private var autoSel = false           // se entró tocando una foto: al quitar la última se sale solo
    @State private var selected: [UUID] = []
    @State private var armDelete = false
    @State private var armTask: Task<Void, Never>?
    @State private var showLooks = false
    @State private var backupURL: URL?
    @State private var showExporter = false
    @State private var showImporter = false
    // vista previa al mantener pulsado
    @GestureState private var held: UUID?
    @State private var pvId: UUID?
    @State private var pvImage: UIImage?
    @State private var swallowTap = false

    private var sorted: [LibraryItem] { library.items.sorted { $0.added > $1.added } }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(alignment: .leading, spacing: 0) {
                header
                if library.items.isEmpty {
                    title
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
                        title
                        // rejilla como la de VSCO: cada foto entera, en columnas que se van llenando por la más corta
                        let cols3 = columns()
                        HStack(alignment: .top, spacing: 6) {
                            ForEach(0..<cols3.count, id: \.self) { c in
                                LazyVStack(spacing: 6) { ForEach(cols3[c]) { it in cell(it) } }
                            }
                        }
                        .padding(.horizontal, 6)
                        .id(library.thumbTick)
                        .padding(.bottom, selecting ? 110 : 100)
                    }
                    .scrollDisabled(pvId != nil)
                }
                if !model.info.isEmpty && !selecting {
                    Text(model.info).font(.system(size: 10.5)).foregroundStyle(Color.dim).lineLimit(1)
                        .frame(maxWidth: .infinity).padding(.vertical, 3)
                }
            }
            if selecting {
                actionBar
            } else {
                PhotosPicker(selection: $pick, matching: .images, preferredItemEncoding: .current, photoLibrary: .shared()) {
                    Icon("i-plus", size: 30, lw: 1.5)
                        .foregroundStyle(Color.white)
                        .frame(width: 64, height: 64)
                        .background(Color(hex: "#2c2c31"), in: Circle())
                        .shadow(color: .black.opacity(0.6), radius: 13, y: 8)
                }
                .padding(.trailing, 20).padding(.bottom, 24)
            }
            if let id = pvId { previewOverlay(id) }
        }
        .background(Color.bg.ignoresSafeArea())
        .overlay { if model.busy && model.batchMsg.isEmpty { ProgressView().tint(.white) } }
        .onChange(of: held) { h in
            if let h { openPreview(h) } else { closePreview() }
        }
        .onChange(of: pick) { item in
            guard let item else { return }
            pick = nil
            Task { await model.importPhoto(item) }
        }
        .onChange(of: library.items) { _ in
            selected.removeAll { id in library.item(id) == nil }
            if selecting && autoSel && selected.isEmpty { exitSelection() }
        }
        .sheet(isPresented: $showLooks) { lookSheet }
        .sheet(isPresented: Binding(get: { !model.shareURLs.isEmpty }, set: { if !$0 { model.shareURLs = [] } })) {
            ShareSheet(items: model.shareURLs)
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

    // MARK: cabecera

    private var header: some View {
        HStack(spacing: 4) {
            if selecting {
                Button { exitSelection() } label: { Icon("i-x", size: 24, lw: 1.6).frame(width: 44, height: 44) }
                    .disabled(model.busy)
                Text(selected.isEmpty ? "Elige fotos" : "\(selected.count) seleccionada\(selected.count == 1 ? "" : "s")")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Button {
                    let all = !selected.isEmpty && selected.count == library.items.count
                    selected = all ? [] : sorted.map(\.id)
                    disarm()
                    if autoSel && selected.isEmpty { exitSelection() }
                } label: {
                    Text(!selected.isEmpty && selected.count == library.items.count ? "Ninguna" : "Todas")
                        .font(.system(size: 14)).foregroundStyle(Color.soft)
                        .padding(.horizontal, 14).frame(height: 36)
                }
                .disabled(model.busy)
            } else {
                Menu {
                    Button { makeBackup() } label: { Label("Hacer copia de seguridad", systemImage: "externaldrive") }
                    Button { showImporter = true } label: { Label("Restaurar copia", systemImage: "arrow.down.doc") }
                    Button { checkUpdates() } label: { Label("Buscar actualizaciones", systemImage: "arrow.down.circle") }
                    Text("Editor 2 · v\(AppInfo.version) · contenido \(AppContent.currentVersion)")
                } label: { Icon("i-menu", size: 24, lw: 1.6).frame(width: 44, height: 44) }
                Spacer()
            }
        }
        .foregroundStyle(Color.txt)
        .padding(.horizontal, 8)
        .frame(height: 52)
    }

    private var title: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Estudio").font(.system(size: 34, weight: .bold)).foregroundStyle(Color.txt)
            if !library.items.isEmpty {
                let n = library.items.count
                Text("\(n) foto\(n == 1 ? "" : "s") · \(ByteCountFormatter.string(fromByteCount: library.totalBytes, countStyle: .file)) en este dispositivo")
                    .font(.system(size: 12.5)).foregroundStyle(Color.mut)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16).padding(.bottom, 16)
    }

    // MARK: rejilla

    /// Reparte las fotos en 3 columnas según su proporción (siempre a la más corta), de la más nueva a la más antigua.
    private func columns() -> [[LibraryItem]] {
        var cols: [[LibraryItem]] = [[], [], []]
        var h: [CGFloat] = [0, 0, 0]
        for it in sorted {
            let k = h.firstIndex(of: h.min() ?? 0) ?? 0
            cols[k].append(it)
            h[k] += aspect(it) + 0.03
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
                Image(uiImage: img).resizable().scaledToFit().opacity(on ? 0.72 : 1)
            } else {
                Color.raise.aspectRatio(1, contentMode: .fit)
                    .overlay(Icon("i-open", size: 36, lw: 1.2).foregroundStyle(Color.dim))
            }
        }
        .frame(maxWidth: .infinity)
        .overlay(alignment: .topLeading) {
            if selecting {
                ZStack {
                    Circle().fill(on ? Color.white : Color.black.opacity(0.4))
                    Circle().stroke(Color.white, lineWidth: 2)
                    if on { Icon("i-check", size: 14, lw: 2.6).foregroundStyle(Color.chipOnTxt) }
                }
                .frame(width: 24, height: 24)
                .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                .padding(6)
                .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .bottomLeading) {
            if it.edit != Edit() && !selecting {
                // el icono de ajustes (foto editada) lleva directo al editor
                Button { Task { await model.open(it.id) } } label: {
                    Icon("i-adjust", size: 20, lw: 1.7).foregroundStyle(Color.white)
                        .shadow(color: .black.opacity(0.6), radius: 2, y: 1)
                        .frame(width: 28, height: 28)
                        .background(Color.black.opacity(0.34), in: Circle())
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .padding(2)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if isRaw(it) {
                Text("R").font(.system(size: 12, weight: .bold)).foregroundStyle(Color.white)
                    .frame(width: 20, height: 20)
                    .background(Color.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 6))
                    .padding(6)
                    .allowsHitTesting(false)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 5))
        .overlay { if on { RoundedRectangle(cornerRadius: 5).stroke(Color.white, lineWidth: 3).padding(-1.5) } }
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
        disarm()
        if autoSel && selected.isEmpty { exitSelection() }
    }

    private func exitSelection() {
        selecting = false; autoSel = false; selected = []
        disarm()
    }

    private func disarm() {
        armTask?.cancel(); armTask = nil
        armDelete = false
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

    // MARK: barra de la selección

    private var actionBar: some View {
        VStack(spacing: 10) {
            let msg = model.batchMsg.isEmpty ? model.info : model.batchMsg
            if !msg.isEmpty {
                Text(msg).font(.system(size: 13.5, weight: .medium)).foregroundStyle(Color.soft).lineLimit(1)
                    .padding(.horizontal, 16).padding(.vertical, 8)
                    .background(Color(hex: "#28282c").opacity(0.96), in: Capsule())
            }
            HStack(spacing: 0) {
                barButton("Editar imagen", "i-adjust") {
                    if let f = selected.first { exitSelection(); Task { await model.open(f) } }
                }
                .disabled(selected.count != 1)
                Menu {
                    Button("Compartir SDR (JPEG)") { let s = selected; Task { await model.share(s, hdr: false); exitSelection() } }
                    Button("Compartir HDR (HEIC)") { let s = selected; Task { await model.share(s, hdr: true); exitSelection() } }
                } label: { barLabel("Compartir", "i-export") }
                .disabled(selected.isEmpty)
                barButton("Look", "i-filters") { showLooks = true }
                    .disabled(selected.isEmpty)
                Button { deleteTapped() } label: {
                    barLabel(armDelete ? (selected.count == 1 ? "¿Eliminar?" : "¿Eliminar \(selected.count)?") : "Eliminar", "i-trash")
                        .foregroundStyle(armDelete ? Color(hex: "#ff7b72") : Color.txt)
                        .background(armDelete ? Color(hex: "#ff5f56").opacity(0.14) : Color.clear, in: RoundedRectangle(cornerRadius: 12))
                }
                .disabled(selected.isEmpty)
            }
            .disabled(model.busy)
            .opacity(model.busy ? 0.4 : 1)
            .padding(8)
            .padding(.bottom, 0)
            .background(Color(hex: "#141416"), in: TopRounded(radius: 22))
            .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.08)).frame(height: 1).padding(.horizontal, 22) }
        }
        .frame(maxWidth: .infinity)
        .background(alignment: .bottom) { Color(hex: "#141416").frame(height: 30).ignoresSafeArea(edges: .bottom) }
    }

    private func deleteTapped() {
        guard !selected.isEmpty else { return }
        if !armDelete {
            armDelete = true
            armTask = Task { try? await Task.sleep(nanoseconds: 3_200_000_000); if !Task.isCancelled { armDelete = false } }
            return
        }
        let n = selected.count
        model.delete(Set(selected))
        exitSelection()
        model.info = n == 1 ? "Foto eliminada" : "\(n) fotos eliminadas"
    }

    private func barLabel(_ t: String, _ icon: String) -> some View {
        VStack(spacing: 6) {
            Icon(icon, size: 26, lw: 1.5)
            Text(t).font(.system(size: 12, weight: .medium)).lineLimit(1)
        }
        .foregroundStyle(Color.txt)
        .frame(maxWidth: .infinity)
        .frame(height: 64)
        .contentShape(Rectangle())
    }

    private func barButton(_ t: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { barLabel(t, icon) }
    }

    // MARK: aplicar look a las fotos elegidas

    private var lookSheet: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Aplicar look").font(.system(size: 20, weight: .bold)).foregroundStyle(Color.txt)
            Text(looks.looks.isEmpty && model.clipboard == nil
                 ? "Todavía no tienes looks guardados. En el editor: Filtros → «Guardar look» y aparecerán aquí."
                 : "Se pondrá en \(selected.count) foto\(selected.count == 1 ? "" : "s"). Cada una conserva su recorte.")
                .font(.system(size: 13)).foregroundStyle(Color.mut)
                .padding(.bottom, 8)
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(looks.looks) { l in
                        lookRow(l.name, "i-bookmark") { runLook(l) }
                    }
                    if model.clipboard != nil {
                        lookRow("Pegar los ajustes copiados", "i-check") {
                            let s = selected
                            showLooks = false
                            Task { await model.paste(to: s); exitSelection(); model.info = "Ajustes pegados en \(s.count) foto\(s.count == 1 ? "" : "s")" }
                        }
                    }
                    if selected.count == 1 {
                        lookRow("Copiar los ajustes de esta foto", "i-adjust") {
                            if let f = selected.first { model.copyEdit(f) }
                            showLooks = false
                        }
                    }
                }
            }
            Button("Cancelar") { showLooks = false }
                .font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.mut)
                .frame(maxWidth: .infinity).frame(height: 40)
        }
        .padding(.horizontal, 20).padding(.top, 22)
        .background(Color(hex: "#171719").ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func lookRow(_ name: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Icon(icon, size: 20, lw: 1.6).foregroundStyle(Color.soft)
                Text(name).font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.txt).lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 16).frame(height: 52)
            .background(Color.raise, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private func runLook(_ l: OwnLook) {
        let ids = selected
        showLooks = false
        Task {
            let ok = await model.applyLook(l, to: ids)
            exitSelection()
            model.info = ok == ids.count ? "Look «\(l.name)» aplicado a \(ok) foto\(ok == 1 ? "" : "s")"
                                         : "\(ok) de \(ids.count) fotos con el look «\(l.name)»"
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
