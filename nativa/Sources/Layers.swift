import CoreImage
import Foundation
import Metal
import MetalKit
import UIKit

/// Capa sobre la foto. Hay dos clases:
/// · las de «Capas» (`over`): van encima del resultado ya terminado; la misma foto con otro preajuste, otra foto, una fuga de luz o polvo,
///   cada una con su mezcla y su opacidad;
/// · las tomas de la doble exposición (`isTake`): se exponen antes del filtro, como en un carrete.
/// Todas van ancladas al encuadre, así que siguen el recorte y salen en la exportación. (Las que no son ni una cosa ni la otra son de las
/// capas de antes de la 0.39, que estaban escondidas: se guardan, pero no se ven.)
struct Layer: Codable, Equatable, Identifiable {
    enum Kind: String, Codable { case look, photo, leak, dust }

    var id = UUID()
    var kind: Kind
    var name: String
    var vis = true
    var op: Float = 1
    var blend = 0
    var top = false
    // foto
    var img: String? = nil          // archivo dentro de Documents/originals (capa-….jpg)
    var s: Float = 0                // tamaño: ×2^s sobre «cubrir»
    var rot: Float = 0              // grados
    var x: Float = 0, y: Float = 0  // desplazamiento en fracción del encuadre (y hacia arriba)
    var fx = false, fy = false, mono = false
    // fuga de luz
    var type = 6
    var hue: Float = 0
    var angle: Float = 0
    var amt: Float = 0.8
    var seed = 1
    // doble exposición (modos 15…21): exposición de esta toma y, en la primera toma, la de la foto base (en pasos)
    var ev: Float = 0
    var bev: Float = 0
    // capas (0.39)
    var over = false                // va encima del resultado
    var look: String? = nil         // preajuste de una capa de filtro (nil = todavía sin elegir)

    static let maxCount = 4
    /// Mezclas de las capas, con nombres que se entienden (modo del sombreador, nombre).
    static let mixes: [(Int, String)] = [(0, "Normal"), (2, "Aclarar"), (1, "Oscurecer"), (3, "Contraste"), (4, "Suave"), (13, "Color")]

    /// Modos de la doble exposición, como los sistemas analógicos (se mezclan en luz, antes del filtro y del grano).
    static let deModes: [(Int, String)] = [(15, "Negativo"), (16, "Diapositiva"), (22, "Relleno"), (17, "Sándwich"), (18, "Laboratorio"),
                                           (19, "Media"), (20, "Aclarar"), (21, "Oscurecer")]
    var isTake: Bool { kind == .photo && blend >= 15 }

    /// Exposición con la que empieza cada toma: en Negativo y Diapositiva la luz se suma, así que la foto base va a −0,4 y
    /// la toma encima a −1,4 (como en la prueba). En Relleno la exposición es un ajuste sobre la mezcla ya medida (0).
    static func defaultEV(_ mode: Int) -> Float { mode == 15 || mode == 16 ? -1.4 : 0 }
    static func defaultBaseEV(_ mode: Int) -> Float { mode == 15 || mode == 16 ? -0.4 : 0 }

    /// Otra toma de una doble exposición.
    static func take(img: String, name: String, mode: Int = 15) -> Layer {
        Layer(kind: .photo, name: name, op: 1, blend: mode, img: img, ev: defaultEV(mode), bev: defaultBaseEV(mode))
    }

    static func randomSeed() -> Int { Int.random(in: 1...9999) }

    /// La misma foto con otro preajuste: entra a la mitad, para que se vea la mezcla desde el principio.
    static func filter(_ look: String? = nil) -> Layer {
        var L = Layer(kind: .look, name: "Filtro", op: 0.5, blend: 0)
        L.over = true
        L.look = look
        return L
    }
    static func photo(img: String) -> Layer {
        var L = Layer(kind: .photo, name: "Foto", op: 0.7, blend: 2, img: img)
        L.over = true
        return L
    }
    static func leak() -> Layer {
        let d = { (id: String) -> Float in ParamTable.index[id].map { ParamTable.defs[$0].def } ?? 0 }
        var L = Layer(kind: .leak, name: "Fuga de luz", op: 0.8, blend: 2, type: 6, hue: d("leakHue"), angle: d("leakAngle"), amt: 0.8, seed: randomSeed())
        L.over = true
        return L
    }
    static func dust() -> Layer {
        var L = Layer(kind: .dust, name: "Polvo", op: 0.8, blend: 2, amt: 0.6, seed: randomSeed())
        L.over = true
        return L
    }

