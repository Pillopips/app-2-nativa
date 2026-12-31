import Photos
import SwiftUI

@main
struct CarreteApp: App {
    @Environment(\.scenePhase) private var fase
    @State private var arrancada = false
    @State private var descanso = UIBackgroundTaskIdentifier.invalid
    var body: some Scene {
        WindowGroup { Raiz() }
            .onChange(of: fase) { _, f in
                if f == .active {
                    if descanso != .invalid { UIApplication.shared.endBackgroundTask(descanso); descanso = .invalid }
                    let volvia = Laboratorio.shared.fondo; Laboratorio.shared.fondo = false
                    if volvia || !arrancada { arrancada = true; Laboratorio.shared.repasa() }
                    Laboratorio.shared.sigue()
                } else if f == .background {
                    Laboratorio.shared.fondo = true
                    // iOS deja unos segundos: por si le da tiempo a acabar la foto que tiene entre manos
                    descanso = UIApplication.shared.beginBackgroundTask { Laboratorio.shared.aparta(); UIApplication.shared.endBackgroundTask(descanso); descanso = .invalid }
                }
            }
    }
}

struct Raiz: View {
    @State private var carretes = false
    @State private var nuevo = false
    @State private var ruta: [UUID] = []
    var body: some View {
        PantallaCamara(visible: !carretes && !nuevo, irACarretes: { ruta = []; carretes = true }, ponerCarrete: { nuevo = true })
            .fullScreenCover(isPresented: $carretes) { PantallaCarretes(ruta: $ruta) { carretes = false } }
            .sheet(isPresented: $nuevo) { PantallaNuevo { nuevo = false }.preferredColorScheme(.light) }
            #if targetEnvironment(simulator)
            .task { await Prueba.monta(carretes: $carretes, nuevo: $nuevo, ruta: $ruta) }
            #endif
    }
}

