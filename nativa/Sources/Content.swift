import CryptoKit
import Foundation
import Metal

/// Contenido que se puede actualizar sin reinstalar la app: tablas (filtros, looks, parámetros, iconos, textos), LUTs y el
/// código de los sombreadores Metal (se compila en el iPhone). Se publica en GitHub (release `contenido-latest`).
///
/// - Solo se usa contenido publicado desde EXACTAMENTE el mismo código Swift que esta app (`BuildInfo.abi`): si cambia la
///   parte Swift hace falta reinstalar, y el contenido nuevo se ignora en las apps viejas.
/// - Lo descargado se guarda aparte y se aplica en el SIGUIENTE arranque, antes de leer nada.
/// - Si un arranque con contenido nuevo se cae, o el sombreador no compila, ese contenido se descarta y se vuelve al de la app.
enum AppContent {
    static let files = ["filters.json", "icons.json", "looks.json", "params.json", "ui.json",
                        "vslut.bin", "vslut_custom.bin", "vsub.bin", "vsub.json", "develop.metal", "dreambake.metal", "stylefx.metal", "hdrbase.json"]

    struct Manifest: Codable {
        let version: Int
        let abi: String
        let commit: String?
        let files: [String: String]     // nombre → sha256
    }

    private static let fm = FileManager.default
    private static let d = UserDefaults.standard
    static let root: URL = {
        let u = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Contenido", isDirectory: true)
        try? fm.createDirectory(at: u, withIntermediateDirectories: true)
        return u
    }()
    static var activeDir: URL { root.appendingPathComponent("activo", isDirectory: true) }
    static var stagedDir: URL { root.appendingPathComponent("nuevo", isDirectory: true) }

    /// Versión de contenido en uso (la de la propia app si no hay nada descargado).
    private(set) static var activeVersion = 0
    static var currentVersion: Int { max(activeVersion, BuildInfo.contentVersion) }

    private static let kTrial = "contenido.probando", kActive = "contenido.versionActiva", kBad = "contenido.descartadas"

    // MARK: arranque

    /// Llamar lo primero al abrir la app.
    static func boot() {
        // El arranque anterior estrenaba contenido y no llegó a confirmarse: se cerró de golpe → fuera.
        if d.bool(forKey: kTrial) {
            markBad(d.integer(forKey: kActive))
            try? fm.removeItem(at: activeDir)
            d.set(false, forKey: kTrial)
        }
        if let m = manifest(in: stagedDir), usable(m) {
            try? fm.removeItem(at: activeDir)
            if (try? fm.moveItem(at: stagedDir, to: activeDir)) != nil { d.set(true, forKey: kTrial) }
        }
        try? fm.removeItem(at: stagedDir)
        if let m = manifest(in: activeDir), usable(m) {
            activeVersion = m.version
            d.set(m.version, forKey: kActive)
        } else {
            try? fm.removeItem(at: activeDir)
            d.set(false, forKey: kTrial)
        }
    }

    /// La app funciona con el contenido estrenado (lleva un rato abierta o se mandó a segundo plano sin caerse).
    static func confirm() { d.set(false, forKey: kTrial) }

    static func usable(_ m: Manifest) -> Bool {
        m.abi == BuildInfo.abi && m.version > BuildInfo.contentVersion && !isBad(m.version)
            && files.allSatisfy { m.files[$0] != nil }
    }
    static func isBad(_ v: Int) -> Bool { (d.array(forKey: kBad) as? [Int] ?? []).contains(v) }
    static func markBad(_ v: Int) {
        guard v > 0 else { return }
        var a = d.array(forKey: kBad) as? [Int] ?? []
        if !a.contains(v) { a.append(v) }
        d.set(a, forKey: kBad)
    }

    static func manifest(in dir: URL) -> Manifest? {
        guard let data = try? Data(contentsOf: dir.appendingPathComponent("content.json")) else { return nil }
        return try? JSONDecoder().decode(Manifest.self, from: data)
    }

    // MARK: lectura

    /// Archivo de datos: el descargado si lo hay, si no el de la app.
    static func url(_ name: String, _ ext: String) -> URL? {
        if activeVersion > 0 {
            let u = activeDir.appendingPathComponent("\(name).\(ext)")
            if fm.fileExists(atPath: u.path) { return u }
        }
        return Bundle.main.url(forResource: name, withExtension: ext)
    }

