import Foundation
import Photos
import UIKit
import UniformTypeIdentifiers

/// Una foto de la galería de la app: su original (copiado dentro de la app) y su edición, que nunca toca el original.
struct LibraryItem: Codable, Identifiable, Equatable {
    var id = UUID()
    var file: String            // nombre del original dentro de Documents/originals
    var typeId: String?         // UTType del original (para revelar RAW)
    var assetId: String?        // identificador en Fotos, si lo hay
    var name: String?           // nombre del archivo original (IMG_1234), si se conoce
    var edit = Edit()
    var added = Date()
    var modified = Date()
}

@MainActor
final class Library: ObservableObject {
    static let shared = Library()
    @Published private(set) var items: [LibraryItem] = []
    @Published private(set) var thumbTick = 0

    let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    var originalsDir: URL { docs.appendingPathComponent("originals", isDirectory: true) }
    var thumbsDir: URL { docs.appendingPathComponent("thumbs", isDirectory: true) }
    private var indexURL: URL { docs.appendingPathComponent("library.json") }

    init() {
        try? FileManager.default.createDirectory(at: originalsDir, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: thumbsDir, withIntermediateDirectories: true)
        if let d = try? Data(contentsOf: indexURL), let l = try? JSONDecoder().decode([LibraryItem].self, from: d) { items = l }
    }

    private func persist() {
        if let d = try? JSONEncoder().encode(items) { try? d.write(to: indexURL, options: .atomic) }
    }

    /// Añade una foto nueva copiando su original dentro de la app.
    func add(data: Data, type: UTType?, assetId: String?, name originalName: String? = nil) -> LibraryItem? {
        let id = UUID()
        let ext = type?.preferredFilenameExtension ?? "img"
        let name = "\(id.uuidString).\(ext)"
        do { try data.write(to: originalsDir.appendingPathComponent(name), options: .atomic) } catch { return nil }
        var item = LibraryItem(id: id, file: name, typeId: type?.identifier, assetId: assetId)
        item.name = originalName
        items.insert(item, at: 0)
        persist()
        return item
    }

    func update(_ id: UUID, edit: Edit) {
        guard let i = items.firstIndex(where: { $0.id == id }) else { return }
        if items[i].edit == edit { return }
        items[i].edit = edit
        items[i].modified = Date()
        persist()
    }

    func remove(_ ids: Set<UUID>) {
        for it in items where ids.contains(it.id) {
            try? FileManager.default.removeItem(at: originalsDir.appendingPathComponent(it.file))
            try? FileManager.default.removeItem(at: thumbURL(it.id))
        }
        items.removeAll { ids.contains($0.id) }
        persist()
    }

    func item(_ id: UUID) -> LibraryItem? { items.first { $0.id == id } }

    func originalData(_ it: LibraryItem) -> Data? { try? Data(contentsOf: originalsDir.appendingPathComponent(it.file)) }

    func thumbURL(_ id: UUID) -> URL { thumbsDir.appendingPathComponent("\(id.uuidString).jpg") }

    func thumbnail(_ id: UUID) -> UIImage? { UIImage(contentsOfFile: thumbURL(id).path) }

    func setThumbnail(_ id: UUID, jpeg: Data) {
        try? jpeg.write(to: thumbURL(id), options: .atomic)
        thumbTick += 1
    }

    // MARK: copia de seguridad (.efotos): cabecera JSON + originales + miniaturas, en un único archivo

    private static let magic = Data("EFOTOS2\n".utf8)

    private struct BackupHeader: Codable {
        var items: [LibraryItem]
        var looks: [OwnLook]
        var sizes: [String: Int]     // nombre de archivo -> bytes, en el orden de `order`
        var order: [String]
    }

    func makeBackup(looks: [OwnLook]) throws -> URL {
        var order: [String] = []
        var sizes: [String: Int] = [:]
        var blobs: [Data] = []
        for it in items {
            if let d = originalData(it) { order.append("o/" + it.file); sizes["o/" + it.file] = d.count; blobs.append(d) }
            if let t = try? Data(contentsOf: thumbURL(it.id)) {
                let k = "t/\(it.id.uuidString).jpg"
                order.append(k); sizes[k] = t.count; blobs.append(t)
            }
        }
        let header = try JSONEncoder().encode(BackupHeader(items: items, looks: looks, sizes: sizes, order: order))
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Editor2-\(f.string(from: Date())).efotos")
        FileManager.default.createFile(atPath: url.path, contents: nil)
        let h = try FileHandle(forWritingTo: url)
        defer { try? h.close() }
        h.write(Library.magic)
        var n = UInt64(header.count).littleEndian
        h.write(Data(bytes: &n, count: 8))
        h.write(header)
        for b in blobs { h.write(b) }
        return url
    }

