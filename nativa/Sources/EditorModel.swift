import CoreImage
import ImageIO
import Photos
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

enum AppInfo {
    static var version: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "0"
    }
}

/// Una foto lista para revelar (sesión + metadatos), para el editor o para trabajar en segundo plano desde la galería.
struct OpenedPhoto {
    let session: DevelopSession
    let isRaw: Bool
    let isHDR: Bool
    let props: [String: Any]
}

enum PhotoOpener {
    static func open(data: Data, typeId: String?) -> OpenedPhoto? {
        let type = typeId.flatMap { UTType($0) }
        let isRaw = type?.conforms(to: .rawImage) ?? false
        guard let img = PhotoLoader.load(data: data, isRaw: isRaw, typeHint: typeId),
              let s = DevelopSession(image: img) else { return nil }
        var props: [String: Any] = [:]
        var hdr = false
        if let src = CGImageSourceCreateWithData(data as CFData, nil) {
            props = (CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [String: Any]) ?? [:]
            if CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, kCGImageAuxiliaryDataTypeHDRGainMap) != nil { hdr = true }
            if #available(iOS 18.0, *) {
                if CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, kCGImageAuxiliaryDataTypeISOGainMap) != nil { hdr = true }
            }
        }
        return OpenedPhoto(session: s, isRaw: isRaw, isHDR: hdr || isRaw, props: props)
    }
}

@MainActor
final class EditorModel: ObservableObject {
    @Published var edit = Edit() {
        didSet { if edit != oldValue { requestRender() } }
    }
    @Published var preview: CIImage?
    @Published var previewIsHDR = false
    @Published var previewTick = 0
    @Published var info = ""
    @Published var busy = false
    @Published var hasPhoto = false
    @Published private(set) var openItem: UUID?
    @Published var comparing = false {
        didSet { if comparing != oldValue { requestRender() } }
    }
    /// Modo Recortar: se ve el encuadre completo (sin recortar) con el marco de recorte encima.
    @Published var cropMode = false {
        didSet { if cropMode != oldValue { requestRender() } }
    }
    /// Vista y exportación HDR (como el interruptor SDR/HDR de VSCO).
    @Published var hdrView = false {
        didSet { if hdrView != oldValue { requestRender() } }
    }
    @Published private(set) var photoW: Float = 1
    @Published private(set) var photoH: Float = 1
    @Published private(set) var photoProps: [String: Any] = [:]
    @Published private(set) var canUndo = false
    @Published private(set) var canRedo = false
    @Published var shareURLs: [URL] = []
    @Published private(set) var photoName = ""
    @Published private(set) var thumbs: [String: UIImage] = [:]
    private var thumbsPending: Set<String> = []
    @Published var clipboard: Edit?

    private var history: [Edit] = [Edit()]
    private var hIdx = 0
    private var session: DevelopSession?
    private var pending: Edit?
    private var rendering = false
    let library = Library.shared

    init() {
        if let e = ImageEngine.shared.initError { info = "Error del motor: \(e)" }
    }

    // MARK: abrir y cerrar

    /// Importa una foto de la fototeca a la galería de la app y la abre.
    func importPhoto(_ pick: PhotosPickerItem) async {
        busy = true
        defer { busy = false }
        guard let data = try? await pick.loadTransferable(type: Data.self) else { info = "No se pudo leer la foto"; return }
        let type = pick.supportedContentTypes.first { $0.conforms(to: .rawImage) } ?? pick.supportedContentTypes.first
        var name: String? = nil
        let st = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if let aid = pick.itemIdentifier, st == .authorized || st == .limited,
           let a = PHAsset.fetchAssets(withLocalIdentifiers: [aid], options: nil).firstObject,
           let fn = PHAssetResource.assetResources(for: a).first?.originalFilename {
            name = (fn as NSString).deletingPathExtension
        }
        guard let it = library.add(data: data, type: type, assetId: pick.itemIdentifier, name: name) else { info = "No hay espacio para copiar la foto"; return }
        await open(it.id)
    }

    func open(_ id: UUID) async {
        guard let it = library.item(id), let data = library.originalData(it) else { info = "No se encuentra el original"; return }
        busy = true
        defer { busy = false }
        let t0 = Date()
        let typeId = it.typeId
        let opened: OpenedPhoto? = await Task.detached(priority: .userInitiated) { PhotoOpener.open(data: data, typeId: typeId) }.value
        guard let o = opened else { info = "Formato no compatible"; return }
        session = o.session
        photoW = Float(o.session.width); photoH = Float(o.session.height)
        photoProps = o.props
        thumbs = [:]; thumbsPending = []
        photoName = it.name ?? Self.dateName(o.props) ?? "Foto"
        hdrView = o.isHDR
        openItem = id
        hasPhoto = true
        history = [it.edit]; hIdx = 0
        syncHistory()
        edit = it.edit
        requestRender()
        let mp = Double(o.session.width * o.session.height) / 1_000_000
        info = String(format: "%d × %d · %.1f MP%@ · %.1f s", o.session.width, o.session.height, mp, o.isRaw ? " · RAW" : "",
                      Date().timeIntervalSince(t0))
    }

