import SwiftUI

// MARK: - Películas y cámaras

struct Pelicula: Identifiable, Hashable {
    let id: String, nombre: String, corto: String, iso: Int, dice: String
    let fondo: Color, franja: Color, letra: Color
    static func == (a: Pelicula, b: Pelicula) -> Bool { a.id == b.id }
    func hash(into h: inout Hasher) { h.combine(id) }

    static let todas: [Pelicula] = [
        .init(id: "gold200", nombre: "Kodak Gold 200", corto: "Gold", iso: 200, dice: "Cálida y de verano. Para sol y tardes largas.", fondo: .hex(0xE3A72F), franja: .hex(0x9A3B1E), letra: .hex(0x2A1708)),
        .init(id: "portra400", nombre: "Kodak Portra 400", corto: "Portra", iso: 400, dice: "Suave, con la piel natural. Para retratos y para casi todo.", fondo: .hex(0xCDB9A6), franja: .hex(0x6C4B6E), letra: .hex(0x2B1D2C)),
        .init(id: "ultramax400", nombre: "Kodak UltraMax 400", corto: "UltraMax", iso: 400, dice: "Color vivo y grano a la vista. La de los viajes y las fiestas.", fondo: .hex(0x2F6FA8), franja: .hex(0xF0B93A), letra: .white),
        .init(id: "superia400", nombre: "Fujifilm Superia 400", corto: "Superia", iso: 400, dice: "Verdes marcados y sombras frescas.", fondo: .hex(0x2E7D55), franja: .hex(0xE9E4D4), letra: .white),
        .init(id: "ektar100", nombre: "Kodak Ektar 100", corto: "Ektar", iso: 100, dice: "La de grano más fino en color. Rojos y azules fuertes; pide mucha luz.", fondo: .hex(0xC2412A), franja: .hex(0xF3E3CC), letra: .white),
        .init(id: "cinestill800t", nombre: "CineStill 800T", corto: "800T", iso: 800, dice: "Para la noche. Las luces sacan un halo rojo; de día sale azul.", fondo: .hex(0x1D2D4A), franja: .hex(0xD4362B), letra: .white),
        .init(id: "kodak800", nombre: "Kodak 800 de desechable", corto: "800", iso: 800, dice: "La de las cámaras de usar y tirar. De noche y con flash.", fondo: .hex(0xEFC53B), franja: .hex(0x1B1B1B), letra: .hex(0x1B1B1B)),
        .init(id: "trix400", nombre: "Kodak Tri-X 400", corto: "Tri-X", iso: 400, dice: "Blanco y negro de reportaje, con grano y carácter.", fondo: .hex(0x2B2B2A), franja: .hex(0xB9B08A), letra: .white),
        .init(id: "recording2475", nombre: "Kodak Recording 2475", corto: "2475", iso: 1250, dice: "El blanco y negro de grano más gordo. Muchos grises, sin blancos ni negros fuertes.", fondo: .hex(0x9A9A95), franja: .hex(0xB8322A), letra: .hex(0x141414)),
        .init(id: "kodachrome64", nombre: "Kodak Kodachrome 64", corto: "Kodachrome", iso: 64, dice: "La diapositiva clásica de revista. Rojos profundos, sombras duras.", fondo: .hex(0x8E2A22), franja: .hex(0xE8C27A), letra: .white),
        .init(id: "velvia50", nombre: "Fujifilm Velvia 50", corto: "Velvia", iso: 50, dice: "Para paisaje, con colores muy fuertes. Con mucha luz se quema antes que las demás.", fondo: .hex(0x4B2E6B), franja: .hex(0x7FBF8E), letra: .white),
        .init(id: "ektachromep1600", nombre: "Kodak Ektachrome P1600", corto: "Ektachrome", iso: 1600, dice: "Diapositiva de grano gordo, para atardeceres y poca luz. Rosas y rojos cálidos, azules hondos.", fondo: .hex(0xDB6A33), franja: .hex(0x173B6E), letra: .white),
        .init(id: "scotch1000", nombre: "ScotchChrome 1000", corto: "Scotch", iso: 1000, dice: "Diapositiva con aún más grano. Colores apagados y claros que tiran a verde amarillento.", fondo: .hex(0xE6E0C4), franja: .hex(0x2A6E6B), letra: .hex(0x17302F)),
        .init(id: "lomochromepurple", nombre: "LomoChrome Purple", corto: "Purple", iso: 400, dice: "Experimental. Los verdes salen morados y el cielo, verde agua.", fondo: .hex(0x6A3C8C), franja: .hex(0xF2C14E), letra: .white),
        .init(id: "lomochrometurquoise", nombre: "LomoChrome Turquoise", corto: "Turquoise", iso: 400, dice: "Experimental. El cielo sale naranja y la piel, azul.", fondo: .hex(0x1F9AA0), franja: .hex(0xF07E3A), letra: .white),
    ]
    /// Ya no se pueden poner, pero los carretes que se hicieron con ellas siguen abriéndose y revelándose.
    static let retiradas: [Pelicula] = [
        .init(id: "fuji400", nombre: "Fujifilm 400", corto: "Fuji", iso: 400, dice: "", fondo: .hex(0x8DB596), franja: .hex(0x1F4D3A), letra: .hex(0x10291E)),
        .init(id: "hp5plus400", nombre: "Ilford HP5 Plus", corto: "HP5", iso: 400, dice: "Blanco y negro más suave, con muchos grises.", fondo: .hex(0xE8E8E4), franja: .hex(0x4A4A48), letra: .hex(0x161616)),
        .init(id: "ektachromee100", nombre: "Kodak Ektachrome E100", corto: "E100", iso: 100, dice: "Diapositiva limpia y fresca, con blancos blancos.", fondo: .hex(0x7FA7C9), franja: .hex(0x1C3A5E), letra: .hex(0x0E2136)),
    ]
    /// Diapositiva: no hay negativo, así que tampoco copia en papel.
    var diapositiva: Bool { ["kodachrome64", "velvia50", "ektachromee100", "ektachromep1600", "scotch1000"].contains(id) }
    var papeles: [Papel] { diapositiva ? [] : ["trix400", "hp5plus400", "recording2475"].contains(id) ? Papel.grises : Papel.color }
    static func de(_ id: String) -> Pelicula { (todas + retiradas).first { $0.id == id } ?? todas[0] }
}

