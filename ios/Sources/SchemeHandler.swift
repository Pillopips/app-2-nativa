import Foundation
import WebKit
import UniformTypeIdentifiers

/// Sirve el editor desde el paquete de la app (app://local/...) y los archivos temporales (app://local/_tmp/...).
/// Un esquema propio da un origen estable, así IndexedDB (la galería del editor) funciona y persiste.
final class AppSchemeHandler: NSObject, WKURLSchemeHandler {
    let webRoot: URL
    let tmpRoot: URL

    init(webRoot: URL, tmpRoot: URL) {
        self.webRoot = webRoot.standardizedFileURL
        self.tmpRoot = tmpRoot.standardizedFileURL
    }

    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url else {
            urlSchemeTask.didFailWithError(URLError(.badURL)); return
        }
        var path = url.path
        if path.isEmpty || path == "/" { path = "/index.html" }

        let base: URL
        let rel: String
        if path.hasPrefix("/_tmp/") { base = tmpRoot; rel = String(path.dropFirst(6)) }
        else { base = webRoot; rel = String(path.dropFirst(1)) }

        let fileURL = base.appendingPathComponent(rel).standardizedFileURL
        guard fileURL.path.hasPrefix(base.path),
              let data = try? Data(contentsOf: fileURL, options: .mappedIfSafe) else {
            let r = HTTPURLResponse(url: url, statusCode: 404, httpVersion: "HTTP/1.1",
                                    headerFields: ["Content-Length": "0"])!
            urlSchemeTask.didReceive(r); urlSchemeTask.didFinish(); return
        }
        let r = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: [
            "Content-Type": mime(for: fileURL),
            "Content-Length": String(data.count),
            "Access-Control-Allow-Origin": "*",
            "Cache-Control": "no-cache"
        ])!
        urlSchemeTask.didReceive(r)
        urlSchemeTask.didReceive(data)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {}

    private func mime(for url: URL) -> String {
        switch url.pathExtension.lowercased() {
        case "html", "htm": return "text/html; charset=utf-8"
        case "js", "mjs": return "text/javascript; charset=utf-8"
        case "css": return "text/css; charset=utf-8"
        case "json", "webmanifest": return "application/json; charset=utf-8"
        case "wasm": return "application/wasm"
        case "svg": return "image/svg+xml"
        default:
            return UTType(filenameExtension: url.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
        }
    }
}
