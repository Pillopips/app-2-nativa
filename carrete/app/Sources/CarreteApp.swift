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
        let a = Almacen.shared, modo = env["PRUEBA_MODO"] ?? ""
        if modo == "gasta" {
            a.rollos.forEach { a.borra($0.id) }
            // PRUEBA_ROLLOS = "gold200:compacta,trix400:reflex": cada uno con todas las fotos
            for q in (env["PRUEBA_ROLLOS"] ?? "gold200:compacta").split(separator: ",") {
                let c = q.split(separator: ":").map(String.init); a.pon(.de(c[0]), .de(c[1]), max(1, fotos.count))
                if let r = a.puesto { for u in fotos { if let d = try? Data(contentsOf: u) { a.expon(Traida.foto(d), original: d, en: r.id) } }; try? await Task.sleep(for: .seconds(1)); a.rebobina(r.id) }
            }
            carretes.wrappedValue = true; if let r = a.rollos.last { ruta.wrappedValue = [r.id] }
        }
        if modo == "camara" || modo == "carretes" { if a.puesto == nil { a.pon(.de("gold200"), .de("compacta"), 24); if let r = a.puesto { for u in fotos.prefix(3) { if let d = try? Data(contentsOf: u) { a.expon(Traida.foto(d), original: d, en: r.id) } } } } }
        if modo == "objetivos" { if let r = a.puesto { a.borra(r.id) }; a.pon(.de("cinestill800t"), .de(env["PRUEBA_CAM"] ?? "reflex"), 12) }
        if modo == "blancos" { // el mismo RAW con el blanco de la foto, el de antes y el del sol
            for u in fotos where u.pathExtension == "dng" { var f = Foto(); f.raw = true
                if let e = Luz.abre(u, f, lado: 900), let d = Luz.digital(e, lado: 900) { _ = Luz.guarda(d, Almacen.raiz.appendingPathComponent("blanco-\(env["PRUEBA_BLANCO"] ?? "sol")-\(u.deletingPathExtension().lastPathComponent).jpg"), calidad: 0.9) }
                if let d = Luz.normal(u, f, lado: 900) { _ = Luz.guarda(d, Almacen.raiz.appendingPathComponent("blanco-apple-\(u.deletingPathExtension().lastPathComponent).jpg"), calidad: 0.9) } }
            print("BLANCOS LISTOS"); fflush(stdout)
        }
        if modo == "nuevo" { nuevo.wrappedValue = true }
        if modo == "carretes" { carretes.wrappedValue = true }
        if modo == "copias", let r = a.rollos.last(where: \.listo) { ruta.wrappedValue = [r.id]; carretes.wrappedValue = true }
        if modo == "foto", let r = a.rollos.last(where: \.listo) { abre = r.fotos.first?.id; ruta.wrappedValue = [r.id]; carretes.wrappedValue = true }
        while true { try? await Task.sleep(for: .seconds(3)); print("ESTADO", a.rollos.map { "\($0.pelicula) \($0.hechas)/\($0.fotos.count) fallos \($0.fotos.filter(\.fallo).count)" }, Laboratorio.shared.marcha.map { "\($0.fase) \(Int($0.hecho * 100))" } ?? "-"); fflush(stdout) }
    }
    @MainActor static var abre: UUID?
}
#endif