    private static var libs: [String: MTLLibrary] = [:]
    private static let lock = NSLock()

    /// Biblioteca de sombreadores: `develop` (revelado y grano) o `dreambake` (Dream). Compila la descargada; si falla,
    /// descarta ese contenido para el próximo arranque y usa la que trae la app.
    static func library(_ name: String, device: MTLDevice) -> MTLLibrary? {
        lock.lock(); defer { lock.unlock() }
        if let l = libs[name] { return l }
        var lib: MTLLibrary?
        if activeVersion > 0, let src = try? String(contentsOf: activeDir.appendingPathComponent("\(name).metal"), encoding: .utf8) {
            do { lib = try device.makeLibrary(source: src, options: MTLCompileOptions()) }
            catch { markBad(activeVersion); lib = nil }
        }
        if lib == nil { lib = device.makeDefaultLibrary() }
        libs[name] = lib
        return lib
    }

    static func sha256(_ url: URL) -> String? {
        guard let data = try? Data(contentsOf: url, options: .alwaysMapped) else { return nil }
        return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}

/// Descarga en segundo plano el contenido nuevo publicado en GitHub.
@MainActor
final class ContentUpdater: ObservableObject {
    static let shared = ContentUpdater()
    @Published var ready = false        // hay mejoras descargadas: se aplican al volver a abrir la app
    @Published var dismissed = false
    private var running = false

    enum Result { case upToDate, downloaded, needsReinstall, failed }

    static let base = URL(string: "https://github.com/Pillopips/app-2-nativa/releases/download/contenido-latest/")!

    @discardableResult
    func check() async -> Result {
        if running { return ready ? .downloaded : .upToDate }
        running = true
        defer { running = false }
        let r = await Task.detached(priority: .utility) { await ContentUpdater.fetch() }.value
        if r == .downloaded { ready = true; dismissed = false }
        return r
    }

    private nonisolated static func get(_ url: URL) async -> Data? {
        var req = URLRequest(url: url)
        req.cachePolicy = .reloadIgnoringLocalCacheData
        req.timeoutInterval = 60
        guard let (data, resp) = try? await URLSession.shared.data(for: req),
              (resp as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return data
    }

    private nonisolated static func fetch() async -> Result {
        let fm = FileManager.default
        guard let mData = await get(base.appendingPathComponent("content.json")),
              let m = try? JSONDecoder().decode(AppContent.Manifest.self, from: mData) else { return .failed }
        if m.abi != BuildInfo.abi { return .needsReinstall }
        if m.version <= AppContent.currentVersion || AppContent.isBad(m.version) { return .upToDate }
        if let s = AppContent.manifest(in: AppContent.stagedDir), s.version == m.version { return .downloaded }
        guard AppContent.usable(m) else { return .failed }

        let tmp = AppContent.root.appendingPathComponent("descarga", isDirectory: true)
        try? fm.removeItem(at: tmp)
        guard (try? fm.createDirectory(at: tmp, withIntermediateDirectories: true)) != nil else { return .failed }
        for name in AppContent.files {
            guard let want = m.files[name] else { return .failed }
            let dst = tmp.appendingPathComponent(name)
            // Si ya lo tenemos igual (descargado antes o dentro de la app), se copia en vez de bajarlo.
            let parts = name.split(separator: ".")
            if let local = AppContent.url(String(parts[0]), String(parts[1])), AppContent.sha256(local) == want,
               (try? fm.copyItem(at: local, to: dst)) != nil { continue }
            guard let data = await get(base.appendingPathComponent(name)),
                  SHA256.hash(data: data).map({ String(format: "%02x", $0) }).joined() == want,
                  (try? data.write(to: dst)) != nil else { try? fm.removeItem(at: tmp); return .failed }
        }
        guard (try? mData.write(to: tmp.appendingPathComponent("content.json"))) != nil else { return .failed }
        try? fm.removeItem(at: AppContent.stagedDir)
        guard (try? fm.moveItem(at: tmp, to: AppContent.stagedDir)) != nil else { return .failed }
        return .downloaded
    }
}
