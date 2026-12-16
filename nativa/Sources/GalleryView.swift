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
    @State private var backupDoc: BackupFile?
    @State private var showExporter = false
    @State private var showImporter = false

    private let cols = [GridItem(.flexible(), spacing: 2), GridItem(.flexible(), spacing: 2), GridItem(.flexible(), spacing: 2)]

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 18) {
                Text("Editor 2").font(.system(size: 17, weight: .regular))
                Text("v\(AppInfo.version)").font(.system(size: 11, weight: .light)).foregroundStyle(Color.dim)
                Spacer()
                Menu {
                    Button { makeBackup() } label: { Label("Hacer copia de seguridad", systemImage: "externaldrive") }
                    Button { showImporter = true } label: { Label("Restaurar copia", systemImage: "arrow.down.doc") }
                } label: { Image(systemName: "ellipsis.circle") }
                PhotosPicker(selection: $pick, matching: .images, photoLibrary: .shared()) {
                    Image(systemName: "plus")
                }
            }
            .font(.system(size: 20, weight: .light))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .frame(height: 48)

            if library.items.isEmpty {
                Spacer()
                PhotosPicker(selection: $pick, matching: .images, photoLibrary: .shared()) {
                    VStack(spacing: 10) {
                        Image(systemName: "photo.on.rectangle.angled").font(.system(size: 40, weight: .ultraLight))
                        Text("Importar una foto").font(.subheadline.weight(.light))
                    }
                    .foregroundStyle(Color.soft)
                }
                Spacer()
            } else {
                ScrollView {
                    LazyVGrid(columns: cols, spacing: 2) {
                        ForEach(library.items) { it in
                            cell(it)
                        }
                    }
                }
            }
            if !model.info.isEmpty {
                Text(model.info).font(.system(size: 10, weight: .light)).foregroundStyle(Color.dim).lineLimit(1).padding(.vertical, 3)
            }
            if !selected.isEmpty { actionBar }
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
        .fileExporter(isPresented: $showExporter, document: backupDoc, contentType: UTType(filenameExtension: "efotos") ?? .data,
                      defaultFilename: "Editor2.efotos") { _ in }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.data, .item]) { res in
            if case .success(let url) = res {
                do {
                    let l = try library.restore(from: url)
                    var all = looks.looks
                    for x in l where !all.contains(where: { $0.id == x.id }) { all.append(x) }
                    looks.replaceAll(all)
                    model.info = "Copia restaurada"
                    Task { await model.ensureThumbnails() }
                } catch { model.info = "No se pudo restaurar: \(error.localizedDescription)" }
            }
        }
        .task { await model.ensureThumbnails() }
    }

    private func cell(_ it: LibraryItem) -> some View {
        let on = selected.contains(it.id)
        return GeometryReader { g in
            ZStack {
                Color.white.opacity(0.05)
                if let img = library.thumbnail(it.id) {
                    Image(uiImage: img).resizable().scaledToFill().frame(width: g.size.width, height: g.size.width).clipped()
                }
                if on { Color.black.opacity(0.35); Image(systemName: "checkmark.circle.fill").font(.system(size: 22, weight: .light)) }
            }
            .id(library.thumbTick)
        }
        .aspectRatio(1, contentMode: .fit)
        .contentShape(Rectangle())
        .onTapGesture {
            if selected.isEmpty { Task { await model.open(it.id) } }
            else if on { selected.removeAll { $0 == it.id } } else { selected.append(it.id) }
        }
        .onLongPressGesture { if !on { selected.append(it.id) } }
    }

    private var actionBar: some View {
        HStack(spacing: 0) {
            barButton("Editar", "slider.horizontal.3") {
                if let f = selected.first { selected = []; Task { await model.open(f) } }
            }
            .disabled(selected.count != 1)
            Menu {
                Button("Compartir SDR (JPEG)") { let s = selected; Task { await model.share(s, hdr: false) } }
                Button("Compartir HDR (HEIC)") { let s = selected; Task { await model.share(s, hdr: true) } }
            } label: { barLabel("Compartir", "square.and.arrow.up") }
            Menu {
                Button("Copiar ajustes") { if let f = selected.first { model.copyEdit(f) } }
                    .disabled(selected.count != 1)
                Button("Pegar ajustes") { let s = selected; Task { await model.paste(to: s) } }
                    .disabled(model.clipboard == nil)
            } label: { barLabel("Look", "wand.and.stars") }
            barButton("Eliminar", "trash") { confirmDelete = true }
            barButton("Listo", "xmark") { selected = [] }
        }
        .frame(height: 56)
        .background(Color.black)
    }

    private func barLabel(_ t: String, _ icon: String) -> some View {
        VStack(spacing: 3) {
            Image(systemName: icon).font(.system(size: 19, weight: .light))
            Text(t).font(.system(size: 10, weight: .light))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
    }

    private func barButton(_ t: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { barLabel(t, icon) }
    }

    private func makeBackup() {
        do {
            let url = try library.makeBackup(looks: looks.looks)
            backupDoc = BackupFile(url: url)
            showExporter = true
        } catch { model.info = "No se pudo crear la copia: \(error.localizedDescription)" }
    }
}
