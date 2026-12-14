import UIKit
import WebKit
import Photos
import PhotosUI
import UniformTypeIdentifiers

/// Puente entre el editor (JavaScript) y iOS. El editor llama a
///   await webkit.messageHandlers.native.postMessage({cmd: "...", ...})
/// y recibe la respuesta (o un error) como una promesa.
final class Bridge: NSObject, WKScriptMessageHandlerWithReply, WKUIDelegate, WKNavigationDelegate, PHPickerViewControllerDelegate {
    weak var webView: WKWebView?
    let tmpRoot: URL
    let scheme: AppSchemeHandler
    let updater: WebUpdater
    private var pendingPick: ((Any?, String?) -> Void)?

    override init() {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("editor-tmp", isDirectory: true)
        try? FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
        tmpRoot = tmp
        let web = Bundle.main.resourceURL!.appendingPathComponent("Web", isDirectory: true)
        let support = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)) ?? tmp
        let cache = support.appendingPathComponent("web-cache", isDirectory: true)
        let up = WebUpdater(cacheRoot: cache, bundledRoot: web)
        up.prepareBoot()
        updater = up
        scheme = AppSchemeHandler(webRoot: web, tmpRoot: tmp, cacheRoot: cache)
        super.init()
    }

    // MARK: mensajes desde JavaScript

    func userContentController(_ userContentController: WKUserContentController,
                               didReceive message: WKScriptMessage,
                               replyHandler: @escaping (Any?, String?) -> Void) {
        let reply: (Any?, String?) -> Void = { value, error in
            DispatchQueue.main.async { replyHandler(value, error) }
        }
        guard let body = message.body as? [String: Any], let cmd = body["cmd"] as? String else {
            reply(nil, "Mensaje no válido"); return
        }
        switch cmd {
        case "savePhoto":
            guard let b64 = body["data"] as? String, let data = Data(base64Encoded: b64) else { reply(nil, "Datos no válidos"); return }
            let name = (body["name"] as? String) ?? "foto"
            let type = (body["type"] as? String) ?? "image/jpeg"
            saveToPhotos(data: data, uti: Bridge.uti(for: type), name: name) { err in
                if let err = err { reply(nil, err) } else { reply(["msg": "Guardada en Fotos (álbum Editor de fotos)"], nil) }
            }
        case "caps":
            reply(["gmin": true], nil)
        case "saveHdr":
            guard let sdrB64 = body["sdr"] as? String, let gmB64 = body["gm"] as? String,
                  let sdr = Data(base64Encoded: sdrB64), let gm = Data(base64Encoded: gmB64),
                  let gmax = (body["gmax"] as? NSNumber)?.doubleValue else { reply(nil, "Datos no válidos"); return }
            let gmin = (body["gmin"] as? NSNumber)?.doubleValue ?? 0
            let name = ((body["name"] as? String) ?? "foto-HDR.jpg").replacingOccurrences(of: ".jpg", with: ".heic")
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    let heic = try HDRWriter.makeHEIC(sdrJPEG: sdr, gainMapJPEG: gm, gmax: gmax, gmin: gmin, displayP3: true)
                    let single = (body["single"] as? Bool) ?? false      // hdr49: un solo archivo HDR (HEIC en Display P3, como VSCO)
                    var heicS: Data? = nil
                    if !single { heicS = try? HDRWriter.makeHEIC(sdrJPEG: sdr, gainMapJPEG: gm, gmax: gmax, gmin: gmin, displayP3: false) }
                    self.saveToPhotos(data: heic, uti: UTType.heic.identifier, name: name) { err in
                        if let err = err { reply(nil, err); return }
                        guard let hs = heicS else { reply(["msg": "HDR guardado en Fotos (álbum Editor de fotos)"], nil); return }
                        self.saveToPhotos(data: hs, uti: UTType.heic.identifier, name: name.replacingOccurrences(of: ".heic", with: "-sRGB.heic")) { _ in
                            reply(["msg": "HDR guardado en Fotos: «-HDR» (Display P3) y «-HDR-sRGB»"], nil)
                        }
                    }
                } catch {
                    reply(nil, "HDR: \(error.localizedDescription)")
                }
            }
        case "update":
            // botones «Buscar actualización» / «Descargar de nuevo la app» del menú del editor
            if (body["redo"] as? Bool) == true { updater.clearCache() }
            updater.check(force: true) { r in
                switch r {
                case .new: reply(["status": "new"], nil)
                case .same: reply(["status": "same"], nil)
                case .failed: reply(["status": "failed"], nil)
                }
            }
        case "ready":
            updater.markReady()
            reply(["ok": true], nil)
        case "hdrMap":
            guard let b64 = body["data"] as? String, let data = Data(base64Encoded: b64) else { reply(nil, "Datos no válidos"); return }
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    let r = try HDRMapReader.map(from: data)
                    reply(["w": r.width, "h": r.height, "frac": r.frac, "mean": r.mean, "data": Data(r.bytes).base64EncodedString()], nil)
                } catch {
                    reply(nil, "HDR: \(error.localizedDescription)")
                }
            }
        case "pickPhotos":
            pickPhotos(reply: reply)
        case "cleanTmp":
            if let items = try? FileManager.default.contentsOfDirectory(at: tmpRoot, includingPropertiesForKeys: nil) {
                for u in items { try? FileManager.default.removeItem(at: u) }
            }
            reply(["ok": true], nil)
        default:
            reply(nil, "Orden desconocida: \(cmd)")
        }
    }

    // MARK: actualizar el editor desde GitHub

    /// Descarga la última versión del editor. Si no hay ninguna foto abierta, la aplica al momento; si no, avisa para no perder el trabajo.
    func checkForUpdate(force: Bool = false) {
        updater.check(force: force) { [weak self] result in
            guard result == .new else { return }
            DispatchQueue.main.async {
                guard let self = self, let wv = self.webView else { return }
                wv.evaluateJavaScript("(function(){try{return !!hasImage}catch(e){return false}})()") { r, _ in
                    if (r as? Bool) == true {
                        wv.evaluateJavaScript("try{toast('Editor actualizado. Se aplicará al reabrir la app.')}catch(e){}", completionHandler: nil)
                    } else {
                        wv.load(URLRequest(url: URL(string: "app://local/index.html")!))
                    }
                }
            }
        }
    }

    // MARK: guardar en Fotos

    static func uti(for mime: String) -> String {
        switch mime.lowercased() {
        case "image/png": return UTType.png.identifier
        case "image/heic", "image/heif": return UTType.heic.identifier
        default: return UTType.jpeg.identifier     // WebP y otros: Fotos no los admite, el editor exporta JPG/PNG
        }
    }

    static let albumName = "Editor de fotos"
    private let saveQ = DispatchQueue(label: "editor.guardar")      // un guardado cada vez: así el álbum no se crea dos veces

    /// Guarda en Fotos y lo mete en el álbum «Editor de fotos» (se crea la primera vez).
    /// Para encontrar el álbum hace falta permiso de lectura; si solo hay permiso de añadir, se guarda igualmente, sin álbum.
    func saveToPhotos(data: Data, uti: String, name: String, completion: @escaping (String?) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
            if status == .authorized || status == .limited {
                self.saveQ.async { self.doSave(data: data, uti: uti, name: name, withAlbum: true, completion: completion) }
                return
            }
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { st2 in
                guard st2 == .authorized || st2 == .limited else {
                    completion("Sin permiso para guardar en Fotos (Ajustes → Editor de fotos → Fotos)"); return
                }
                self.saveQ.async { self.doSave(data: data, uti: uti, name: name, withAlbum: false, completion: completion) }
            }
        }
    }

    private func doSave(data: Data, uti: String, name: String, withAlbum: Bool, completion: @escaping (String?) -> Void) {
        var album: PHAssetCollection? = nil
        if withAlbum {
            let o = PHFetchOptions()
            o.predicate = NSPredicate(format: "title = %@", Bridge.albumName)
            album = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .albumRegular, options: o).firstObject
        }
        do {
            try PHPhotoLibrary.shared().performChangesAndWait {
                let req = PHAssetCreationRequest.forAsset()
                let opt = PHAssetResourceCreationOptions()
                opt.uniformTypeIdentifier = uti
                opt.originalFilename = name
                req.addResource(with: .photo, data: data, options: opt)
                guard withAlbum, let ph = req.placeholderForCreatedAsset else { return }
                let list = [ph] as NSArray
                if let album = album {
                    PHAssetCollectionChangeRequest(for: album)?.addAssets(list)
                } else {
                    PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: Bridge.albumName).addAssets(list)
                }
            }
            completion(nil)
        } catch {
            completion(error.localizedDescription)
        }
    }

    // MARK: elegir fotos / RAW originales de la biblioteca

    private func topController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first
        guard var vc = scene?.windows.first(where: { $0.isKeyWindow })?.rootViewController ?? scene?.windows.first?.rootViewController else { return nil }
        while let p = vc.presentedViewController { vc = p }
        return vc
    }

    private func pickPhotos(reply: @escaping (Any?, String?) -> Void) {
        guard pendingPick == nil, let vc = topController() else { reply(nil, "No se pudo abrir el selector"); return }
        var cfg = PHPickerConfiguration(photoLibrary: PHPhotoLibrary.shared())
        cfg.filter = .images
        cfg.selectionLimit = 20
        cfg.preferredAssetRepresentationMode = .current      // el original, sin convertir (así llega el DNG ProRAW)
        let picker = PHPickerViewController(configuration: cfg)
        picker.delegate = self
        pendingPick = reply
        vc.present(picker, animated: true)
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        let reply = pendingPick
        pendingPick = nil
        if results.isEmpty { reply?([], nil); return }

        let box = PickBox(count: results.count)
        let group = DispatchGroup()
        let tmp = tmpRoot
        for (i, r) in results.enumerated() {
            let p = r.itemProvider
            let types = p.registeredTypeIdentifiers
            let chosen = types.first(where: { UTType($0)?.conforms(to: .rawImage) == true })
                ?? types.first(where: { UTType($0)?.conforms(to: .image) == true })
            guard let tid = chosen else { continue }
            group.enter()
            p.loadFileRepresentation(forTypeIdentifier: tid) { url, _ in
                defer { group.leave() }
                guard let url = url else { return }
                let ext = url.pathExtension.isEmpty ? (UTType(tid)?.preferredFilenameExtension ?? "dat") : url.pathExtension
                let id = UUID().uuidString + "." + ext
                let dst = tmp.appendingPathComponent(id)
                do {
                    try FileManager.default.copyItem(at: url, to: dst)      // el archivo temporal del sistema desaparece al volver
                    box.set(i, ["url": "app://local/_tmp/" + id, "name": url.lastPathComponent])
                } catch {}
            }
        }
        group.notify(queue: .main) {
            reply?(box.list(), nil)
        }
    }

    // MARK: alert / confirm / prompt de JavaScript (WKWebView no los muestra solo)

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        (topController() ?? UIViewController()).present(a, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in completionHandler(false) })
        a.addAction(UIAlertAction(title: "Aceptar", style: .default) { _ in completionHandler(true) })
        (topController() ?? UIViewController()).present(a, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
        let a = UIAlertController(title: nil, message: prompt, preferredStyle: .alert)
        a.addTextField { $0.text = defaultText }
        a.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in completionHandler(nil) })
        a.addAction(UIAlertAction(title: "Aceptar", style: .default) { _ in completionHandler(a.textFields?.first?.text) })
        (topController() ?? UIViewController()).present(a, animated: true)
    }

    // MARK: enlaces externos al navegador

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let url = navigationAction.request.url, let s = url.scheme?.lowercased(),
           (s == "http" || s == "https" || s == "mailto"), navigationAction.navigationType == .linkActivated {
            UIApplication.shared.open(url)
            decisionHandler(.cancel); return
        }
        decisionHandler(.allow)
    }
}

/// Recoge los resultados del selector desde varios hilos.
final class PickBox: @unchecked Sendable {
    private var items: [[String: String]?]
    private let lock = NSLock()
    init(count: Int) { items = [[String: String]?](repeating: nil, count: count) }
    func set(_ i: Int, _ v: [String: String]) { lock.lock(); items[i] = v; lock.unlock() }
    func list() -> [[String: String]] { lock.lock(); defer { lock.unlock() }; return items.compactMap { $0 } }
}