#if targetEnvironment(simulator)
/// Solo en el iPhone simulado de GitHub: gasta un carrete con fotos libres y abre cada pantalla para las capturas.
enum Prueba {
    static var env: [String: String] { ProcessInfo.processInfo.environment }
    static var fotos: [URL] { env["PRUEBA_FOTOS"].flatMap { try? FileManager.default.contentsOfDirectory(at: URL(fileURLWithPath: $0), includingPropertiesForKeys: nil).sorted { $0.lastPathComponent < $1.lastPathComponent } } ?? [] }
    static func apunta(_ s: String) {
        guard let d = env["PRUEBA_SALIDA"], !d.isEmpty else { return }
        let u = URL(fileURLWithPath: d + "/dedos.txt"), x = Data((s + "\n").utf8)
        if let f = try? FileHandle(forWritingTo: u) { f.seekToEndOfFile(); f.write(x); try? f.close() } else { try? x.write(to: u) }
    }
    static var visor: URL? { env["PRUEBA_VISOR"].map { URL(fileURLWithPath: $0) } }
    @MainActor static func monta(carretes: Binding<Bool>, nuevo: Binding<Bool>, ruta: Binding<[UUID]>) async {
        let a = Almacen.shared, modo = env["PRUEBA_MODO"] ?? ""; setvbuf(stdout, nil, _IOLBF, 0)
        if modo != "album" { for k in ["original", "album"] { UserDefaults.standard.removeObject(forKey: k) } }        // por si la prueba del álbum se quedó a medias
        if let o = env["PRUEBA_OPCIONES"] { for k in ["visor", "completo", "soloPapel"] { UserDefaults.standard.set(o.contains(k), forKey: k) } }
        if modo == "gasta" {
            a.rollos.forEach { a.borra($0.id) }
            // PRUEBA_ROLLOS = "gold200:compacta,trix400:reflex": cada uno con todas las fotos
            for q in (env["PRUEBA_ROLLOS"] ?? "gold200:compacta").split(separator: ",") {
                let c = q.split(separator: ":").map(String.init); a.pon(.de(c[0]), .de(c[1]), max(1, fotos.count))
                if let r = a.puesto { for u in fotos { if let d = try? Data(contentsOf: u) { let n = u.lastPathComponent; var f = Traida.foto(d); if n.contains("redondo") { f.redondo = true; f.focal = 13 }; if n.contains("medio") { f.focal = 13 }; if n.contains("flash") { f.flash = true }; a.expon(f, original: d, en: r.id) } }; try? await Task.sleep(for: .seconds(1)); a.rebobina(r.id) }
            }
            carretes.wrappedValue = true; if let r = a.rollos.last { ruta.wrappedValue = [r.id] }
        }
        if modo == "camara" || modo == "carretes" || modo == "suelta" { if a.puesto == nil { a.pon(.de("gold200"), .de("compacta"), 24); if let r = a.puesto { for u in fotos.prefix(3) { if let d = try? Data(contentsOf: u) { a.expon(Traida.foto(d), original: d, en: r.id) } } } } }
        if modo == "objetivos" { if let r = a.puesto { a.borra(r.id) }; a.pon(.de(env["PRUEBA_PELI"].flatMap { $0.isEmpty ? nil : $0 } ?? "cinestill800t"), .de(env["PRUEBA_CAM"] ?? "reflex"), 12) }
        if modo == "blancos" { // el mismo RAW con el blanco de la foto, el de antes y el del sol
            for u in fotos where u.pathExtension == "dng" { var f = Foto(); f.raw = true
                if let e = Luz.abre(u, f, lado: 900), let d = Luz.digital(e, lado: 900) { _ = Luz.guarda(d, Almacen.raiz.appendingPathComponent("blanco-\(env["PRUEBA_BLANCO"] ?? "sol")-\(u.deletingPathExtension().lastPathComponent).jpg"), calidad: 0.9) }
                if let d = Luz.normal(u, f, lado: 900) { _ = Luz.guarda(d, Almacen.raiz.appendingPathComponent("blanco-apple-\(u.deletingPathExtension().lastPathComponent).jpg"), calidad: 0.9) } }
            print("BLANCOS LISTOS"); fflush(stdout)
        }
        if modo == "nuevo" { nuevo.wrappedValue = true }
        if modo == "carretes" || modo == "suelta" { carretes.wrappedValue = true }
        if modo == "copias", let r = a.rollos.last(where: \.listo) { ruta.wrappedValue = [r.id]; carretes.wrappedValue = true }
        if modo == "reflejos" { // la foto con más círculos de luz: se pide la copia sin ellos
            let t = a.rollos.filter(\.listo).flatMap { r in r.fotos.map { (r.id, $0) } }; print("REFLEJOS", t.map { String(format: "%.3f", $0.1.reflejos ?? -1) })
            if let (r, f) = t.max(by: { ($0.1.reflejos ?? 0) < ($1.1.reflejos ?? 0) }) {
                a.cambia(r, f.id) { $0.reflejos = 0.2 }                                  // para ver el botón aunque ninguna los tenga
                abre = f.id; ruta.wrappedValue = [r]; carretes.wrappedValue = true; try? await Task.sleep(for: .seconds(12))
                try? FileManager.default.copyItem(at: Almacen.archivo(r, f.id, "jpg"), to: Almacen.raiz.appendingPathComponent("con-reflejos.jpg"))
                a.reflejos(r, f.id, quitar: true)
                while a.rollo(r)?.fotos.first(where: { $0.id == f.id })?.rehacer == true { try? await Task.sleep(for: .seconds(1)) }
                try? FileManager.default.copyItem(at: Almacen.archivo(r, f.id, "jpg"), to: Almacen.raiz.appendingPathComponent("sin-reflejos.jpg")); print("REFLEJOS QUITADOS"); fflush(stdout)
            }
        }
        if modo == "luz", let r = a.rollos.last(where: \.listo), let f = r.fotos.first(where: \.revelada) { // otra copia con más luz, y en papel
            a.cambia(r.id, f.id) { $0.papel = r.peli.papeles.first?.id }; a.luz(r.id, f.id, 1.5); abre = f.id; ruta.wrappedValue = [r.id]; carretes.wrappedValue = true
            while a.rollo(r.id)?.fotos.first(where: { $0.id == f.id })?.rehacer == true { try? await Task.sleep(for: .seconds(1)) }
            print("LUZ HECHA", a.rollo(r.id)?.fotos.first { $0.id == f.id }.map { "\($0.luz ?? 0) papel \($0.papel ?? "-") existe \(FileManager.default.fileExists(atPath: Almacen.visible(r.id, $0).path)) \(Almacen.visible(r.id, $0).lastPathComponent.suffix(20))" } ?? "?"); fflush(stdout)
        }
        if modo == "cuarto", let r = a.rollos.last(where: \.listo) { // todos los papeles, negativos y la hoja, con su tiempo
            for f in r.fotos.prefix(3) { for p in r.peli.papeles { let q = Date(); _ = await CuartoOscuro.yaMismo { CuartoOscuro.papelRapido(r, f, p.id) }; let h = Date(); let b = await CuartoOscuro.yaMismo { CuartoOscuro.papel(r, f, p.id) }; print("PAPEL", p.id, b, String(format: "prueba %.2f s, copia %.2f s", h.timeIntervalSince(q), Date().timeIntervalSince(h))) }; let h = Date(); print("NEGATIVO", await CuartoOscuro.hazlo { CuartoOscuro.negativo(r, f) } != nil, String(format: "%.2f s", Date().timeIntervalSince(h)), "tintes", (try? Data(contentsOf: Almacen.archivo(r.id, f.id, "tintes.jpg")).count) ?? 0, "copia", (try? Data(contentsOf: Almacen.archivo(r.id, f.id, "jpg")).count) ?? 0) }
            let h = Date(); print("HOJA", await CuartoOscuro.hazlo { CuartoOscuro.hoja(r) } != nil, String(format: "%.2f s", Date().timeIntervalSince(h))); 
            // el afinado del visor, con un RAW y la imagen que Apple saca de él
            if let f = r.fotos.first(where: \.raw), let im = Luz.normal(Almacen.archivo(r.id, f.id, "orig"), f, lado: 360), let e = Luz.abre(Almacen.archivo(r.id, f.id, "orig"), f, lado: 1200, deprisa: true) {
                let t = Almacen.raiz.appendingPathComponent("visor-prueba.jpg"); _ = Luz.guarda(im, t, calidad: 0.95)
                if let q = CuartoOscuro.lee(t) {
                    var b = [UInt8](repeating: 255, count: q.w * q.h * 4), s = [Float](repeating: 0, count: q.w * q.h * 3); for i in 0..<(q.w * q.h) { b[i * 4] = q.b[i * 3 + 2]; b[i * 4 + 1] = q.b[i * 3 + 1]; b[i * 4 + 2] = q.b[i * 3] }
                    carrete_muestra(b, Int32(q.w * 4), Int32(q.w), Int32(q.h), [0, 0, 1, 1], 0, 0, &s, Int32(q.w), Int32(q.h)); Afinado.deCero()
                    for _ in 0..<2 { Afinado.guarda(f.id, .init(rgb: s, w: q.w, h: q.h, blanco: [1, 0, 0, 0, 1, 0, 0, 0, 1], lente: "ancha")); Afinado.aprende(f, e) }
                    print("AFINADO", Afinado.fotos, Afinado.cocina("ancha").color); Afinado.deCero(); print("AFINADO BORRADO", Afinado.fotos, Afinado.cocina("ancha").color)
                }
                try? FileManager.default.removeItem(at: t)
            }
            print("CUARTO LISTO"); fflush(stdout)
        }
        if modo == "album", let r = a.rollos.last(where: \.listo), r.fotos.count > 2 { // de verdad, en las Fotos del simulado: un álbum para todo y uno por carrete
            func hay(_ t: String) -> String { let o = PHFetchOptions(); o.predicate = NSPredicate(format: "title = %@", t); let q = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .albumRegular, options: o); return "\(q.count) álbumes «\(t)» con " + (0..<q.count).map { "\(PHAsset.fetchAssets(in: q.object(at: $0), options: nil).count)" }.joined(separator: ", ") }
            for f in r.fotos { a.cambia(r.id, f.id) { $0.propia = true } }; let c = a.rollo(r.id) ?? r
            func di(_ v: Any...) { let x = v.map { "\($0)" }.joined(separator: " "); print(x); apunta(x) }
            let antes = Opciones.original; UserDefaults.standard.set("no", forKey: "original"); di("ÁLBUM permiso", PHPhotoLibrary.authorizationStatus(for: .readWrite).rawValue, "sin acceso", Albumes.sinAcceso)
            for (m, fs) in [("uno", [c.fotos[0]]), ("uno", [c.fotos[1]]), ("rollo", [c.fotos[2]])] { UserDefaults.standard.set(m, forKey: "album"); di("ÁLBUM", m, await Guardar.en(c, fs) ?? "bien", hay("Carrete"), "/", hay("\(r.peli.nombre), \(r.fecha.dia)")) }
            // dos veces a la vez la misma foto: tiene que entrar una sola copia
            let otra = c.fotos[0]; a.cambia(r.id, otra.id) { $0.enFotos = false }; let habia = PHAsset.fetchAssets(with: nil).count, t1 = Task { await Guardar.en(c, [otra]) }, t2 = Task { await Guardar.en(c, [otra]) }; _ = await t1.value; _ = await t2.value
            di("ÁLBUM doble toque, copias nuevas:", PHAsset.fetchAssets(with: nil).count - habia)
            UserDefaults.standard.removeObject(forKey: "album"); di("ÁLBUM original", await Guardar.originales(c, [c.fotos[0]], .foto) ?? "-", await Guardar.originales(c, [c.fotos[0]], .raw) ?? "-", "en Fotos hay", PHAsset.fetchAssets(with: nil).count); UserDefaults.standard.set(antes.rawValue, forKey: "original")
            for f in r.fotos.prefix(3) { a.cambia(r.id, f.id) { $0.enFotos = false; $0.originalEnFotos = nil } }; di("ÁLBUM LISTO"); fflush(stdout)
        }
        if modo == "grano" { // los carretes que se le dicen, revelados de verdad con una foto; y si llevan negativo, también sus papeles y la hoja
            func deja(_ u: URL, _ n: String) { let t = Almacen.raiz.appendingPathComponent("grano-" + n + ".jpg"); try? FileManager.default.removeItem(at: t); try? FileManager.default.copyItem(at: u, to: t) }
            for q in (env["PRUEBA_ROLLOS"] ?? "").split(separator: ",").map(String.init) {
                guard let u = fotos.first(where: { $0.lastPathComponent.contains("sol") }) ?? fotos.first, let d = try? Data(contentsOf: u), let s = Suelta.guarda(d), let id = a.sueltas(.de(q), .de("reflex"), [(s.foto, s.url)]) else { print("GRANO NO", q); continue }
                let h = Date(); while a.rollo(id)?.listo == false { try? await Task.sleep(for: .seconds(1)) }
                guard let r = a.rollo(id), let f = r.fotos.first else { print("GRANO NO", q); continue }
                print("GRANO", r.peli.nombre, "iso", carrete_iso(q) == Int32(r.peli.iso), "revelada", f.revelada, Int(Date().timeIntervalSince(h)), "s.", f.ficha); deja(Almacen.archivo(id, f.id, "jpg"), q)
                if !r.peli.diapositiva {
                    for p in r.peli.papeles { print("GRANO papel", p.id, await CuartoOscuro.yaMismo { CuartoOscuro.papel(r, f, p.id) }); deja(Almacen.archivo(id, f.id, p.id + ".jpg"), q + "-" + p.id) }
                    let n = await CuartoOscuro.yaMismo { CuartoOscuro.negativo(r, f) }, j = await CuartoOscuro.hazlo { CuartoOscuro.hoja(r) }; print("GRANO negativo", n != nil, "hoja", j != nil); if let n { deja(n, q + "-negativo") }; if let j { deja(j, q + "-hoja") }
                }
                a.borra(id)
            }
            print("GRANO LISTO"); fflush(stdout)
        }
        if modo == "original", let r = a.rollos.last(where: \.listo) { // la original que iría a Fotos
            for f in r.fotos { let t = Almacen.raiz.appendingPathComponent("original-\(f.id).jpg"), h = Date(); print("ORIGINAL", Luz.original(Almacen.archivo(r.id, f.id, "orig"), f, a: t), Date().timeIntervalSince(h), (try? Data(contentsOf: t).count) ?? 0) }; print("ORIGINALES LISTAS"); fflush(stdout)
        }
        if modo == "opciones" { carretes.wrappedValue = true }
        if modo == "foto", let r = a.rollos.last(where: \.listo) { for f in r.fotos { a.cambia(r.id, f.id) { $0.propia = true; $0.originalEnFotos = nil } }; abre = r.fotos.first?.id; ruta.wrappedValue = [r.id]; carretes.wrappedValue = true }
        while true { try? await Task.sleep(for: .seconds(3)); print("ESTADO", a.rollos.map { "\($0.pelicula) \($0.hechas)/\($0.fotos.count) fallos \($0.fotos.filter(\.fallo).count)" }, Laboratorio.shared.marcha.map { "\($0.fase) \(Int($0.hecho * 100))" } ?? "-"); fflush(stdout) }
    }
    @MainActor static var abre: UUID?
}
#endif
