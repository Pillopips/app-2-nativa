import Foundation

/// Mantiene el editor al día sin reinstalar la app: descarga la última versión desde GitHub y la guarda en el móvil.
/// La app usa siempre la copia descargada si existe, y la que lleva dentro si no hay (primer uso, sin internet, versión rota).
enum UpdateResult { case new, same, failed }

final class WebUpdater {
    static let base = "https://raw.githubusercontent.com/Pillopips/app-2-nativa/main/web/"
    static let htmlName = "editor-fotos-hdr.html"
    static let bridgeName = "native-bridge.js"
    static let tag = "<script src=\"native-bridge.js\"></script>"

    let cacheRoot: URL          // donde se guarda la copia descargada
    let bundledRoot: URL        // la que viene dentro de la app
    private let d = UserDefaults.standard
    private var lastCheck = Date.distantPast

    init(cacheRoot: URL, bundledRoot: URL) {
        self.cacheRoot = cacheRoot
        self.bundledRoot = bundledRoot
        try? FileManager.default.createDirectory(at: cacheRoot, withIntermediateDirectories: true)
    }

    var hasCache: Bool { FileManager.default.fileExists(atPath: cacheRoot.appendingPathComponent("index.html").path) }

    /// Al arrancar: si la versión descargada no llegó a funcionar (no avisó con «ready»), se descarta.
    func prepareBoot() {
        guard hasCache else { return }
        if !d.bool(forKey: "web.ok") {
            if d.integer(forKey: "web.tries") >= 1 { clearCache() } else { d.set(d.integer(forKey: "web.tries") + 1, forKey: "web.tries") }
        }
    }

    func markReady() { d.set(true, forKey: "web.ok"); d.set(0, forKey: "web.tries") }

    func clearCache() {
        try? FileManager.default.removeItem(at: cacheRoot)
        try? FileManager.default.createDirectory(at: cacheRoot, withIntermediateDirectories: true)
        d.removeObject(forKey: "web.etag"); d.set(true, forKey: "web.ok"); d.set(0, forKey: "web.tries")
    }

    private func current(_ name: String) -> Data? {
        let c = cacheRoot.appendingPathComponent(name)
        if let x = try? Data(contentsOf: c) { return x }
        return try? Data(contentsOf: bundledRoot.appendingPathComponent(name))
    }

    private func compose(_ html: String) -> String {
        if html.contains(WebUpdater.tag) { return html }
        guard let r = html.range(of: "</body>", options: .backwards) else { return html }
        return String(html[..<r.lowerBound]) + WebUpdater.tag + String(html[r.lowerBound...])
    }

    /// Busca una versión nueva. `.new` si se descargó una distinta de la que se está usando, `.same` si ya se tiene la última.
    func check(force: Bool = false, done: @escaping (UpdateResult) -> Void) {
        if !force && Date().timeIntervalSince(lastCheck) < 120 { done(.same); return }
        lastCheck = Date()
        var req = URLRequest(url: URL(string: WebUpdater.base + WebUpdater.htmlName)!, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 40)
        if hasCache, let et = d.string(forKey: "web.etag") { req.setValue(et, forHTTPHeaderField: "If-None-Match") }
        URLSession.shared.dataTask(with: req) { [self] data, resp, _ in
            if let h304 = resp as? HTTPURLResponse, h304.statusCode == 304 { done(.same); return }
            guard let http = resp as? HTTPURLResponse, http.statusCode == 200, let data = data, data.count > 100_000,
                  let html = String(data: data, encoding: .utf8), html.contains("</body>"), html.contains("<title>") else { done(.failed); return }
            let etag = http.value(forHTTPHeaderField: "ETag")
            var breq = URLRequest(url: URL(string: WebUpdater.base + WebUpdater.bridgeName)!, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 40)
            breq.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
            URLSession.shared.dataTask(with: breq) { [self] bdata, bresp, _ in
                guard let bh = bresp as? HTTPURLResponse, bh.statusCode == 200, let bdata = bdata, bdata.count > 500,
                      let bjs = String(data: bdata, encoding: .utf8), bjs.contains("messageHandlers") else { done(.failed); return }
                let newHTML = Data(compose(html).utf8)
                let sameHTML = current("index.html") == newHTML, sameJS = current("native-bridge.js") == bdata
                if let et = etag { d.set(et, forKey: "web.etag") }
                if sameHTML && sameJS { done(.same); return }
                do {
                    try FileManager.default.createDirectory(at: cacheRoot, withIntermediateDirectories: true)
                    try newHTML.write(to: cacheRoot.appendingPathComponent("index.html"), options: .atomic)
                    try bdata.write(to: cacheRoot.appendingPathComponent("native-bridge.js"), options: .atomic)
                    d.set(false, forKey: "web.ok"); d.set(0, forKey: "web.tries")
                    done(.new)
                } catch { done(.failed) }
            }.resume()
        }.resume()
    }
}
