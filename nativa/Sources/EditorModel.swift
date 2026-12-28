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
    let typeId: String?
    var camera = false          // RAW que Apple no sabe abrir: es el JPG que la cámara guarda dentro
}

enum PhotoOpener {
    static func open(data: Data, typeId: String?) -> OpenedPhoto? {
        var type = typeId.flatMap { UTType($0) }
        // las fotos importadas antes de la 0.39 pueden tener un RAW apuntado como TIFF
        if !(type?.conforms(to: .rawImage) ?? false), let k = RawSniffer.kind(data) { type = UTType(k) ?? type }
        guard let p = PhotoLoader.load(data: data, type: type), let s = DevelopSession(image: p.image) else { return nil }
        let isRaw = p.raw
        var props: [String: Any] = [:]
        var hdr = false
        if let src = CGImageSourceCreateWithData(data as CFData, type.map { [kCGImageSourceTypeIdentifierHint: $0.identifier] as CFDictionary }) {
            props = (CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [String: Any]) ?? [:]
            if CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, kCGImageAuxiliaryDataTypeHDRGainMap) != nil { hdr = true }
            if #available(iOS 18.0, *) {
                if CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, kCGImageAuxiliaryDataTypeISOGainMap) != nil { hdr = true }
            }
        }
        return OpenedPhoto(session: s, isRaw: isRaw, isHDR: hdr || isRaw, props: props, typeId: type?.identifier, camera: p.camera)
    }
}

@MainActor
final class EditorModel: ObservableObject {
    @Published var edit = Edit() {
        didSet {
            if edit.maskVer != maskShown { syncMask(to: edit.maskVer) }
            if edit != oldValue { requestRender() }
        }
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
        didSet { if hdrView != oldValue { requestRender() }; watchRoom() }
    }
    /// Cuánto del brillo extra del HDR puede dar la pantalla ahora mismo (0…1). Con el brillo muy alto o ahorrando batería casi no le queda
    /// margen: antes todo lo que no cabía salía blanco (la luna, quemada en la app y bien en el archivo). Fotos lo reparte igual.
    private var hdrRoom: Float = 0.15
    private var roomTimer: Timer?

