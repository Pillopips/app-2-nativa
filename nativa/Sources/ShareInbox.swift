import Foundation
import UIKit

/// Buzón compartido entre la app y su complemento de «Compartir» (Editor2Share).
/// El complemento deja ahí las fotos que le mandan desde Fotos u otras apps y la app las recoge al abrirse.
///
/// Camino principal: una carpeta del grupo de apps (App Group). Al instalar con Sideloadly u otra herramienta el nombre
/// del grupo puede cambiar, así que se lee el nombre de verdad del perfil de firma que lleva dentro cada paquete
/// (embedded.mobileprovision) y, si no se encuentra, se prueba con el de fábrica.
/// Camino de reserva (si el grupo no funciona): un portapapeles con nombre propio, que comparten las apps firmadas por
/// la misma cuenta. Solo para pocas fotos, porque el complemento tiene poca memoria.
enum ShareInbox {
    static let defaultGroup = "group.com.pillopips.editor2"
    static let pasteboard = "com.pillopips.editor2.compartido"
    static let pbPhoto = "com.pillopips.editor2.photo"
    static let pbName = "com.pillopips.editor2.name"
    static let url = URL(string: "editor2://compartido")!

    /// Grupos de apps que tiene este paquete según su perfil de firma, más el de fábrica.
    static func groups() -> [String] {
        var g: [String] = []
        if let u = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
           let d = try? Data(contentsOf: u),
           let s = d.range(of: Data("<?xml".utf8)),
           let e = d.range(of: Data("</plist>".utf8), in: s.lowerBound..<d.endIndex),
           let pl = (try? PropertyListSerialization.propertyList(from: d.subdata(in: s.lowerBound..<e.upperBound), format: nil)) as? [String: Any],
           let ent = pl["Entitlements"] as? [String: Any],
           let arr = ent["com.apple.security.application-groups"] as? [String] {
            g += arr.filter { !$0.contains("*") }
        }
        if !g.contains(defaultGroup) { g.append(defaultGroup) }
        return g
    }

    /// Carpeta del buzón (nil si el grupo de apps no está disponible en esta instalación).
    static var dir: URL? {
        let fm = FileManager.default
        for id in groups() {
            guard let c = fm.containerURL(forSecurityApplicationGroupIdentifier: id) else { continue }
            let d = c.appendingPathComponent("Compartido", isDirectory: true)
            try? fm.createDirectory(at: d, withIntermediateDirectories: true)
            // comprobar que de verdad se puede escribir (sin el permiso, la ruta existe pero no deja)
            let probe = d.appendingPathComponent(".prueba")
            if (try? Data().write(to: probe)) != nil {
                try? fm.removeItem(at: probe)
                return d
            }
        }
        return nil
    }

    /// Nombre de archivo que guarda también el nombre original: «<uuid>__<nombre>.<ext>».
    static func fileName(original: String, ext: String) -> String {
        let clean = original.replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "__", with: "_")
        return "\(UUID().uuidString)__\(clean).\(ext.isEmpty ? "img" : ext)"
    }

    /// Nombre original a partir del nombre de archivo del buzón.
    static func originalName(_ file: String) -> String? {
        let stem = (file as NSString).deletingPathExtension
        guard let r = stem.range(of: "__") else { return nil }
        let n = String(stem[r.upperBound...])
        return n.isEmpty ? nil : n
    }

    /// Saca todo lo que haya en el buzón (archivos y portapapeles): datos y nombre original. Lo recogido se borra.
    static func takeAll() -> [(Data, String?)] {
        var out: [(Data, String?)] = []
        let fm = FileManager.default
        if let d = dir, let files = try? fm.contentsOfDirectory(at: d, includingPropertiesForKeys: [.creationDateKey]) {
            let sorted = files.filter { !$0.lastPathComponent.hasPrefix(".") }.sorted {
                let a = (try? $0.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
                let b = (try? $1.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
                return a < b
            }
            for f in sorted {
                if let data = try? Data(contentsOf: f) { out.append((data, originalName(f.lastPathComponent))) }
                try? fm.removeItem(at: f)
            }
        }
        if let pb = UIPasteboard(name: UIPasteboard.Name(pasteboard), create: false), pb.numberOfItems > 0 {
            for item in pb.items {
                guard let data = item[pbPhoto] as? Data else { continue }
                let name = (item[pbName] as? Data).flatMap { String(data: $0, encoding: .utf8) }
                out.append((data, name))
            }
            pb.items = []
        }
        return out
    }
}