// MARK: - Papeles

struct Papel: Identifiable, Hashable {
    let id: String, arriba: String, abajo: String, dice: String
    var nombre: String { arriba + " " + abajo }
    static let color: [Papel] = [
        .init(id: "kodak_portra", arriba: "Kodak", abajo: "Portra", dice: "El más suave: menos contraste y piel más suave."),
        .init(id: "fuji_crystal", arriba: "Fuji", abajo: "Crystal", dice: "Algo más de contraste que el Kodak Portra."),
        .init(id: "kodak_premier", arriba: "Kodak", abajo: "Premier", dice: "Cielos hacia el turquesa y tonos cálidos más intensos."),
        .init(id: "kodak_2393", arriba: "Kodak", abajo: "2393", dice: "El de las copias de cine: rojos anaranjados y blancos algo cremosos."),
    ]
    static let grises: [Papel] = [
        .init(id: "ilford_suave", arriba: "Ilford", abajo: "suave", dice: "Muchos grises y negros flojos."),
        .init(id: "ilford_normal", arriba: "Ilford", abajo: "normal", dice: "Algo más de contraste que el suave."),
        .init(id: "ilford_duro", arriba: "Ilford", abajo: "duro", dice: "El de más contraste de los tres."),
    ]
    static func de(_ id: String?) -> Papel? { (color + grises).first { $0.id == id } }
}

// MARK: - Lo que se elige en Opciones

enum Original: String, CaseIterable { case foto, raw, no }
enum Album: String { case uno, rollo, no }           // en Fotos: todas en «Carrete», un álbum por carrete o ninguno
enum Opciones {
    static var x3: Bool { UserDefaults.standard.bool(forKey: "x3") }
    static var visor: Bool { UserDefaults.standard.bool(forKey: "visor") }              // ver el carrete antes de disparar
    static var completo: Bool { UserDefaults.standard.bool(forKey: "completo") }        // el carrete terminado: copias, negativos y hoja
    static var soloPapel: Bool { UserDefaults.standard.bool(forKey: "soloPapel") }      // a Fotos, solo la del papel. De serie van las dos
    static var album: Album { Album(rawValue: UserDefaults.standard.string(forKey: "album") ?? "") ?? .uno }
    static var original: Original { Original(rawValue: UserDefaults.standard.string(forKey: "original") ?? "") ?? .foto }
}

/// La versión, leída de la propia app: nunca escrita a mano.
enum Version {
    static let corta = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    static let numero = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
}

