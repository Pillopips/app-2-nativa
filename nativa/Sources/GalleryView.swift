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

/// Galería de la app (estilo VSCO): rejilla de fotos editadas; al seleccionar aparece Editar / Compartir / Look / Eliminar.
struct GalleryView: View {
    @ObservedObject var model: EditorModel
    @ObservedObject var library = Library.shared
    @ObservedObject var looks = OwnLookStore.shared
    @State private var pick: PhotosPickerItem?
    @State private var selected: [UUID] = []
    @State private var confirmDelete = false
    @State private var backupURL: URL?
    @State private var showExporter = false
    @State private var showImporter = false

    private let cols = [GridItem(.flexible(), spacing: 2), GridItem(.flexible(), spacing: 2), GridItem(.flexible(), spacing: 2)]

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Menu {
                        Button { makeBackup() } label: { Label("Hacer copia de seguridad", systemImage: "externaldrive") }
                        Button { showImporter = true } label: { Label("Restaurar copia", systemImage: "arrow.down.doc") }
                        Button { checkUpdates() } label: { Label("Buscar actualizaciones", systemImage: "arrow.down.circle") }
                        Text("Editor 2 · v\(AppInfo.version) · contenido \(AppContent.currentVersion)")
                    } label: { Icon("i-menu", size: 24, lw: 1.6).frame(width: 44, height: 44) }
                    Spacer()
                    if !selected.isEmpty {
                        Text("\(selected.count) seleccionada\(selected.count == 1 ? "" : "s")").font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.soft)
                    }
                }
                .foregroundStyle(Color.txt)
                .padding(.horizontal, 12)
                .frame(height: 48)
                Text("Estudio")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(Color.txt)
                    .padding(.horizontal, 16).padding(.bottom, 10)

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
                        // rejilla como la de VSCO: cada foto entera, en columnas que se van llenando por la más corta
                        let cols3 = columns()
                        HStack(alignment: .top, spacing: 2) {
                            ForEach(0..<cols3.count, id: \.self) { c in
                                LazyVStack(spacing: 2) { ForEach(cols3[c]) { it in cell(it) } }
                            }
                        }
                        .id(library.thumbTick)
                        .padding(.bottom, 90)
                    }
                }
                if !model.info.isEmpty {
                    Text(model.info).font(.system(size: 10.5)).foregroundStyle(Color.dim).lineLimit(1)
                        .frame(maxWidth: .infinity).padding(.vertical, 3)
                }
                if !selected.isEmpty { actionBar }
            }
            if selected.isEmpty {
                PhotosPicker(selection: $pick, matching: .images, preferredItemEncoding: .current, photoLibrary: .shared()) {
                    Icon("i-plus", size: 28, lw: 1.8)
                        .foregroundStyle(Color.white)
                        .frame(width: 64, height: 64)
                        .background(Color.raise2, in: Circle())
                        .shadow(color: .black.opacity(0.5), radius: 10, y: 4)
                }
                .padding(.trailing, 20).padding(.bottom, 24)
            }
        }
        .background(Color.bg.ignoresSafeArea())
        .overlay { if model.busy { ProgressView().tint(.white) } }
        .onChange(of: pick) { item in
            guard let item else { return }
            pick = nil
            Task { await model.importPhoto(item) }
        }
        .confirmationDialog("¿Quitar \(selected.count) foto(s) de la galería? Los originales de Fotos no se tocan.",
                            isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) { model.delete(Set(selected)); selected = [] }
        }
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

    /// Reparte las fotos en 3 columnas según su proporción (siempre a la más corta).
    private func columns() -> [[LibraryItem]] {
        var cols: [[LibraryItem]] = [[], [], []]
        var h: [CGFloat] = [0, 0, 0]
        for it in library.items {
            let k = h.firstIndex(of: h.min() ?? 0) ?? 0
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

    private func cell(_ it: LibraryItem) -> some View {
        let on = selected.contains(it.id)
        let img = library.thumbnail(it.id)
        return ZStack {
            if let img {
                Image(uiImage: img).resizable().scaledToFit()
            } else {
                Color.raise.aspectRatio(1, contentMode: .fit)
            }
            if on {
                Color.black.opacity(0.35)
                Icon("i-check", size: 18, lw: 2.4).foregroundStyle(Color.chipOnTxt)
                    .frame(width: 26, height: 26).background(Color.chipOn, in: Circle())
            }
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onTapGesture {
            if selected.isEmpty { Task { await model.open(it.id) } }
            else if on { selected.removeAll { $0 == it.id } } else { selected.append(it.id) }
        }
        .onLongPressGesture { if !on { selected.append(it.id) } }
    }

    private var actionBar: some View {
        HStack(spacing: 0) {
            barButton("Editar", "i-adjust") {
                if let f = selected.first { selected = []; Task { await model.open(f) } }
            }
            .disabled(selected.count != 1)
            Menu {
                Button("Compartir SDR (JPEG)") { let s = selected; Task { await model.share(s, hdr: false) } }
                Button("Compartir HDR (HEIC)") { let s = selected; Task { await model.share(s, hdr: true) } }
            } label: { barLabel("Compartir", "i-export") }
            Menu {
                Button("Copiar ajustes") { if let f = selected.first { model.copyEdit(f) } }
                    .disabled(selected.count != 1)
                Button("Pegar ajustes") { let s = selected; Task { await model.paste(to: s) } }
                    .disabled(model.clipboard == nil)
            } label: { barLabel("Look", "i-filters") }
            barButton("Eliminar", "i-trash") { confirmDelete = true }
            barButton("Listo", "i-x") { selected = [] }
        }
        .frame(height: 58)
        .background(Color.chrome)
    }

    private func barLabel(_ t: String, _ icon: String) -> some View {
        VStack(spacing: 3) {
            Icon(icon, size: 22, lw: 1.6)
            Text(t).font(.system(size: 10.5))
        }
        .foregroundStyle(Color.txt)
        .frame(maxWidth: .infinity)
    }

    private func barButton(_ t: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { barLabel(t, icon) }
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