    /// Restaura una copia: añade las fotos que no estén ya (por identificador) y devuelve los looks que traía.
    func restore(from url: URL) throws -> [OwnLook] {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        let all = try Data(contentsOf: url, options: .mappedIfSafe)
        let m = Library.magic
        guard all.count > m.count + 8, all.prefix(m.count) == m else { throw EngineError.msg("No es una copia de Editor 2") }
        var lenRaw: UInt64 = 0
        _ = withUnsafeMutableBytes(of: &lenRaw) { all.copyBytes(to: $0, from: m.count..<(m.count + 8)) }
        let len = Int(UInt64(littleEndian: lenRaw))
        let start = m.count + 8
        guard all.count >= start + len else { throw EngineError.msg("Copia incompleta") }
        let header = try JSONDecoder().decode(BackupHeader.self, from: all.subdata(in: start..<(start + len)))
        var pos = start + len
        var blobs: [String: Data] = [:]
        for k in header.order {
            let n = header.sizes[k] ?? 0
            guard pos + n <= all.count else { break }
            blobs[k] = all.subdata(in: pos..<(pos + n))
            pos += n
        }
        let have = Set(items.map { $0.id })
        for it in header.items.reversed() where !have.contains(it.id) {
            guard let d = blobs["o/" + it.file] else { continue }
            try? d.write(to: originalsDir.appendingPathComponent(it.file), options: .atomic)
            if let t = blobs["t/\(it.id.uuidString).jpg"] { try? t.write(to: thumbURL(it.id), options: .atomic) }
            items.insert(it, at: 0)
        }
        items.sort { $0.added > $1.added }
        persist()
        thumbTick += 1
        return header.looks
    }

    // MARK: Fotos

    static let albumName = "Editor de fotos"

    /// Guarda en Fotos dentro del álbum «Editor de fotos» (lo crea si no existe). Sin permiso de lectura, se guarda sin álbum.
    static func saveToPhotos(_ data: Data, type: UTType) async -> Bool {
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        if status == .authorized {
            let album = await findOrCreateAlbum()
            return await withCheckedContinuation { cont in
                PHPhotoLibrary.shared().performChanges({
                    let req = PHAssetCreationRequest.forAsset()
                    let opts = PHAssetResourceCreationOptions()
                    opts.uniformTypeIdentifier = type.identifier
                    req.addResource(with: .photo, data: data, options: opts)
                    if let album, let ph = req.placeholderForCreatedAsset,
                       let ch = PHAssetCollectionChangeRequest(for: album) {
                        ch.addAssets([ph] as NSArray)
                    }
                }, completionHandler: { ok, _ in cont.resume(returning: ok) })
            }
        }
        let add = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard add == .authorized || add == .limited || status == .limited else { return false }
        return await withCheckedContinuation { cont in
            PHPhotoLibrary.shared().performChanges({
                let req = PHAssetCreationRequest.forAsset()
                let opts = PHAssetResourceCreationOptions()
                opts.uniformTypeIdentifier = type.identifier
                req.addResource(with: .photo, data: data, options: opts)
            }, completionHandler: { ok, _ in cont.resume(returning: ok) })
        }
    }

    private static func findOrCreateAlbum() async -> PHAssetCollection? {
        let opts = PHFetchOptions()
        opts.predicate = NSPredicate(format: "title = %@", albumName)
        if let a = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: opts).firstObject { return a }
        let localId: String? = await withCheckedContinuation { cont in
            var placeholder: PHObjectPlaceholder?
            PHPhotoLibrary.shared().performChanges({
                placeholder = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: albumName).placeholderForCreatedAssetCollection
            }, completionHandler: { ok, _ in cont.resume(returning: ok ? placeholder?.localIdentifier : nil) })
        }
        guard let id = localId else { return nil }
        return PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [id], options: nil).firstObject
    }
}