struct Camara: Identifiable, Hashable {
    let id: String, nombre: String, focal: Double, dice: String      // focal: con la que se abre
    let enfoca: Bool, flash: Bool, zoom: Bool
    /// Los botones del zoom, en milímetros: 0,5, 1, 2 y, si se activa en Opciones, 3.
    func paradas(ultra: Bool, tele: Double?) -> [Double] { zoom ? (ultra ? [13] : []) + [24, 48] + (tele.map { $0 > 60 ? [$0.rounded()] : [] } ?? []) : [focal] }
    /// Sin el x3 se para en 70: de ahí para arriba la cámara principal ya no da detalle.
    func tope(tele: Double?) -> Double { !zoom ? focal : tele != nil ? (id == "reflex" ? 135 : 105) : 70 }
    /// La de las fotos de la 0.1, que no la llevan apuntada.
    var antigua: Double { id == "compacta" ? 35 : id == "reflex" ? 50 : 30 }
    static let todas: [Camara] = [
        .init(id: "compacta", nombre: "Compacta", focal: 24, dice: "De los 90, con zoom y flash. Enfoca sola: a la persona si la hay, o al paisaje.", enfoca: true, flash: true, zoom: true),
        .init(id: "reflex", nombre: "Réflex", focal: 48, dice: "La más nítida, con zoom. De cerca desenfoca el fondo; en un paisaje, no.", enfoca: true, flash: false, zoom: true),
        .init(id: "desechable", nombre: "Desechable", focal: 30, dice: "De plástico, 30 mm fijos. Con poca luz, flash.", enfoca: false, flash: true, zoom: false),
    ]
    static func de(_ id: String) -> Camara { todas.first { $0.id == id } ?? todas[0] }
}

// MARK: - Lo que se guarda

struct Foto: Codable, Identifiable, Hashable {
    var id = UUID()
    var fecha = Date()
    var semilla = Int.random(in: 1...999_999)
    var raw = false                 // el original es un RAW (luz tal cual) o una foto ya procesada
    var propia = true               // hecha con la cámara de la app (se recorta a la focal) o traída de Fotos
    var ev = 11.0                   // luz de la escena
    var comp = 0.0
    var flash = false
    var focoX = 0.5, focoY = 0.5    // en la foto ya recortada y derecha
    var metros = 0.0                // ya no se usa: hasta la 0.2 salía de un dato del iPhone que no vale
    var distancia: Double?          // a cuántos metros enfocó la cámara, por la posición del objetivo
    var recorte = 1.0               // cuánto del lado largo se aprovecha
    var focal: Double?              // mm del objetivo puesto (optativo: los carretes de la 0.1 no lo tienen)
    var version: String?            // con qué versión de la app se reveló
    var solapa: Bool?               // el iPhone dejaba empezar otra foto mientras procesaba la anterior
    var toque: Bool?                // el punto de enfoque lo eligió el dedo; si no, enfoca la cámara
    var redondo: Bool?              // ojo de pez en círculo
    var reflejos: Double?           // cuánto se ven los círculos de luz del objetivo (más de 0,05 se notan)
    var sinReflejos: Bool?          // se ha pedido la copia sin ellos
    var rehacer: Bool?              // hay copia, pero se está haciendo otra
    var vez: Int?                   // cuántas copias van: para no enseñar la vieja
    var originalEnFotos: Bool?
    var alta = false                // vertical
    var revelada = false
    var fallo = false
    var intentos = 0
    var enFotos = false
    var ficha = ""
    var luz: Double?                // más o menos luz pedida al revelar, de -2 a +2
    var papel: String?              // el papel elegido. La copia sin papel no se toca nunca
    var papelEnFotos: String?       // el papel de la copia que ya está en Fotos
    /// Ya está en Fotos todo lo que tiene que estar.
    var guardada: Bool { guard let papel else { return enFotos }; return papelEnFotos == papel && (Opciones.soloPapel || enFotos) }
}

struct Rollo: Codable, Identifiable, Hashable {
    var id = UUID()
    var pelicula: String, camara: String, total: Int
    var fecha = Date()
    var fotos: [Foto] = []
    var cerrado = false             // rebobinado: a revelar
    var suelto: Bool?               // no es un carrete: fotos de la galería reveladas aparte
    var peli: Pelicula { .de(pelicula) }
    var cam: Camara { .de(camara) }
    var quedan: Int { max(0, total - fotos.count) }
    var hechas: Int { fotos.filter { $0.revelada || $0.fallo }.count }
    var listo: Bool { cerrado && hechas == fotos.count }
}