    /// Nombre que se ve: en una capa de filtro, el del preajuste.
    var title: String { kind == .look ? (look.map { LookLibrary.displayName($0) } ?? "Filtro") : name }
    /// ¿Hay algo que pintar?
    var shows: Bool { over && vis && op > 0.001 && (kind != .look || look != nil) }
}

extension Layer {
    private enum K: String, CodingKey { case id, kind, name, vis, op, blend, top, img, s, rot, x, y, fx, fy, mono, type, hue, angle, amt, seed, ev, bev, over, look }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: K.self)
        id = (try? c.decodeIfPresent(UUID.self, forKey: .id)) ?? UUID()
        kind = (try? c.decodeIfPresent(Kind.self, forKey: .kind)) ?? .dust
        name = (try? c.decodeIfPresent(String.self, forKey: .name)) ?? "Capa"
        vis = (try? c.decodeIfPresent(Bool.self, forKey: .vis)) ?? true
        op = (try? c.decodeIfPresent(Float.self, forKey: .op)) ?? 1
        blend = (try? c.decodeIfPresent(Int.self, forKey: .blend)) ?? 0
        top = (try? c.decodeIfPresent(Bool.self, forKey: .top)) ?? false
        img = (try? c.decodeIfPresent(String.self, forKey: .img)) ?? nil
        s = (try? c.decodeIfPresent(Float.self, forKey: .s)) ?? 0
        rot = (try? c.decodeIfPresent(Float.self, forKey: .rot)) ?? 0
        x = (try? c.decodeIfPresent(Float.self, forKey: .x)) ?? 0
        y = (try? c.decodeIfPresent(Float.self, forKey: .y)) ?? 0
        fx = (try? c.decodeIfPresent(Bool.self, forKey: .fx)) ?? false
        fy = (try? c.decodeIfPresent(Bool.self, forKey: .fy)) ?? false
        mono = (try? c.decodeIfPresent(Bool.self, forKey: .mono)) ?? false
        type = (try? c.decodeIfPresent(Int.self, forKey: .type)) ?? 6
        hue = (try? c.decodeIfPresent(Float.self, forKey: .hue)) ?? 0
        angle = (try? c.decodeIfPresent(Float.self, forKey: .angle)) ?? 0
        amt = (try? c.decodeIfPresent(Float.self, forKey: .amt)) ?? 0.8
        seed = (try? c.decodeIfPresent(Int.self, forKey: .seed)) ?? 1
        ev = (try? c.decodeIfPresent(Float.self, forKey: .ev)) ?? 0
        bev = (try? c.decodeIfPresent(Float.self, forKey: .bev)) ?? 0
        over = (try? c.decodeIfPresent(Bool.self, forKey: .over)) ?? false
        look = (try? c.decodeIfPresent(String.self, forKey: .look)) ?? nil
    }
}

/// Fotos de las capas: se guardan normalizadas (orientación arriba, lado largo ≤ 3072) junto a los originales,
/// y se cargan como texturas con mipmaps cuando hacen falta.
final class LayerImages {
    static let shared = LayerImages()
    static let prefix = "capa-"
    private let lock = NSLock()
    private var tex: [String: MTLTexture] = [:]
    private var order: [String] = []
    private var thumbs: [String: UIImage] = [:]