    /// Mientras se ve en HDR, mira cuatro veces por segundo el margen de la pantalla y vuelve a pintar solo si ha cambiado.
    private func watchRoom() {
        if !hdrView { roomTimer?.invalidate(); roomTimer = nil; return }
        guard roomTimer == nil else { return }
        let t = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in Task { @MainActor in self?.checkRoom() } }
        RunLoop.main.add(t, forMode: .common)
        roomTimer = t
        checkRoom()
    }

    private func checkRoom() {
        let k = Self.roomShare(Float(UIScreen.main.currentEDRHeadroom))
        guard abs(k - hdrRoom) > 0.03 || (k == 1) != (hdrRoom == 1) else { return }
        hdrRoom = k
        if session != nil && hdrView && !cropMode { requestRender() }
    }

    /// Margen de la pantalla (veces el blanco) → parte del brillo extra que cabe. El HDR de la app sube como mucho 1,3 pasos.
    /// Nunca baja del todo a cero: así la pantalla sabe que hay HDR y da el margen que tenga.
    nonisolated static func roomShare(_ headroom: Float) -> Float {
        let k = log2(max(1, headroom)) / 1.3
        return k > 0.97 ? 1 : max(0.15, k)
    }
    /// La foto admite HDR (trae mapa de ganancia o es RAW) y el sistema puede escribirlo (iOS 18).
    @Published private(set) var hdrCapable = false
    @Published private(set) var photoW: Float = 1
    @Published private(set) var photoH: Float = 1
    @Published private(set) var photoProps: [String: Any] = [:]
    @Published private(set) var canUndo = false
    @Published private(set) var canRedo = false
    @Published var shareURLs: [URL] = []
    @Published private(set) var photoName = ""
    @Published private(set) var thumbs: [String: UIImage] = [:]
    private var thumbsPending: Set<String> = []
    private var thumbQueue: [String?] = []
    private var thumbsFilling = false
    private var thumbsInFlight: Set<UUID> = []
    private var thumbWorking = false
    @Published var clipboard: Edit?

    private var history: [Edit] = [Edit()]
    private var hIdx = 0
    /// Pasos que se han caído por el principio del historial (tope de 100). Las marcas de las herramientas cuentan
    /// desde el principio de verdad (hIdx + hBase), así siguen apuntando al paso correcto aunque se pase de 100.
    private var hBase = 0
    /// Lo que había al abrir la herramienta, por si su paso ya se ha caído del historial.
    private var markEdit: (mark: Int, edit: Edit)?
    var session: DevelopSession?

    // MARK: pincel (como en la web): modo, tamaño, suavidad, flujo y opacidad; la máscara vive en la sesión de la foto abierta
    @Published var brushOn = false {           // la herramienta Pincel está a la vista: un dedo pinta
        didSet { if brushOn != oldValue { session?.previewNoFrame = brushOn || moonOn; if !brushOn { brushShowMask = false }; requestRender() } }
    }
    @Published var brushMode: BrushMask.Mode = .dark
    @Published var brushSize: Float = 0.55
    @Published var brushSoft: Float = 1          // borde del todo difuminado
    @Published var brushFlow: Float = 0.5
    @Published var brushOp: Float = 0.2          // cada trazo cambia poco; se va sumando (como VSCO)
    @Published var brushShowMask = false {
        didSet { if brushShowMask != oldValue { session?.maskView = brushShowMask; requestRender() } }
    }
    var maskShown = 0                                  // versión de la máscara que hay pintada ahora
    var maskPatches: [Int: (parent: Int, patch: BrushMask.Patch)] = [:]
    var maskNext = 1
    var stroke: BrushMask.Stroke?
    // MARK: luna (la herramienta: ver MoonFocus)
    enum MoonState { case looking, found, none, missed, missedNone }      // `missed`: donde se ha tocado no hay ninguna (y sigue la de antes, o no)
    @Published var moonState = MoonState.looking
    @Published var moonMark: MoonMark?
    @Published var moonOn = false {            // la herramienta Luna está a la vista: sin marco, como con el pincel, y tocar la foto la señala
        didSet {
            guard moonOn != oldValue else { return }
            session?.previewNoFrame = moonOn || brushOn
            moonMark = nil
            requestRender()
        }
    }
    private var pending: Edit?
    private var rendering = false
    let library = Library.shared

    init() {
        if let e = ImageEngine.shared.initError { info = "Error del motor: \(e)" }
    }

    // MARK: abrir y cerrar

    /// Importa fotos de la fototeca a la galería de la app. Con una sola, la abre; con varias, las deja en el Estudio.
    func importPhotos(_ picks: [PickedPhoto]) async {
        guard !picks.isEmpty, !busy else { return }
        busy = true
        if picks.count == 1 {
            let id = await addPicked(picks[0])
            busy = false
            if let id { await open(id) }
            return
        }
        var ok = 0
        for (n, p) in picks.enumerated() {
            batchMsg = "Importando… \(n + 1) de \(picks.count)"
            if await addPicked(p) != nil { ok += 1 }
        }
        busy = false; batchMsg = ""
        info = ok == picks.count ? "\(ok) fotos importadas" : "\(ok) de \(picks.count) fotos importadas"
        await ensureThumbnails()
    }

    /// Recoge las fotos que llegan por «Compartir» (complemento Editor2Share). Con una sola y sin otra foto abierta, la abre.
    func receiveShared() async {
        guard !busy else { return }
        let got = ShareInbox.takeAll()
        guard !got.isEmpty else { return }
        var ids: [UUID] = []
        for (data, name) in got {
            var type: UTType? = nil
            if let src = CGImageSourceCreateWithData(data as CFData, nil), let t = CGImageSourceGetType(src) { type = UTType(t as String) }
            if let it = library.add(data: data, type: type, assetId: nil, name: name) { ids.append(it.id) }
        }
        if ids.count == 1 && !hasPhoto {
            await open(ids[0])
        } else if !ids.isEmpty {
            info = ids.count == 1 ? "1 foto recibida en el Estudio" : "\(ids.count) fotos recibidas en el Estudio"
            if !hasPhoto { await ensureThumbnails() }
        } else {
            info = "No se pudieron leer las fotos compartidas"
        }
    }

    /// Copia una foto elegida a la galería de la app (sin abrirla).
    private func addPicked(_ pick: PickedPhoto) async -> UUID? {
        guard let p = await pick.load() else { info = "No se pudo leer la foto (si está en iCloud, hace falta conexión)"; return nil }
        // el tipo se saca de los bytes que de verdad han llegado (no de lo que se anuncia)
        guard let it = library.add(data: p.data, type: PhotoLoader.type(of: p.data), assetId: p.id, name: p.name) else { info = "No hay espacio para copiar la foto"; return nil }
        return it.id
    }

    func open(_ id: UUID) async {
        guard let it = library.item(id), let data = library.originalData(it) else { info = "No se encuentra el original"; return }
        busy = true
        defer { busy = false }
        let t0 = Date()
        let typeId = it.typeId
        let opened: OpenedPhoto? = await Task.detached(priority: .userInitiated) { PhotoOpener.open(data: data, typeId: typeId) }.value
        guard let o = opened else { info = "Formato no compatible"; return }
        if o.typeId != typeId { library.setType(id, o.typeId) }
        o.session.fileName = it.name
        session = o.session
        photoW = Float(o.session.width); photoH = Float(o.session.height)
        photoProps = o.props
        thumbs = [:]; thumbsPending = []; thumbQueue = []
        photoName = it.name ?? Self.dateName(o.props) ?? "Foto"
        if #available(iOS 18.0, *) { hdrCapable = o.isHDR } else { hdrCapable = false }
        hdrView = hdrCapable && (it.hdr ?? true)
        openItem = id
        hasPhoto = true
        var e0 = it.edit
        openedStored = it.edit; openedMask = library.maskData(id)
        e0.maskVer = 0
        maskPatches = [:]; maskShown = 0; maskNext = 1; stroke = nil
        o.session.mask = library.maskData(id).flatMap { BrushMask.unpack($0, photoW: o.session.width, photoH: o.session.height) }
        o.session.previewNoFrame = brushOn
        openedEdit = e0
        history = [e0]; hIdx = 0; hBase = 0; markEdit = nil
        syncHistory()
        edit = e0
        requestRender()
        let mp = Double(o.session.width * o.session.height) / 1_000_000
        info = String(format: "%d × %d · %.1f MP%@ · %.1f s", o.session.width, o.session.height, mp, o.isRaw ? " · RAW" : "",
                      Date().timeIntervalSince(t0))
        if o.camera { info = "Apple no abre este RAW: se usa el JPG de la cámara" }
    }

    /// La edición con la que se abrió la foto (para descartar los cambios al salir).
    private var openedEdit = Edit()
    private var openedStored = Edit()           // tal cual estaba guardada (la edición se guarda sola a cada paso)
    private var openedMask: Data?
    /// ¿Ha cambiado algo desde que se abrió la foto?
    var hasChanges: Bool { hasPhoto && edit != openedEdit }

    /// Vuelve a la galería SIN guardar: la foto queda como estaba antes de entrar a editar.
    func discardAndClose() {
        if let id = openItem {
            library.update(id, edit: openedStored)
            library.setMask(id, openedMask)
        }
        leave()
    }

    /// Vuelve a la galería guardando la edición y su miniatura.
    func close() {
        commit()
        if let id = openItem, let s = session {
            library.update(id, edit: edit)
            library.setMask(id, s.mask?.pack())
            s.previewNoFrame = false; s.maskView = false        // la miniatura lleva el marco y no las zonas del pincel
            library.setHDR(id, hdrView)
            if let f = edit.filterId, f != openedEdit.filterId { EditorPrefs.shared.countUse(f) }      // para «Más usados»
            let e = edit, props = photoProps, hdr = hdrView
            thumbsInFlight.insert(id)
            Task {
                defer { thumbsInFlight.remove(id) }
                let out: (Data?, Data?) = await Task.detached(priority: .utility) { () -> (Data?, Data?) in
                    let d = s.thumbnail(e, props: props, hdrBase: hdr)
                    let big = s.thumbnail(e, props: props, hdrBase: hdr, side: 2048)
                    ImageEngine.shared.trim()
                    return (d, big)
                }.value
                if let j = out.0, library.item(id) != nil { library.setThumbnail(id, jpeg: j) }
                if let b = out.1, library.item(id) != nil { library.setPreview(id, jpeg: b) }
            }
        }
        leave()
    }

    private func leave() {
        thumbQueue = []
        info = ""                                  // las medidas de la foto no se quedan en la galería
        openItem = nil
        hasPhoto = false
        preview = nil
        session = nil
        cropMode = false
        roomTimer?.invalidate(); roomTimer = nil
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

    /// Pide la miniatura de un filtro; se hacen de una en una para no frenar la vista previa.
    func loadThumb(_ filterId: String?) {
        let key = filterId ?? ""
        guard thumbs[key] == nil, !thumbsPending.contains(key), session != nil else { return }
        thumbsPending.insert(key)
        thumbQueue.append(filterId)
        if !thumbWorking {
            thumbWorking = true
            Task { await runThumbs() }
        }
    }

    private func runThumbs() async {
        while !thumbQueue.isEmpty {
            let f = thumbQueue.removeLast()          // la última pedida es la que está a la vista
            guard let s = session else { break }
            let cg: CGImage? = await Task.detached(priority: .utility) { s.filterThumb(f) }.value
            if s === session, let cg { thumbs[f ?? ""] = UIImage(cgImage: cg) }
            if s === session { thumbsPending.remove(f ?? "") }
        }
        thumbWorking = false
    }

    // MARK: valores que enseñan los deslizadores (los de Dream enseñan el valor efectivo, con el look incluido)

    /// Ajustes que enseñan el valor efectivo (el del look incluido): Dream y el grano. Así, si el filtro trae grano, se ve
    /// en el deslizador y bajarlo a 0 lo quita de verdad. El resto enseña solo tus ajustes (el filtro va aparte, como en VSCO).
    static func showsEffective(_ id: String) -> Bool { id.hasPrefix("dz") || LookLibrary.grainKeys.contains(id) }

    func shown(_ i: Int) -> Float {
        guard i < edit.v.count, i < ParamTable.defs.count else { return 0 }
        guard Self.showsEffective(ParamTable.defs[i].id), LookLibrary.look(for: edit.filterId) != nil else { return edit[i] }
        return LookLibrary.effective(edit).edit.v[i]
    }

    func setShown(_ i: Int, _ v: Float) {
        guard i < edit.v.count, i < ParamTable.defs.count else { return }
        guard Self.showsEffective(ParamTable.defs[i].id) else { edit[i] = v; return }
        edit[i] = v - LookLibrary.layerDelta(i, edit)
    }

    /// Restablece ajustes; si entre ellos está el grano, quita también el grano que trae el filtro.
    func reset(_ ids: [String]) {
        var e = edit
        for id in ids { if let i = ParamTable.index[id] { e[i] = ParamTable.defs[i].def } }
        if ids.contains(where: { LookLibrary.grainKeys.contains($0) }) && LookLibrary.lookHasGrain(e) { e.fGrain = 0 }
        edit = e
        commit()
    }

    // MARK: modo herramienta: ✕ vuelve exactamente a como estaba, sin dejar rastro en el historial

    /// Marca el punto del historial al abrir una herramienta.
    func focusMark() -> Int {
        commit()
        markEdit = (hIdx + hBase, history[hIdx])
        return hIdx + hBase
    }

    /// ✕: vuelve a la marca y descarta lo hecho desde entonces.
    func revert(to mark: Int) {
        let m = mark - hBase
        if m >= 0 && m < history.count {
            if hIdx > m { history.removeSubrange((m + 1)...) }
            hIdx = m
            edit = history[m]
        } else if let k = markEdit, k.mark == mark {
            // el paso de la marca ya no está en el historial: se vuelve a lo guardado al abrir
            history = [k.edit]; hIdx = 0; hBase = mark
            edit = k.edit
        } else { return }
        syncHistory()
        if let id = openItem { library.update(id, edit: edit) }
    }

    /// Elegir un tipo de grano sustituye al grano del look (como en la web).
    func applyGrainType(_ gt: GrainType) {
        edit.fGrain = 0
        for id in LookLibrary.grainKeys {
            if let i = ParamTable.index[id] { edit[i] = gt.p[id] ?? ParamTable.defs[i].def }
        }
        commit()
    }

    /// Elegir un filtro o look: empieza al 100 % (como en VSCO); si trae grano propio y habías quitado el suyo por un tipo de grano, vuelve el del look.
    func pickFilter(_ fid: String?) {
        var e = edit
        e.filterId = fid
        e.strength = 1                    // un filtro nuevo empieza al 100 %
        e.fChar = 0; e.fWarm = 0          // y sin Carácter ni Calidez
        e.fxSil = 0; e.fxBlur = 1; e.fxPal = 0; e.fxGrain = 1
        e.fxSharp = StyleFXKind.startSharp(fid)           // «Dream · sujeto nítido» e Impreso 70 empiezan con el sujeto enfocado
        // tus ajustes no cambian al elegir filtro: si ya has puesto grano, se queda el tuyo y el del look no se suma
        // (se puede subir luego en el panel del look); si no has puesto grano, entra el del look
        if LookLibrary.lookHasGrain(e) { e.fGrain = e[P.grain] > 0 ? 0 : 1 }
        edit = e
        commit()
    }

    /// Guarda la edición de la foto abierta como fórmula (con su miniatura antes | después).
    func saveLook(_ name: String) {
        commit()
        let n = name.trimmingCharacters(in: .whitespaces)
        let l = OwnLookStore.shared.add(name: n.isEmpty ? "Fórmula \(OwnLookStore.shared.looks.count + 1)" : n, edit: edit)
        info = "Fórmula «\(l.name)» guardada"
        guard let s = session else { return }
        let e = edit, props = photoProps
        let before: Edit = { var b = Edit(); b.geo = e.geo; return b }()
        Task {
            let jpg: Data? = await Task.detached(priority: .utility) { () -> Data? in
                guard let a = s.thumbnail(before, props: props, side: 260), let b = s.thumbnail(e, props: props, side: 260) else { return nil }
                return OwnLookStore.splitThumb(before: a, after: b)
            }.value
            if let jpg { OwnLookStore.shared.setThumb(l.id, jpg) }
        }
    }

    /// Fórmula a partir de una foto de la galería (sin abrirla).
    func saveLook(from id: UUID, name: String) async {
        guard let it = library.item(id), let data = library.originalData(it) else { return }
        let n = name.trimmingCharacters(in: .whitespaces)
        let l = OwnLookStore.shared.add(name: n.isEmpty ? "Fórmula \(OwnLookStore.shared.looks.count + 1)" : n, edit: it.edit)
        info = "Fórmula «\(l.name)» guardada"
        let typeId = it.typeId, e = it.edit, pname = it.name, mk = library.maskData(id)
        let before: Edit = { var b = Edit(); b.geo = e.geo; return b }()
        let jpg: Data? = await Task.detached(priority: .utility) { () -> Data? in
            guard let a = EditorModel.renderThumb(data, typeId, before, pname, false, side: 260),
                  let b = EditorModel.renderThumb(data, typeId, e, pname, false, side: 260, mask: mk) else { return nil }
            return OwnLookStore.splitThumb(before: a, after: b)
        }.value
        if let jpg { OwnLookStore.shared.setThumb(l.id, jpg) }
    }

    // MARK: historial

    /// Guarda el estado actual en el historial (al soltar un deslizador o elegir un filtro) y en la galería.
    func commit() {
        guard edit != history[hIdx] else { return }
        if hIdx < history.count - 1 { history.removeSubrange((hIdx + 1)...) }
        history.append(edit)
        if history.count > 100 { history.removeFirst(); hBase += 1 }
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

    /// Restablecer todo: ajustes, filtro, recorte y también lo pintado con Sub y sobreexposición (se puede deshacer).
    func resetAll() {
        var e = Edit()
        e.geo = Geometry()
        e.maskVer = edit.maskVer           // la máscara se borra con su propio paso (si no, volvería a como estaba al abrir)
        edit = e
        clearMask()
        commit()
    }

    /// Aplica un look propio: carga sus ajustes en los deslizadores (el encuadre de esta foto se conserva).
    func applyOwnLook(_ l: OwnLook) {
        var e = l.edit
        e.geo = edit.geo
        e.moonAt = edit.moonAt
        e.layers = edit.layers.filter { $0.kind == .photo } + l.edit.layers.filter { $0.kind != .photo }
        edit = e
        commit()
    }

    /// Paso del historial en el que estamos (el pincel no deja deshacer más allá de cuando se abrió).
    var historyIndex: Int { hIdx + hBase }

    private func syncHistory() {
        canUndo = hIdx > 0
        canRedo = hIdx < history.count - 1
    }

    // MARK: vista previa

    func requestRender() {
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
            let hdr = hdrView && !cropMode, room = hdrRoom
            var e = e0
            if comparing { e = Edit(); e.geo = e0.geo }   // el original con el mismo encuadre
            let props = photoProps
            let result: Result<CIImage, Error> = await Task.detached(priority: .userInitiated) {
                do { return .success(try s.preview(e, showAll: showAll, hdr: hdr, props: props, hdrK: room)) } catch { return .failure(error) }
            }.value
            guard s === session else { continue }        // la foto se cerró o cambió mientras tanto
            switch result {
            case .success(let img): preview = img; previewIsHDR = hdr; previewTick += 1
            case .failure(let err): info = "Error: \(err.localizedDescription)"
            }
        }
        rendering = false
    }

    // MARK: exportar

    /// Opciones de exportación (se recuerdan): formato de la versión SDR y calidad.
    @Published var exportPNG = UserDefaults.standard.bool(forKey: "export.png") {
        didSet { UserDefaults.standard.set(exportPNG, forKey: "export.png") }
    }
    @Published var exportQuality: Double = (UserDefaults.standard.object(forKey: "export.q") as? Double) ?? 0.95 {
        didSet { UserDefaults.standard.set(exportQuality, forKey: "export.q") }
    }

    /// Formato elegido la última vez al guardar desde el Estudio.
    @Published var studioFormat = ExportFormat(rawValue: UserDefaults.standard.integer(forKey: "export.studio")) ?? .hdr {
        didSet { UserDefaults.standard.set(studioFormat.rawValue, forKey: "export.studio") }
    }

    /// Recuerda si lo último fue JPG o PNG (el HDR depende de cómo estés viendo la foto).
    func remember(_ f: ExportFormat) { if f != .hdr { exportPNG = f == .png } }

    func export(_ f: ExportFormat) async {
        guard let s = session else { return }
        busy = true
        defer { busy = false }
        let hdr = f == .hdr, png = f == .png, q = exportQuality
        info = hdr ? "Exportando HDR…" : "Exportando…"
        let e = edit
        let props = photoProps
        let t0 = Date()
        let result: Result<Data, Error> = await Task.detached(priority: .userInitiated) {
            do {
                defer { ImageEngine.shared.trim() }
                if hdr { return .success(try s.exportHDR(e, props: props, quality: q)) }
                return .success(try s.exportSDR(e, props: props, png: png, quality: q))
            } catch { return .failure(error) }
        }.value
        switch result {
        case .failure(let err):
            info = "Error al exportar: \(err.localizedDescription)"
        case .success(let data):
            let ok = await Library.saveToPhotos(data, type: f.type)
            let mb = Double(data.count) / 1_000_000
            info = ok ? String(format: "Guardada en «%@» (%@) · %.1f MB · %.1f s", Library.albumName, f.title, mb, Date().timeIntervalSince(t0))
                      : "No se pudo guardar en Fotos (revisa el permiso)"
        }
    }

    /// Comparte la foto abierta (revelada a tamaño completo con la máscara del pincel tal como está ahora).
    func shareCurrent(_ f: ExportFormat) async {
        guard let s = session else { return }
        commit()
        busy = true
        defer { busy = false }
        info = "Preparando…"
        let e = edit, props = photoProps, hdr = f == .hdr, png = f == .png, q = exportQuality
        let out: Data? = await Task.detached(priority: .userInitiated) { () -> Data? in
            defer { ImageEngine.shared.trim() }
            if hdr { return try? s.exportHDR(e, props: props, quality: q) }
            return try? s.exportSDR(e, props: props, png: png, quality: q)
        }.value
        guard let d = out else { info = "No se pudo preparar la foto\(hdr ? " en HDR" : "")"; return }
        let ext = f.ext
        let base = ((photoName as NSString).deletingPathExtension.isEmpty ? "Editor2" : (photoName as NSString).deletingPathExtension) + "-editada"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(Self.safeName(base)).\(ext)")
        try? d.write(to: url, options: .atomic)
        info = ""
        shareURLs = [url]
    }

    private static func safeName(_ s: String) -> String {
        String(s.map { $0.isLetter || $0.isNumber || " ._-".contains($0) ? $0 : "-" })
    }

    // MARK: acciones de la galería

    /// Revela una foto de la galería a tamaño completo sin abrirla. Si se pide HDR y la foto no lo es, sale en JPG (`format` = el que ha salido).
    private func renderFull(_ id: UUID, _ f: ExportFormat) async -> (data: Data, item: LibraryItem, format: ExportFormat)? {
        guard let it = library.item(id), let data = library.originalData(it) else { return nil }
        let typeId = it.typeId, e = it.edit, name = it.name, mk = library.maskData(id)
        let q = exportQuality
        let out: (Data, ExportFormat)? = await Task.detached(priority: .userInitiated) { () -> (Data, ExportFormat)? in
            defer { ImageEngine.shared.trim() }
            guard let o = PhotoOpener.open(data: data, typeId: typeId) else { return nil }
            o.session.fileName = name
            o.session.mask = mk.flatMap { BrushMask.unpack($0, photoW: o.session.width, photoH: o.session.height) }
            if f == .hdr, o.isHDR, #available(iOS 18.0, *) {
                return (try? o.session.exportHDR(e, props: o.props, quality: q)).map { ($0, ExportFormat.hdr) }
            }
            return (try? o.session.exportSDR(e, props: o.props, png: f == .png, quality: q)).map { ($0, f == .png ? ExportFormat.png : .jpg) }
        }.value
        guard let r = out else { return nil }
        return (r.0, it, r.1)
    }

    /// Revela fotos de la galería a tamaño completo y abre la hoja de compartir.
    func share(_ ids: [UUID], _ f: ExportFormat) async {
        busy = true
        defer { busy = false; batchMsg = "" }
        var urls: [URL] = []
        var failed = 0, plain = 0
        for (n, id) in ids.enumerated() {
            batchMsg = "Preparando… \(n + 1) de \(ids.count)"
            guard let r = await renderFull(id, f) else { failed += 1; continue }
            if r.format != f { plain += 1 }
            let ext = r.format.ext
            let base = (r.item.name.map { ($0 as NSString).deletingPathExtension } ?? "Editor2-\(id.uuidString.prefix(8))") + "-editada"
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(Self.safeName(base)).\(ext)")
            try? r.data.write(to: url, options: .atomic)
            urls.append(url)
        }
        info = failed > 0 ? "\(failed) foto\(failed == 1 ? " no se pudo preparar" : "s no se pudieron preparar")" : Self.plainNote(plain)
        shareURLs = urls
    }

    /// Guarda fotos de la galería en Fotos (álbum «Editor de fotos»). Devuelve cuántas se guardaron.
    func saveToPhotos(_ ids: [UUID], _ f: ExportFormat) async -> (saved: Int, plain: Int) {
        busy = true
        defer { busy = false; batchMsg = "" }
        var ok = 0, plain = 0
        for (n, id) in ids.enumerated() {
            batchMsg = "Guardando… \(n + 1) de \(ids.count)"
            guard let r = await renderFull(id, f) else { continue }
            if await Library.saveToPhotos(r.data, type: r.format.type) {
                ok += 1
                if r.format != f { plain += 1 }
            }
        }
        return (ok, plain)
    }

    /// Aviso cuando alguna foto no era HDR y ha salido en JPG.
    static func plainNote(_ n: Int) -> String {
        n == 0 ? "" : (n == 1 ? "1 no era HDR: va en JPG" : "\(n) no eran HDR: van en JPG")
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
            e.moonAt = it.edit.moonAt
            library.update(id, edit: e)
            let typeId = it.typeId
            let name = it.name, hdr = it.hdr ?? true
            let mk = library.maskData(id)
            let jpg: Data? = await Task.detached(priority: .utility) { EditorModel.renderThumb(data, typeId, e, name, hdr, mask: mk) }.value
            if let j = jpg { library.setThumbnail(id, jpeg: j) }
        }
    }

    func delete(_ ids: Set<UUID>) { library.remove(ids) }

    /// Mensaje de progreso de las acciones de la galería («Aplicando… 2 de 5»).
    @Published var batchMsg = ""

    /// Aplica un look guardado a varias fotos de la galería (como en la web): se pone encima y cada foto conserva sus ajustes
    /// y su recorte. Rehace sus miniaturas. Devuelve cuántas se cambiaron.
    func applyLook(_ l: OwnLook, to ids: [UUID]) async -> Int {
        busy = true
        defer { busy = false; batchMsg = "" }
        var ok = 0
        for (n, id) in ids.enumerated() {
            batchMsg = "Aplicando… \(n + 1) de \(ids.count)"
            guard let it = library.item(id), let data = library.originalData(it) else { continue }
            // como en la web: el look se pone encima y los ajustes que ya tenga la foto se mantienen
            var e = it.edit
            for (i, d) in ParamTable.defs.enumerated() where i < e.v.count && i < l.edit.v.count {
                let dv = l.edit.v[i] - d.def
                guard abs(dv) > 1e-6 else { continue }
                e.v[i] = LookLibrary.hueLayer.contains(d.id) ? l.edit.v[i] : min(d.max, max(d.min, e.v[i] + dv))
            }
            e.filterId = l.edit.filterId
            e.strength = l.edit.strength
            e.fChar = l.edit.fChar
            e.fWarm = l.edit.fWarm
            e.fxSil = l.edit.fxSil; e.fxBlur = l.edit.fxBlur; e.fxSharp = l.edit.fxSharp; e.fxPal = l.edit.fxPal; e.fxGrain = l.edit.fxGrain
            e.fGrain = l.edit.fGrain
            if let m = l.edit.moon { e.moon = m }
            if l.edit.moonSize != 0 { e.moonSize = l.edit.moonSize }
            if l.edit.moonGlow != 0 { e.moonGlow = l.edit.moonGlow }
            if !l.edit.curves.isIdentity { e.curves = l.edit.curves }
            e.layers = it.edit.layers.filter { $0.kind == .photo } + l.edit.layers.filter { $0.kind != .photo }
            library.update(id, edit: e)
            let typeId = it.typeId, name = it.name, hdr = it.hdr ?? true
            let mk = library.maskData(id)
            let jpg: Data? = await Task.detached(priority: .userInitiated) { EditorModel.renderThumb(data, typeId, e, name, hdr, mask: mk) }.value
            if let j = jpg { library.setThumbnail(id, jpeg: j) }
            ok += 1
        }
        return ok
    }

    /// Imagen grande (2048 px, con los ajustes) para mantener pulsada una foto en la galería. Si no está guardada, se prepara.
    func bigPreview(_ id: UUID) async -> UIImage? {
        if let p = library.preview(id) { return p }
        guard let it = library.item(id), let data = library.originalData(it) else { return nil }
        let typeId = it.typeId, e = it.edit, name = it.name, hdr = it.hdr ?? true
        let mk = library.maskData(id)
        let jpg: Data? = await Task.detached(priority: .userInitiated) { EditorModel.renderThumb(data, typeId, e, name, hdr, side: 2048, mask: mk) }.value
        guard let j = jpg, library.item(id)?.edit == e else { return jpg.flatMap { UIImage(data: $0) } }
        library.setPreview(id, jpeg: j)
        return UIImage(data: j)
    }

    /// Rehace las miniaturas que falten (por ejemplo, fotos importadas de una copia sin miniatura).
    func ensureThumbnails() async {
        guard !thumbsFilling else { return }
        thumbsFilling = true
        defer { thumbsFilling = false }
        for it in library.items where library.thumbnail(it.id) == nil && !thumbsInFlight.contains(it.id) {
            if Task.isCancelled || openItem != nil { break }
            guard let data = library.originalData(it) else { continue }
            let typeId = it.typeId, e = it.edit, name = it.name, hdr = it.hdr ?? true
            thumbsInFlight.insert(it.id)
            let mk = library.maskData(it.id)
            let jpg: Data? = await Task.detached(priority: .utility) { EditorModel.renderThumb(data, typeId, e, name, hdr, mask: mk) }.value
            thumbsInFlight.remove(it.id)
            if let j = jpg, library.item(it.id) != nil { library.setThumbnail(it.id, jpeg: j) }
        }
        await sharpenOldThumbnails()
    }

    /// Pasa a 720 px las miniaturas antiguas (una sola vez por foto). La rejilla se redibuja al acabar, no foto a foto.
    private func sharpenOldThumbnails() async {
        var changed = false
        defer { if changed { library.redrawThumbs() } }
        for it in library.items where library.isOldThumb(it.id) && !thumbsInFlight.contains(it.id) {
            if Task.isCancelled || openItem != nil { break }
            thumbsInFlight.insert(it.id)
            let url = library.previewURL(it.id), typeId = it.typeId, e = it.edit, name = it.name, hdr = it.hdr ?? true
            let file = library.originalsDir.appendingPathComponent(it.file), mk = library.maskData(it.id)
            let jpg: Data? = await Task.detached(priority: .utility) { () -> Data? in
                if let j = Library.thumbFromPreview(url) { return j }
                guard let data = try? Data(contentsOf: file) else { return nil }
                return EditorModel.renderThumb(data, typeId, e, name, hdr, mask: mk)
            }.value
            thumbsInFlight.remove(it.id)
            // si mientras tanto se ha editado, ya tiene su miniatura nueva
            if let j = jpg, library.item(it.id)?.edit == e { library.setThumbnail(it.id, jpeg: j, redraw: false); changed = true }
        }
    }

    /// Miniatura de una foto de la galería sin abrirla en el editor.
    nonisolated static func renderThumb(_ data: Data, _ typeId: String?, _ e: Edit, _ name: String?, _ hdr: Bool, side: CGFloat = 720,
                                        mask: Data? = nil) -> Data? {
        defer { ImageEngine.shared.trim() }
        guard let o = PhotoOpener.open(data: data, typeId: typeId) else { return nil }
        o.session.fileName = name
        o.session.mask = mask.flatMap { BrushMask.unpack($0, photoW: o.session.width, photoH: o.session.height) }
        var useHDR = false
        if #available(iOS 18.0, *) { useHDR = hdr && o.isHDR }
        return o.session.thumbnail(e, props: o.props, hdrBase: useHDR, side: side)
    }
}