@MainActor
final class Almacen: ObservableObject {
    static let shared = Almacen()
    @Published private(set) var rollos: [Rollo] = []
    @Published private(set) var vuelta = 0        // cambia cuando sale una prueba o una copia nueva
    nonisolated static let raiz: URL = {
        let u = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("rollos")
        try? FileManager.default.createDirectory(at: u, withIntermediateDirectories: true)
        var v = URLResourceValues(); v.isExcludedFromBackup = true; var w = u; try? w.setResourceValues(v)     // los RAW no caben en la copia de iCloud
        return u
    }()
    private let indice = Almacen.raiz.appendingPathComponent("rollos.json")

    init() {
        guard let d = try? Data(contentsOf: indice) else { return }
        if let r = try? JSONDecoder().decode([Rollo].self, from: d) { rollos = r; return }
        // la lista no se entiende entera: se aparta tal cual antes de tocar nada, y se salvan los carretes que sí se leen. Antes se empezaba de cero y se escribía encima
        try? d.write(to: Self.raiz.appendingPathComponent("rollos-dañada.json"), options: .atomic)
        rollos = ((try? JSONDecoder().decode([Quiza].self, from: d)) ?? []).compactMap(\.rollo)
    }
    private struct Quiza: Decodable { var rollo: Rollo?; init(from d: Decoder) throws { rollo = try? Rollo(from: d) } }
    private func guarda() { if let d = try? JSONEncoder().encode(rollos) { try? d.write(to: indice, options: .atomic) } }

    var puesto: Rollo? { rollos.first { !$0.cerrado } }
    func rollo(_ id: UUID) -> Rollo? { rollos.first { $0.id == id } }
    nonisolated static func archivo(_ r: UUID, _ f: UUID, _ que: String) -> URL { raiz.appendingPathComponent(r.uuidString).appendingPathComponent(f.uuidString + "." + que) }

    /// Lo que se enseña y se guarda: la copia en su papel o, si no tiene, la de siempre.
    nonisolated static func visible(_ r: UUID, _ f: Foto) -> URL { if let p = f.papel { let u = archivo(r, f.id, p + ".jpg"); if FileManager.default.fileExists(atPath: u.path) { return u } }; return archivo(r, f.id, "jpg") }