    var dir: URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("originals", isDirectory: true) }

    /// Guarda la imagen elegida como capa. Devuelve el nombre del archivo.
    func store(_ data: Data, maxSide: CGFloat = 3072, quality: CGFloat = 0.92) -> String? {
        guard var ci = CIImage(data: data, options: [.applyOrientationProperty: true]) else { return nil }
        let e = ci.extent
        let k = min(1, maxSide / max(e.width, e.height))
        if k < 1 { ci = ci.transformed(by: CGAffineTransform(scaleX: k, y: k)) }
        let ctx = ImageEngine.shared.context
        let q = CIImageRepresentationOption(rawValue: kCGImageDestinationLossyCompressionQuality as String)
        guard let cs = CGColorSpace(name: CGColorSpace.sRGB),
              let jpg = ctx.jpegRepresentation(of: ci, colorSpace: cs, options: [q: quality]) else { return nil }
        let name = "\(LayerImages.prefix)\(UUID().uuidString).jpg"
        do { try jpg.write(to: dir.appendingPathComponent(name), options: .atomic) } catch { return nil }
        return name
    }

    static func isSafe(_ name: String) -> Bool {
        name.hasPrefix(prefix) && !name.contains("/") && !name.contains("..")
    }

    /// Textura de la foto de una capa (RGBA8 con mipmaps; valores sRGB tal cual, como en la web).
    func texture(_ name: String, device: MTLDevice) -> MTLTexture? {
        guard LayerImages.isSafe(name) else { return nil }
        lock.lock(); defer { lock.unlock() }
        if let t = tex[name] { order.removeAll { $0 == name }; order.append(name); return t }
        let loader = MTKTextureLoader(device: device)
        let opts: [MTKTextureLoader.Option: Any] = [.SRGB: false, .generateMipmaps: true, .allocateMipmaps: true,
                                                    .textureUsage: MTLTextureUsage.shaderRead.rawValue, .origin: MTKTextureLoader.Origin.topLeft]
        guard let t = try? loader.newTexture(URL: dir.appendingPathComponent(name), options: opts) else { return nil }
        tex[name] = t
        order.append(name)
        while order.count > 6 { tex[order.removeFirst()] = nil }
        return t
    }

    /// Miniatura cuadrada para la lista de capas.
    func thumb(_ name: String) -> UIImage? {
        lock.lock(); defer { lock.unlock() }
        if let t = thumbs[name] { return t }
        guard LayerImages.isSafe(name), let im = UIImage(contentsOfFile: dir.appendingPathComponent(name).path) else { return nil }
        let t = im.preparingThumbnail(of: CGSize(width: 96, height: 96 * im.size.height / max(1, im.size.width))) ?? im
        thumbs[name] = t
        return t
    }

    /// Borra las fotos de capas que ya no usa ninguna foto de la galería ni ningún look.
    func prune(keep: Set<String>) {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(atPath: dir.path) else { return }
        for f in files where f.hasPrefix(LayerImages.prefix) && !keep.contains(f) {
            let u = dir.appendingPathComponent(f)
            // solo las que llevan un rato sin usarse (la foto abierta puede tener una recién añadida sin guardar)
            if let d = (try? fm.attributesOfItem(atPath: u.path))?[.modificationDate] as? Date, Date().timeIntervalSince(d) > 86400 {
                try? fm.removeItem(at: u)
            }
        }
    }
}

/// Lo que el sombreador necesita de las capas visibles: 68 números (n + 4×4 vectores) y hasta 4 texturas.
struct LayerRun {
    var u = [Float](repeating: 0, count: 68)
    var tex: [MTLTexture?] = [nil, nil, nil, nil]

    /// `looks` = la foto ya revelada para cada capa de filtro.
    static func make(_ layers: [Layer], device: MTLDevice, queue: MTLCommandQueue, looks: [UUID: MTLTexture] = [:]) -> LayerRun? {
        var r = LayerRun()
        var n = 0
        var baseDone = false
        for L in layers where n < Layer.maxCount && L.vis && L.op > 0.001 {
            var t: MTLTexture?
            switch L.kind {
            case .look:
                guard let p = looks[L.id] else { continue }
                t = p
            case .photo:
                guard let name = L.img, let pt = LayerImages.shared.texture(name, device: device) else { continue }
                t = pt
            case .dust:
                t = DustTexture.shared.texture(seed: Float(L.seed), device: device, queue: queue)
                if t == nil { continue }
            case .leak: t = nil
            }
            let A = 4 + n * 4, B = 4 + 16 + n * 4, C = 4 + 32 + n * 4, D = 4 + 48 + n * 4
            switch L.kind { case .photo: r.u[A] = 0; case .leak: r.u[A] = 1; case .dust: r.u[A] = 2; case .look: r.u[A] = 3 }
            r.u[A + 1] = L.op; r.u[A + 2] = Float(L.blend); r.u[A + 3] = L.top || L.over ? 1 : 0
            switch L.kind {
            case .look: break
            case .photo:
                r.u[B] = pow(2, L.s); r.u[B + 1] = L.rot * .pi / 180; r.u[B + 2] = L.x; r.u[B + 3] = L.y
                r.u[C] = L.fx ? -1 : 1; r.u[C + 1] = L.fy ? -1 : 1
                r.u[C + 2] = Float(t?.width ?? 1); r.u[C + 3] = Float(t?.height ?? 1)
                r.u[D] = L.mono ? 1 : 0
                r.u[D + 1] = L.ev
                if L.isTake && !baseDone { r.u[D + 2] = L.bev; baseDone = true }      // la foto base se expone una sola vez
            case .leak:
                r.u[B] = Float(L.type); r.u[B + 1] = L.hue; r.u[B + 2] = Float(L.seed); r.u[B + 3] = L.angle
                r.u[C] = L.amt
            case .dust:
                r.u[B] = L.amt
            }
            r.tex[n] = t
            n += 1
        }
        guard n > 0 else { return nil }
        r.u[0] = Float(n)
        return r
    }
}