    /// Vuelve a la galería guardando la edición y su miniatura.
    func close() {
        commit()
        if let id = openItem, let s = session {
            library.update(id, edit: edit)
            let e = edit
            Task {
                let jpg: Data? = await Task.detached(priority: .utility) { s.thumbnail(e) }.value
                if let j = jpg { library.setThumbnail(id, jpeg: j) }
            }
        }
        openItem = nil
        hasPhoto = false
        preview = nil
        session = nil
        cropMode = false
    }

    private static func dateName(_ props: [String: Any]) -> String? {
        let exif = props[kCGImagePropertyExifDictionary as String] as? [String: Any]
        guard let s = exif?[kCGImagePropertyExifDateTimeOriginal as String] as? String else { return nil }
        let f = DateFormatter(); f.dateFormat = "yyyy:MM:dd HH:mm:ss"
        guard let d = f.date(from: s) else { return nil }
        let o = DateFormatter(); o.locale = Locale(identifier: "es_ES"); o.dateFormat = "d MMM yyyy, HH:mm"
        return o.string(from: d)
    }

    // MARK: miniaturas de filtros (la propia foto con cada filtro)

    func thumb(_ filterId: String?) -> UIImage? { thumbs[filterId ?? ""] }

    func loadThumb(_ filterId: String?) async {
        let key = filterId ?? ""
        guard thumbs[key] == nil, !thumbsPending.contains(key), let s = session else { return }
        thumbsPending.insert(key)
        let cg: CGImage? = await Task.detached(priority: .utility) { s.filterThumb(filterId) }.value
        if let cg { thumbs[key] = UIImage(cgImage: cg) }
        thumbsPending.remove(key)
    }

    // MARK: valores que enseñan los deslizadores (los de Dream enseñan el valor efectivo, con el look incluido)

    func shown(_ i: Int) -> Float {
        guard ParamTable.defs[i].id.hasPrefix("dz"), LookLibrary.look(for: edit.filterId) != nil else { return edit[i] }
        return LookLibrary.effective(edit).edit.v[i]
    }

    func setShown(_ i: Int, _ v: Float) {
        guard ParamTable.defs[i].id.hasPrefix("dz"), LookLibrary.look(for: edit.filterId) != nil else { edit[i] = v; return }
        let delta = LookLibrary.effective(edit).edit.v[i] - edit[i]
        edit[i] = v - delta
    }

    func saveLook(_ name: String) {
        let n = name.trimmingCharacters(in: .whitespaces)
        OwnLookStore.shared.add(name: n.isEmpty ? "Look \(OwnLookStore.shared.looks.count + 1)" : n, edit: edit)
        info = "Look guardado"
    }

    // MARK: historial

    /// Guarda el estado actual en el historial (al soltar un deslizador o elegir un filtro) y en la galería.
    func commit() {
        guard edit != history[hIdx] else { return }
        if hIdx < history.count - 1 { history.removeSubrange((hIdx + 1)...) }
        history.append(edit)
        if history.count > 100 { history.removeFirst() }
        hIdx = history.count - 1
        syncHistory()
        if let id = openItem { library.update(id, edit: edit) }
    }

    func undo() {
        commit()
        guard hIdx > 0 else { return }
        hIdx -= 1
        edit = history[hIdx]
        syncHistory()
        if let id = openItem { library.update(id, edit: edit) }
    }

    func redo() {
        guard hIdx < history.count - 1 else { return }
        hIdx += 1
        edit = history[hIdx]
        syncHistory()
        if let id = openItem { library.update(id, edit: edit) }
    }

    func resetAll() {
        edit = Edit()
        commit()
    }

    /// Aplica un look propio: carga sus ajustes en los deslizadores (el encuadre de esta foto se conserva).
    func applyOwnLook(_ l: OwnLook) {
        var e = l.edit
        e.geo = edit.geo
        edit = e
        commit()
    }

    private func syncHistory() {
        canUndo = hIdx > 0
        canRedo = hIdx < history.count - 1
    }

    // MARK: vista previa

