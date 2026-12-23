import Foundation
import ImageIO
import Photos
import UIKit
import UniformTypeIdentifiers

/// Una foto de la galería de la app: su original (copiado dentro de la app) y su edición, que nunca toca el original.
struct LibraryItem: Codable, Identifiable, Equatable {
    private enum K: String, CodingKey { case id, file, typeId, assetId, name, edit, added, modified, hdr }
    var id = UUID()
    var file: String            // nombre del original dentro de Documents/originals
    var typeId: String?         // UTType del original (para revelar RAW)
    var assetId: String?        // identificador en Fotos, si lo hay
    var name: String?           // nombre del archivo original (IMG_1234), si se conoce
    var hdr: Bool?              // la última vez se editó viendo el HDR
    var edit = Edit()
    var added = Date()
    var modified = Date()

    init(id: UUID = UUID(), file: String, typeId: String?, assetId: String?) {
        self.id = id; self.file = file; self.typeId = typeId; self.assetId = assetId
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: K.self)
        id = try c.decode(UUID.self, forKey: .id)
        file = try c.decode(String.self, forKey: .file)
        typeId = (try? c.decodeIfPresent(String.self, forKey: .typeId)) ?? nil
        assetId = (try? c.decodeIfPresent(String.self, forKey: .assetId)) ?? nil
        name = (try? c.decodeIfPresent(String.self, forKey: .name)) ?? nil
        edit = (try? c.decodeIfPresent(Edit.self, forKey: .edit)) ?? Edit()
        added = (try? c.decodeIfPresent(Date.self, forKey: .added)) ?? Date()
        modified = (try? c.decodeIfPresent(Date.self, forKey: .modified)) ?? Date()
        hdr = (try? c.decodeIfPresent(Bool.self, forKey: .hdr)) ?? nil
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: K.self)
        try c.encode(id, forKey: .id); try c.encode(file, forKey: .file)
        try c.encodeIfPresent(typeId, forKey: .typeId); try c.encodeIfPresent(assetId, forKey: .assetId)
        try c.encodeIfPresent(name, forKey: .name); try c.encode(edit, forKey: .edit)
        try c.encode(added, forKey: .added); try c.encode(modified, forKey: .modified)
        try c.encodeIfPresent(hdr, forKey: .hdr)
    }

    /// Nombre de archivo seguro (UUID.ext): nada de rutas que salgan de la carpeta de originales.
    var fileIsSafe: Bool {
        let base = (file as NSString).deletingPathExtension
        return !file.contains("/") && !file.contains("..") && UUID(uuidString: base) != nil
    }
}

/// Lista tolerante: un elemento dañado se descarta sin perder los demás.
struct Lenient<T: Decodable>: Decodable {
    let value: T?
    init(from decoder: Decoder) throws { value = try? T(from: decoder) }
}

@MainActor
final class Library: ObservableObject {
    static let shared = Library()
    @Published private(set) var items: [LibraryItem] = []
    @Published private(set) var thumbTick = 0

    let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    var originalsDir: URL { docs.appendingPathComponent("originals", isDirectory: true) }
    var thumbsDir: URL { docs.appendingPathComponent("thumbs", isDirectory: true) }
    /// Versión grande (2048 px) con los ajustes, para la vista previa a pantalla completa de la galería.
    var previewsDir: URL { FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("previews", isDirectory: true) }
    private var indexURL: URL { docs.appendingPathComponent("library.json") }

