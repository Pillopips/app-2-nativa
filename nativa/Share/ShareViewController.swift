import UIKit
import UniformTypeIdentifiers

/// Complemento de «Compartir»: recibe una o varias fotos de Fotos u otras apps, las deja en el buzón compartido
/// (ShareInbox) y abre Editor 2, que las recoge en el Estudio (con una sola foto, la abre en el editor).
@objc(ShareViewController)
final class ShareViewController: UIViewController {
    private let label = UILabel()
    private var started = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(white: 0.04, alpha: 0.92)
        label.text = "Enviando a Editor 2…"
        label.textColor = .white
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !started else { return }
        started = true
        Task { await run() }
    }

    @MainActor
    private func run() async {
        let providers = (extensionContext?.inputItems as? [NSExtensionItem] ?? []).flatMap { $0.attachments ?? [] }
        let images = providers.filter { $0.hasItemConformingToTypeIdentifier(UTType.image.identifier) }
        let dir = ShareInbox.dir
        let fm = FileManager.default
        var sent = 0
        var pbItems: [[String: Any]] = []
        var pbBytes = 0
        for (k, p) in images.enumerated() {
            if images.count > 1 { label.text = "Enviando a Editor 2… \(k + 1) de \(images.count)" }
            guard let got = await Self.copy(p) else { continue }
            let tmp = got.0, name = got.1
            defer { try? fm.removeItem(at: tmp) }
            if let dir {
                let dst = dir.appendingPathComponent(ShareInbox.fileName(original: name, ext: tmp.pathExtension))
                if (try? fm.moveItem(at: tmp, to: dst)) != nil { sent += 1 }
            } else if pbBytes < 60_000_000, let d = try? Data(contentsOf: tmp) {
                // reserva sin grupo de apps: portapapeles propio (pocas fotos, el complemento tiene poca memoria)
                pbItems.append([ShareInbox.pbPhoto: d, ShareInbox.pbName: Data(name.utf8)])
                pbBytes += d.count
                sent += 1
            }
        }
        if !pbItems.isEmpty, let pb = UIPasteboard(name: UIPasteboard.Name(ShareInbox.pasteboard), create: true) {
            pb.addItems(pbItems)
        }
        if sent == 0 {
            label.text = "No se pudo enviar a Editor 2"
            try? await Task.sleep(nanoseconds: 1_200_000_000)
        } else {
            label.text = sent == 1 ? "Foto enviada a Editor 2" : "\(sent) fotos enviadas a Editor 2"
            openApp()
            try? await Task.sleep(nanoseconds: 500_000_000)
        }
        extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
    }

    /// Copia la foto a una carpeta temporal propia (el archivo que da el sistema solo vale dentro de la llamada).
    /// Devuelve la copia y el nombre original sin extensión.
    private static func copy(_ p: NSItemProvider) async -> (URL, String)? {
        let type = p.registeredTypeIdentifiers.first { UTType($0)?.conforms(to: .image) == true } ?? UTType.image.identifier
        let tmpDir = FileManager.default.temporaryDirectory
        let viaFile: (URL, String)? = await withCheckedContinuation { cont in
            p.loadFileRepresentation(forTypeIdentifier: type) { url, _ in
                guard let url else { cont.resume(returning: nil); return }
                let dst = tmpDir.appendingPathComponent(UUID().uuidString).appendingPathExtension(url.pathExtension)
                if (try? FileManager.default.copyItem(at: url, to: dst)) != nil {
                    cont.resume(returning: (dst, url.deletingPathExtension().lastPathComponent))
                } else { cont.resume(returning: nil) }
            }
        }
        if let viaFile { return viaFile }
        // algunas apps solo dan la imagen en memoria o una URL
        return await withCheckedContinuation { cont in
            p.loadItem(forTypeIdentifier: type, options: nil) { item, _ in
                let fm = FileManager.default
                let ext = UTType(type)?.preferredFilenameExtension ?? "jpg"
                if let u = item as? URL {
                    let dst = tmpDir.appendingPathComponent(UUID().uuidString).appendingPathExtension(u.pathExtension)
                    cont.resume(returning: (try? fm.copyItem(at: u, to: dst)) != nil ? (dst, u.deletingPathExtension().lastPathComponent) : nil)
                } else if let d = item as? Data {
                    let dst = tmpDir.appendingPathComponent(UUID().uuidString).appendingPathExtension(ext)
                    cont.resume(returning: (try? d.write(to: dst)) != nil ? (dst, "Foto") : nil)
                } else if let im = item as? UIImage, let d = im.jpegData(compressionQuality: 0.95) {
                    let dst = tmpDir.appendingPathComponent(UUID().uuidString).appendingPathExtension("jpg")
                    cont.resume(returning: (try? d.write(to: dst)) != nil ? (dst, "Foto") : nil)
                } else {
                    cont.resume(returning: nil)
                }
            }
        }
    }

    /// Abre Editor 2. Desde un complemento no se puede llamar a UIApplication.shared, así que se busca la aplicación
    /// en la cadena de respondedores y se le pide abrir la dirección de la app. Si no se puede, las fotos se quedan
    /// en el buzón y aparecen en el Estudio la próxima vez que se abra la app.
    private func openApp() {
        let sel = NSSelectorFromString("openURL:options:completionHandler:")
        var r: UIResponder? = self
        while let x = r {
            if let app = x as? UIApplication, app.responds(to: sel) {
                typealias Open = @convention(c) (AnyObject, Selector, URL, NSDictionary, ((Bool) -> Void)?) -> Void
                let f = unsafeBitCast(app.method(for: sel), to: Open.self)
                f(app, sel, ShareInbox.url, NSDictionary(), nil)
                return
            }
            r = x.next
        }
    }
}
