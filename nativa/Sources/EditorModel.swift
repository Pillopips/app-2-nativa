import CoreImage
import Photos
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

enum AppInfo {
    static var version: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "0"
    }
}

@MainActor
final class EditorModel: ObservableObject {
    @Published var edit = Edit() {
        didSet { if edit != oldValue { requestRender() } }
    }
    @Published var preview: CIImage?
    @Published var previewTick = 0
    @Published var info = "Elige una foto"
    @Published var busy = false
    @Published var hasPhoto = false
    @Published var comparing = false {
        didSet { if comparing != oldValue { requestRender() } }
    }
    /// Modo Recortar: se ve el encuadre completo (sin recortar) con el marco de recorte encima.
    @Published var cropMode = false {
        didSet { if cropMode != oldValue { requestRender() } }
    }
    @Published private(set) var photoW: Float = 1
    @Published private(set) var photoH: Float = 1
    @Published private(set) var canUndo = false
    @Published private(set) var canRedo = false
    private var history: [Edit] = [Edit()]
    private var hIdx = 0

    private var session: DevelopSession?
    private var pending: Edit?
    private var rendering = false

    init() {
        if let e = ImageEngine.shared.initError { info = "Error del motor: \(e)" }
    }

    func load(_ item: PhotosPickerItem) async {
        busy = true
        defer { busy = false }
        info = "Abriendo…"
        guard let data = try? await item.loadTransferable(type: Data.self) else { info = "No se pudo leer la foto"; return }
        let type = item.supportedContentTypes.first { $0.conforms(to: .rawImage) } ?? item.supportedContentTypes.first
        let isRaw = type?.conforms(to: .rawImage) ?? false
        let hint = type?.identifier
        let t0 = Date()
        let made: (DevelopSession, CGSize)? = await Task.detached(priority: .userInitiated) { () -> (DevelopSession, CGSize)? in
            guard let img = PhotoLoader.load(data: data, isRaw: isRaw, typeHint: hint),
                  let s = DevelopSession(image: img) else { return nil }
            return (s, img.extent.size)
        }.value
        guard let (s, size) = made else { info = "Formato no compatible"; return }
        session = s
        photoW = Float(s.width); photoH = Float(s.height)
        hasPhoto = true
        history = [Edit()]; hIdx = 0
        syncHistory()
        edit = Edit()
        requestRender()
        let mp = size.width * size.height / 1_000_000
        info = String(format: "%.0f × %.0f px · %.1f MP%@ · abierta en %.1f s",
                      size.width, size.height, mp, isRaw ? " · RAW" : "", Date().timeIntervalSince(t0))
    }

    /// Guarda el estado actual en el historial (se llama al soltar un deslizador o elegir un filtro).
    func commit() {
        guard edit != history[hIdx] else { return }
        if hIdx < history.count - 1 { history.removeSubrange((hIdx + 1)...) }
        history.append(edit)
        if history.count > 100 { history.removeFirst() }
        hIdx = history.count - 1
        syncHistory()
    }

    func undo() {
        commit()
        guard hIdx > 0 else { return }
        hIdx -= 1
        edit = history[hIdx]
        syncHistory()
    }

    func redo() {
        guard hIdx < history.count - 1 else { return }
        hIdx += 1
        edit = history[hIdx]
        syncHistory()
    }

    func resetAll() {
        edit = Edit()
        commit()
    }

    private func syncHistory() {
        canUndo = hIdx > 0
        canRedo = hIdx < history.count - 1
    }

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
            var e = e0
            if comparing { e = Edit(); e.geo = e0.geo }   // el original con el mismo encuadre
            let result: Result<CIImage, Error> = await Task.detached(priority: .userInitiated) {
                do { return .success(try s.preview(e, showAll: showAll)) } catch { return .failure(error) }
            }.value
            switch result {
            case .success(let img): preview = img; previewTick += 1
            case .failure(let err): info = "Error: \(err.localizedDescription)"
            }
        }
        rendering = false
    }

    func export(hdr: Bool) async {
        guard let s = session else { return }
        busy = true
        defer { busy = false }
        info = hdr ? "Exportando HDR a resolución completa…" : "Exportando a resolución completa…"
        let e = edit
        let t0 = Date()
        let result: Result<Data, Error> = await Task.detached(priority: .userInitiated) {
            do {
                if hdr { return .success(try s.exportHDR(e)) }
                return .success(try s.exportSDR(e))
            } catch { return .failure(error) }
        }.value
        switch result {
        case .failure(let err):
            info = "Error al exportar: \(err.localizedDescription)"
        case .success(let data):
            let ok = await Self.save(data, type: hdr ? .heic : .jpeg)
            let mb = Double(data.count) / 1_000_000
            info = ok ? String(format: "Guardada en Fotos (%@) · %.1f MB · %.1f s", hdr ? "HDR" : "SDR", mb, Date().timeIntervalSince(t0))
                      : "No se pudo guardar en Fotos (revisa el permiso)"
        }
    }

    private static func save(_ data: Data, type: UTType) async -> Bool {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { return false }
        return await withCheckedContinuation { cont in
            PHPhotoLibrary.shared().performChanges({
                let req = PHAssetCreationRequest.forAsset()
                let opts = PHAssetResourceCreationOptions()
                opts.uniformTypeIdentifier = type.identifier
                req.addResource(with: .photo, data: data, options: opts)
            }, completionHandler: { ok, _ in cont.resume(returning: ok) })
        }
    }
}