    init() {
        try? FileManager.default.createDirectory(at: originalsDir, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: thumbsDir, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: previewsDir, withIntermediateDirectories: true)
        if let d = try? Data(contentsOf: indexURL) {
            if let l = try? JSONDecoder().decode([Lenient<LibraryItem>].self, from: d) {
                items = l.compactMap { $0.value }.filter { $0.fileIsSafe }
                // fotos de capas que ya no usa nadie (solo si el índice se ha leído bien)
                let keep = Set(items.flatMap { $0.edit.layers.compactMap { $0.img } })
                DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 5) { LayerImages.shared.prune(keep: keep) }
            } else {
                // índice ilegible: se guarda aparte en vez de sobrescribirlo
                let f = DateFormatter(); f.dateFormat = "yyyyMMdd-HHmmss"
                try? FileManager.default.moveItem(at: indexURL, to: docs.appendingPathComponent("library-dañado-\(f.string(from: Date())).json"))
            }
        }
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
        dropPreview(id)
        persist()
    }

    func setType(_ id: UUID, _ typeId: String?) {
        guard let i = items.firstIndex(where: { $0.id == id }), items[i].typeId != typeId else { return }
        items[i].typeId = typeId
        dropPreview(id)
        persist()
    }

    func setHDR(_ id: UUID, _ on: Bool) {
        guard let i = items.firstIndex(where: { $0.id == id }), items[i].hdr != on else { return }
        items[i].hdr = on
        dropPreview(id)
        persist()
    }

    func remove(_ ids: Set<UUID>) {
        for it in items where ids.contains(it.id) {
            try? FileManager.default.removeItem(at: originalsDir.appendingPathComponent(it.file))
            try? FileManager.default.removeItem(at: thumbURL(it.id))
            try? FileManager.default.removeItem(at: maskURL(it.id))
            dropPreview(it.id)
            thumbCache[it.id] = nil
            sizeCache[it.file] = nil
        }
        items.removeAll { ids.contains($0.id) }
        persist()
    }

    func item(_ id: UUID) -> LibraryItem? { items.first { $0.id == id } }

    func originalData(_ it: LibraryItem) -> Data? { try? Data(contentsOf: originalsDir.appendingPathComponent(it.file)) }

    func thumbURL(_ id: UUID) -> URL { thumbsDir.appendingPathComponent("\(id.uuidString).jpg") }

    /// Trazos del pincel de una foto (comprimidos), junto a los originales.
    func maskURL(_ id: UUID) -> URL { originalsDir.appendingPathComponent("mask-\(id.uuidString).bin") }
    func maskData(_ id: UUID) -> Data? { try? Data(contentsOf: maskURL(id)) }
    func setMask(_ id: UUID, _ d: Data?) {
        let had = FileManager.default.fileExists(atPath: maskURL(id).path)
        if let d { try? d.write(to: maskURL(id), options: .atomic) } else { try? FileManager.default.removeItem(at: maskURL(id)) }
        if had || d != nil { dropPreview(id) }
    }

    func previewURL(_ id: UUID) -> URL { previewsDir.appendingPathComponent("\(id.uuidString).jpg") }
    func preview(_ id: UUID) -> UIImage? { UIImage(contentsOfFile: previewURL(id).path) }
    func setPreview(_ id: UUID, jpeg: Data) { try? jpeg.write(to: previewURL(id), options: .atomic) }
    func dropPreview(_ id: UUID) { try? FileManager.default.removeItem(at: previewURL(id)) }

    private var sizeCache: [String: Int64] = [:]
    /// Bytes que ocupan los originales guardados en la app.
    func bytes(_ it: LibraryItem) -> Int64 {
        if let b = sizeCache[it.file] { return b }
        let b = ((try? FileManager.default.attributesOfItem(atPath: originalsDir.appendingPathComponent(it.file).path))?[.size] as? NSNumber)?.int64Value ?? 0
        sizeCache[it.file] = b
        return b
    }
    var totalBytes: Int64 { items.reduce(0) { $0 + bytes($1) } }

    private var thumbCache: [UUID: UIImage] = [:]

    func thumbnail(_ id: UUID) -> UIImage? {
        if let t = thumbCache[id] { return t }
        guard let t = UIImage(contentsOfFile: thumbURL(id).path) else { return nil }
        thumbCache[id] = t
        return t
    }

    /// `redraw`: false cuando se cambian muchas seguidas (al acabar se llama una vez a `redrawThumbs`).
    func setThumbnail(_ id: UUID, jpeg: Data, redraw: Bool = true) {
        try? jpeg.write(to: thumbURL(id), options: .atomic)
        thumbCache[id] = nil
        if redraw { thumbTick += 1 }
    }
    func redrawThumbs() { thumbTick += 1 }

    /// Miniatura de las versiones anteriores a la 0.38 (480 px): en la rejilla 3x3 las fotos horizontales se verían borrosas.
    func isOldThumb(_ id: UUID) -> Bool {
        guard let t = thumbnail(id) else { return false }
        return max(t.size.width, t.size.height) * t.scale == 480
    }

    /// Miniatura de la rejilla sacada de la vista previa grande ya guardada (mucho más rápido que revelar la foto otra vez).
    nonisolated static func thumbFromPreview(_ url: URL) -> Data? {
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let o: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceCreateThumbnailWithTransform: true,
                                  kCGImageSourceThumbnailMaxPixelSize: 720]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, o as CFDictionary) else { return nil }
        return UIImage(cgImage: cg).jpegData(compressionQuality: 0.8)
    }

    // MARK: copia de seguridad (.efotos): cabecera JSON + originales + miniaturas, en un único archivo

    nonisolated static let backupMagic = Data("EFOTOS2\n".utf8)

    struct BackupHeader: Codable {
        var items: [LibraryItem]
        var looks: [OwnLook]
        var sizes: [String: Int]     // nombre de archivo -> bytes, en el orden de `order`
        var order: [String]
    }

    /// Escribe la copia leyendo y copiando cada archivo por partes (no carga los originales en memoria).
    nonisolated static func writeBackup(items: [LibraryItem], looks: [OwnLook], originals: URL, thumbs: URL) throws -> URL {
        let fm = FileManager.default
        var order: [String] = []
        var sizes: [String: Int] = [:]
        var sources: [URL] = []
        for it in items where it.fileIsSafe {
            let o = originals.appendingPathComponent(it.file)
            if let n = (try? fm.attributesOfItem(atPath: o.path)[.size] as? NSNumber)?.intValue {
                order.append("o/" + it.file); sizes["o/" + it.file] = n; sources.append(o)
            }
            let t = thumbs.appendingPathComponent("\(it.id.uuidString).jpg")
            if let n = (try? fm.attributesOfItem(atPath: t.path)[.size] as? NSNumber)?.intValue {
                let k = "t/\(it.id.uuidString).jpg"
                order.append(k); sizes[k] = n; sources.append(t)
            }
            let mk = originals.appendingPathComponent("mask-\(it.id.uuidString).bin")
            if let n = (try? fm.attributesOfItem(atPath: mk.path)[.size] as? NSNumber)?.intValue {
                order.append("k/\(it.id.uuidString)"); sizes["k/\(it.id.uuidString)"] = n; sources.append(mk)
            }
            // fotos de las capas
            for L in it.edit.layers {
                guard let img = L.img, LayerImages.isSafe(img), sizes["l/" + img] == nil else { continue }
                let u = originals.appendingPathComponent(img)
                if let n = (try? fm.attributesOfItem(atPath: u.path)[.size] as? NSNumber)?.intValue {
                    order.append("l/" + img); sizes["l/" + img] = n; sources.append(u)
                }
            }
        }
        let header = try JSONEncoder().encode(BackupHeader(items: items, looks: looks, sizes: sizes, order: order))
        let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"
        let url = fm.temporaryDirectory.appendingPathComponent("Editor2-\(f.string(from: Date())).efotos")
        try? fm.removeItem(at: url)
        guard fm.createFile(atPath: url.path, contents: nil) else { throw EngineError.msg("No se pudo crear el archivo") }
        let h = try FileHandle(forWritingTo: url)
        defer { try? h.close() }
        try h.write(contentsOf: backupMagic)
        var n = UInt64(header.count).littleEndian
        try h.write(contentsOf: Data(bytes: &n, count: 8))
        try h.write(contentsOf: header)
        for src in sources {
            let r = try FileHandle(forReadingFrom: src)
            defer { try? r.close() }
            while let chunk = try r.read(upToCount: 4 << 20), !chunk.isEmpty { try h.write(contentsOf: chunk) }
        }
        return url
    }

    /// Lee una copia por partes, comprobando tamaños y nombres. Devuelve los elementos nuevos y los looks.
    nonisolated static func readBackup(from url: URL, existing: Set<UUID>, originals: URL, thumbs: URL) throws -> ([LibraryItem], [OwnLook]) {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        let fm = FileManager.default
        let total = ((try? fm.attributesOfItem(atPath: url.path)[.size] as? NSNumber)?.int64Value) ?? 0
        let h = try FileHandle(forReadingFrom: url)
        defer { try? h.close() }
        let m = backupMagic
        guard let magic = try h.read(upToCount: m.count), magic == m else { throw EngineError.msg("No es una copia de Editor 2") }
        guard let lenData = try h.read(upToCount: 8), lenData.count == 8 else { throw EngineError.msg("Copia incompleta") }
        var lenRaw: UInt64 = 0
        _ = withUnsafeMutableBytes(of: &lenRaw) { lenData.copyBytes(to: $0) }
        let len = UInt64(littleEndian: lenRaw)
        guard len > 0, len < 64 << 20, Int64(len) <= total - Int64(m.count + 8) else { throw EngineError.msg("Copia dañada") }
        guard let hd = try h.read(upToCount: Int(len)), hd.count == Int(len) else { throw EngineError.msg("Copia incompleta") }
        let header = try JSONDecoder().decode(BackupHeader.self, from: hd)
        var have = existing
        var wanted: [String: URL] = [:]       // clave del bloque -> destino (solo de las fotos que faltan)
        var newItems: [LibraryItem] = []
        for it in header.items where it.fileIsSafe && !have.contains(it.id) {
            have.insert(it.id)
            newItems.append(it)
            wanted["o/" + it.file] = originals.appendingPathComponent(it.file)
            wanted["t/\(it.id.uuidString).jpg"] = thumbs.appendingPathComponent("\(it.id.uuidString).jpg")
            wanted["k/\(it.id.uuidString)"] = originals.appendingPathComponent("mask-\(it.id.uuidString).bin")
            for L in it.edit.layers {
                guard let img = L.img, LayerImages.isSafe(img) else { continue }
                let dst = originals.appendingPathComponent(img)
                if !fm.fileExists(atPath: dst.path) { wanted["l/" + img] = dst }
            }
        }
        var written = Set<String>()
        for k in header.order {
            guard let n = header.sizes[k], n >= 0 else { throw EngineError.msg("Copia dañada") }
            if let dst = wanted[k] {
                fm.createFile(atPath: dst.path, contents: nil)
                let w = try FileHandle(forWritingTo: dst)
                var left = n
                while left > 0 {
                    guard let chunk = try h.read(upToCount: min(left, 4 << 20)), !chunk.isEmpty else { break }
                    try w.write(contentsOf: chunk)
                    left -= chunk.count
                }
                try? w.close()
                if left == 0 { written.insert(k) } else { try? fm.removeItem(at: dst) }
            } else {
                try h.seek(toOffset: try h.offset() + UInt64(n))
            }
        }
        let ok = newItems.filter { written.contains("o/" + $0.file) }
        return (ok, header.looks)
    }

    func makeBackup(looks: [OwnLook]) async throws -> URL {
        let its = items, o = originalsDir, t = thumbsDir
        return try await Task.detached(priority: .userInitiated) {
            try Library.writeBackup(items: its, looks: looks, originals: o, thumbs: t)
        }.value
    }

    /// Restaura una copia: añade las fotos que no estén ya y devuelve los looks que traía.
    func restore(from url: URL) async throws -> [OwnLook] {
        let have = Set(items.map { $0.id }), o = originalsDir, t = thumbsDir
        let (newItems, looks) = try await Task.detached(priority: .userInitiated) {
            try Library.readBackup(from: url, existing: have, originals: o, thumbs: t)
        }.value
        let now = Set(items.map { $0.id })
        items.append(contentsOf: newItems.filter { !now.contains($0.id) })
        items.sort { $0.added > $1.added }
        persist()
        thumbTick += 1
        return looks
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
        var found: PHAssetCollection?
        PHAssetCollection.fetchAssetCollections(with: .album, subtype: .albumRegular, options: opts).enumerateObjects { c, _, stop in
            if c.canPerform(.addContent) { found = c; stop.pointee = true }
        }
        if let a = found { return a }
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