    private func requestRender() {
        pending = edit
        guard !rendering, session != nil else { return }
        rendering = true
        Task { await drain() }
    }

    private func drain() async {
        while let e0 = pending {
            pending = nil
            guard let s = session else { break }
            let showAll = cropMode && !comparing
            let hdr = hdrView && !cropMode
            var e = e0
            if comparing { e = Edit(); e.geo = e0.geo }   // el original con el mismo encuadre
            let props = photoProps
            let result: Result<CIImage, Error> = await Task.detached(priority: .userInitiated) {
                do { return .success(try s.preview(e, showAll: showAll, hdr: hdr, props: props)) } catch { return .failure(error) }
            }.value
            switch result {
            case .success(let img): preview = img; previewIsHDR = hdr; previewTick += 1
            case .failure(let err): info = "Error: \(err.localizedDescription)"
            }
        }
        rendering = false
    }

    // MARK: exportar

    func export(hdr: Bool) async {
        guard let s = session else { return }
        busy = true
        defer { busy = false }
        info = hdr ? "Exportando HDR…" : "Exportando…"
        let e = edit
        let props = photoProps
        let t0 = Date()
        let result: Result<Data, Error> = await Task.detached(priority: .userInitiated) {
            do {
                if hdr { return .success(try s.exportHDR(e, props: props)) }
                return .success(try s.exportSDR(e, props: props))
            } catch { return .failure(error) }
        }.value
        switch result {
        case .failure(let err):
            info = "Error al exportar: \(err.localizedDescription)"
        case .success(let data):
            let ok = await Library.saveToPhotos(data, type: hdr ? .heic : .jpeg)
            let mb = Double(data.count) / 1_000_000
            info = ok ? String(format: "Guardada en «%@» (%@) · %.1f MB · %.1f s", Library.albumName, hdr ? "HDR" : "SDR", mb, Date().timeIntervalSince(t0))
                      : "No se pudo guardar en Fotos (revisa el permiso)"
        }
    }

    // MARK: acciones de la galería

    /// Revela fotos de la galería a tamaño completo y abre la hoja de compartir.
    func share(_ ids: [UUID], hdr: Bool) async {
        busy = true
        defer { busy = false }
        var urls: [URL] = []
        for id in ids {
            guard let it = library.item(id), let data = library.originalData(it) else { continue }
            let typeId = it.typeId, e = it.edit
            let out: Data? = await Task.detached(priority: .userInitiated) { () -> Data? in
                guard let o = PhotoOpener.open(data: data, typeId: typeId) else { return nil }
                if hdr, let d = try? o.session.exportHDR(e, props: o.props) { return d }
                return try? o.session.exportSDR(e, props: o.props)
            }.value
            guard let d = out else { continue }
            let isHeic = d.count > 12 && String(data: d.subdata(in: 4..<12), encoding: .ascii)?.hasPrefix("ftyp") == true
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("Editor2-\(id.uuidString.prefix(8)).\(isHeic ? "heic" : "jpg")")
            try? d.write(to: url, options: .atomic)
            urls.append(url)
        }
        shareURLs = urls
    }

    func copyEdit(_ id: UUID) {
        guard let it = library.item(id) else { return }
        clipboard = it.edit
        info = "Ajustes copiados"
    }

    /// Pega los ajustes copiados (sin el recorte) en las fotos elegidas y rehace sus miniaturas.
    func paste(to ids: [UUID]) async {
        guard let c = clipboard else { return }
        busy = true
        defer { busy = false }
        for id in ids {
            guard let it = library.item(id), let data = library.originalData(it) else { continue }
            var e = c
            e.geo = it.edit.geo
            library.update(id, edit: e)
            let typeId = it.typeId
            let jpg: Data? = await Task.detached(priority: .utility) { PhotoOpener.open(data: data, typeId: typeId)?.session.thumbnail(e) }.value
            if let j = jpg { library.setThumbnail(id, jpeg: j) }
        }
    }

    func delete(_ ids: Set<UUID>) { library.remove(ids) }

    /// Rehace las miniaturas que falten (por ejemplo, fotos importadas de una copia sin miniatura).
    func ensureThumbnails() async {
        for it in library.items where library.thumbnail(it.id) == nil {
            guard let data = library.originalData(it) else { continue }
            let typeId = it.typeId, e = it.edit
            let jpg: Data? = await Task.detached(priority: .utility) { PhotoOpener.open(data: data, typeId: typeId)?.session.thumbnail(e) }.value
            if let j = jpg { library.setThumbnail(it.id, jpeg: j) }
        }
    }
}
