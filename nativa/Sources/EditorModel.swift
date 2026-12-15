import CoreImage
import Photos
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class EditorModel: ObservableObject {
    @Published var adjustments = Adjustments()
    @Published var source: CIImage?
    @Published var sourceID = 0
    @Published var info = "Elige una foto"
    @Published var busy = false

    func load(_ item: PhotosPickerItem) async {
        busy = true
        defer { busy = false }
        info = "Abriendo…"
        guard let data = try? await item.loadTransferable(type: Data.self) else { info = "No se pudo leer la foto"; return }
        let type = item.supportedContentTypes.first { $0.conforms(to: .rawImage) } ?? item.supportedContentTypes.first
        let isRaw = type?.conforms(to: .rawImage) ?? false
        let hint = type?.identifier
        let t0 = Date()
        let img = await Task.detached(priority: .userInitiated) {
            PhotoLoader.load(data: data, isRaw: isRaw, typeHint: hint)
        }.value
        guard let img else { info = "Formato no compatible"; return }
        source = img
        sourceID += 1
        adjustments = Adjustments()
        let mp = img.extent.width * img.extent.height / 1_000_000
        info = String(format: "%.0f × %.0f px · %.1f MP%@ · abierta en %.1f s",
                      img.extent.width, img.extent.height, mp, isRaw ? " · RAW" : "", Date().timeIntervalSince(t0))
    }

    func export() async {
        guard let src = source else { return }
        busy = true
        defer { busy = false }
        info = "Exportando a resolución completa…"
        let adj = adjustments
        let t0 = Date()
        let result: Result<Data, Error> = await Task.detached(priority: .userInitiated) {
            do {
                let out = ImageEngine.shared.apply(adj, to: src)
                return .success(try ImageEngine.shared.exportHEIC(out))
            } catch { return .failure(error) }
        }.value
        switch result {
        case .failure(let e):
            info = "Error al exportar: \(e.localizedDescription)"
        case .success(let data):
            let ok = await Self.save(data)
            let mb = Double(data.count) / 1_000_000
            info = ok ? String(format: "Guardada en Fotos · %.1f MB · %.1f s", mb, Date().timeIntervalSince(t0)) : "No se pudo guardar en Fotos (revisa el permiso)"
        }
    }

    private static func save(_ data: Data) async -> Bool {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { return false }
        return await withCheckedContinuation { cont in
            PHPhotoLibrary.shared().performChanges({
                let req = PHAssetCreationRequest.forAsset()
                let opts = PHAssetResourceCreationOptions()
                opts.uniformTypeIdentifier = UTType.heic.identifier
                req.addResource(with: .photo, data: data, options: opts)
            }, completionHandler: { ok, _ in cont.resume(returning: ok) })
        }
    }
}