    /// Fotos de la galería, reveladas aparte: no gastan el carrete que haya puesto.
    func sueltas(_ p: Pelicula, _ c: Camara, _ fs: [(Foto, URL)]) -> UUID? {
        var r = Rollo(pelicula: p.id, camara: c.id, total: fs.count); r.suelto = true; r.cerrado = true
        let d = Self.raiz.appendingPathComponent(r.id.uuidString); try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        for (f, u) in fs { var g = f; g.id = UUID(); g.semilla = Int.random(in: 1...999_999); if (try? FileManager.default.copyItem(at: u, to: Self.archivo(r.id, g.id, "orig"))) != nil { r.fotos.append(g) } }
        guard !r.fotos.isEmpty else { try? FileManager.default.removeItem(at: d); return nil }
        rollos.insert(r, at: 0); guarda(); Laboratorio.shared.sigue(); return r.id
    }
    func pon(_ p: Pelicula, _ c: Camara, _ n: Int) {
        guard puesto == nil else { return }
        let r = Rollo(pelicula: p.id, camara: c.id, total: n)
        try? FileManager.default.createDirectory(at: Self.raiz.appendingPathComponent(r.id.uuidString), withIntermediateDirectories: true)
        rollos.insert(r, at: 0); guarda()
    }
    /// Gasta un fotograma: guarda el original y encarga la prueba rápida.
    @discardableResult
    func expon(_ f: Foto, original: Data, en id: UUID) -> Bool {
        guard let i = rollos.firstIndex(where: { $0.id == id }), !rollos[i].cerrado, rollos[i].quedan > 0 else { return false }
        do { try original.write(to: Self.archivo(id, f.id, "orig"), options: .atomic) } catch { return false }
        rollos[i].fotos.append(f); guarda()
        Laboratorio.shared.prueba(rollos[i], f)
        return true
    }
    /// La foto recién hecha: el original pesa de 25 a 75 MB y se escribe aparte, para no parar la pantalla entre foto y foto.
    private static let disco = DispatchQueue(label: "disco", qos: .userInitiated)
    func expon(aparte f: Foto, original: Data, en id: UUID, _ hecho: @escaping @MainActor (Bool) -> Void) {
        Self.disco.async {
            let u = Self.archivo(id, f.id, "orig"), bien = (try? original.write(to: u, options: .atomic)) != nil
            Task { @MainActor in
                // aunque se haya rebobinado mientras llegaba, la foto es de ese carrete
                guard bien, let i = self.rollos.firstIndex(where: { $0.id == id }), self.rollos[i].quedan > 0 else { try? FileManager.default.removeItem(at: u); hecho(false); return }
                let sitio = self.rollos[i].fotos.firstIndex { $0.fecha > f.fecha } ?? self.rollos[i].fotos.count      // en el orden en que se dispararon
                self.rollos[i].fotos.insert(f, at: sitio); self.guarda()
                Laboratorio.shared.prueba(self.rollos[i], f)
                if self.rollos[i].cerrado { Laboratorio.shared.sigue() }
                hecho(true)
            }
        }
    }
    func rebobina(_ id: UUID) {
        guard let i = rollos.firstIndex(where: { $0.id == id }) else { return }
        if rollos[i].fotos.isEmpty { borra(id); return }
        rollos[i].cerrado = true; guarda(); Laboratorio.shared.sigue()
    }
    func cambia(_ r: UUID, _ f: UUID, _ que: (inout Foto) -> Void) {
        guard let i = rollos.firstIndex(where: { $0.id == r }), let j = rollos[i].fotos.firstIndex(where: { $0.id == f }) else { return }
        que(&rollos[i].fotos[j]); vuelta += 1; guarda()
    }
    /// Hace otra copia del mismo negativo, con los mismos cristales, con o sin los círculos de luz. La que hay se queda hasta que salga la nueva.
    func reflejos(_ r: UUID, _ f: UUID, quitar: Bool) { cambia(r, f) { $0.sinReflejos = quitar; $0.rehacer = true; $0.intentos = 0 }; Laboratorio.shared.sigue() }
    /// Otra copia del mismo negativo con más o menos luz.
    func luz(_ r: UUID, _ f: UUID, _ x: Double) { cambia(r, f) { $0.luz = x == 0 ? nil : x; $0.rehacer = true; $0.intentos = 0 }; Laboratorio.shared.sigue() }
    func hayOriginal(_ r: UUID, _ f: UUID) -> Bool { FileManager.default.fileExists(atPath: Self.archivo(r, f, "orig").path) }
    func hayNueva() { vuelta += 1 }
    func borra(_ id: UUID) {
        rollos.removeAll { $0.id == id }; guarda()
        try? FileManager.default.removeItem(at: Self.raiz.appendingPathComponent(id.uuidString))
    }
    /// Los originales digitales solo hacen falta para volver a revelar.
    func pesoOriginales(_ r: Rollo) -> Int64 {
        r.fotos.reduce(0) { $0 + Int64((try? Self.archivo(r.id, $1.id, "orig").resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) }
    }
    func borraOriginales(_ r: Rollo) { for f in r.fotos { try? FileManager.default.removeItem(at: Self.archivo(r.id, f.id, "orig")) }; vuelta += 1 }
    func otraVez(_ id: UUID) {
        guard let i = rollos.firstIndex(where: { $0.id == id }) else { return }
        for j in rollos[i].fotos.indices { rollos[i].fotos[j].rehacer = nil; rollos[i].fotos[j].revelada = false; rollos[i].fotos[j].fallo = false; rollos[i].fotos[j].intentos = 0; rollos[i].fotos[j].enFotos = false; rollos[i].fotos[j].papelEnFotos = nil }
        guarda(); Laboratorio.shared.sigue()
    }
}

// MARK: - Colores y letra

extension Color {
    static func hex(_ v: UInt32) -> Color { Color(red: Double(v >> 16 & 255) / 255, green: Double(v >> 8 & 255) / 255, blue: Double(v & 255) / 255) }
    static let mesa = Color.hex(0xECECEA)       // mesa de luz: gris neutro, para no engañar al ojo
    static let tinta = Color.hex(0x141414)
    static let tenue = Color.hex(0x5B5B59)
    static let raya = Color.hex(0xCDCDC9)
    static let negativo = Color.hex(0xB0441A)   // el naranja del negativo, el único color
    static let cuerpo = Color.hex(0x111111)
}
extension Date { var dia: String { formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "es_ES"))) } }
extension Font {
    static func titulo(_ s: CGFloat) -> Font { .system(size: s, weight: .bold).width(.condensed) }
}
