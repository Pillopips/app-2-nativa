import Photos
import SwiftUI

// MARK: - Tus carretes

struct PantallaCarretes: View {
    @ObservedObject var alm = Almacen.shared
    @ObservedObject var lab = Laboratorio.shared
    @Binding var ruta: [UUID]
    var volver: () -> Void
    @State private var nuevo = false
    @State private var opciones = false
    @State private var rebobinar: Rollo?

    var body: some View {
        NavigationStack(path: $ruta) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline) { Text("Carretes").font(.titulo(40)); Spacer(); Button { opciones = true } label: { Image(systemName: "gearshape").font(.system(size: 18, weight: .semibold)).frame(width: 44, height: 44) }.accessibilityLabel("Opciones"); Button(action: volver) { Label("Cámara", systemImage: "camera").font(.system(size: 16, weight: .semibold)).frame(minHeight: 44) } }.padding(.top, 8)
                    Text("Carrete \(Version.corta) (\(Version.numero))").font(.system(size: 14)).foregroundStyle(Color.tenue).padding(.bottom, 14)
                    if let r = alm.puesto { puesto(r) } else { Button("Poner un carrete") { nuevo = true }.buttonStyle(BotonLleno()).padding(.bottom, 8) }
                    let otros = alm.rollos.filter(\.cerrado)
                    if !otros.isEmpty { Text("Gastados").font(.titulo(22)).padding(.top, 30).padding(.bottom, 2) }
                    ForEach(otros) { r in NavigationLink(value: r.id) { fila(r) }.buttonStyle(.plain); Divider().overlay(Color.raya) }
                }.padding(.horizontal, 20).padding(.bottom, 40)
            }
            .background(Color.mesa.ignoresSafeArea()).foregroundStyle(Color.tinta).tint(.tinta)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { PantallaRollo(id: $0, ruta: $ruta) }
        }
        .preferredColorScheme(.light)
        .sheet(isPresented: $nuevo) { PantallaNuevo { nuevo = false; volver() } }
        .sheet(isPresented: $opciones) { PantallaOpciones() }
        #if targetEnvironment(simulator)
        .task { if Prueba.env["PRUEBA_MODO"] == "opciones" { try? await Task.sleep(for: .seconds(1)); opciones = true } }
        #endif
        .confirmationDialog("¿Rebobinar antes de acabarlo?", isPresented: Binding(get: { rebobinar != nil }, set: { if !$0 { rebobinar = nil } }), titleVisibility: .visible, presenting: rebobinar) { r in
            Button(r.fotos.isEmpty ? "Quitar el carrete" : "Rebobinar y revelar \(r.fotos.count)") { let v = r.fotos.isEmpty; alm.rebobina(r.id); if !v { ruta = [r.id] } }
        } message: { r in Text(r.fotos.isEmpty ? "No has hecho ninguna foto con él." : "Las \(r.quedan) que quedan se pierden, como en un carrete de verdad.") }
    }

    private func puesto(_ r: Rollo) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 18) {
                Cartucho(p: r.peli).frame(width: 150, height: 132)
                VStack(alignment: .leading, spacing: 3) {
                    Text(r.peli.nombre).font(.titulo(24)).fixedSize(horizontal: false, vertical: true)
                    Text(r.cam.nombre).font(.system(size: 15)).foregroundStyle(Color.tenue)
                    Text("\(r.fotos.count) de \(r.total)").font(.titulo(30)).monospacedDigit().padding(.top, 6)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 10) {
                Button(r.quedan == 0 ? "Revelar" : "Seguir") { if r.quedan == 0 { alm.rebobina(r.id); ruta = [r.id] } else { volver() } }.buttonStyle(BotonLleno())
                if r.quedan > 0 { Button(r.fotos.isEmpty ? "Quitar" : "Rebobinar") { rebobinar = r }.buttonStyle(BotonRaya()) }
            }
        }.padding(18).background(.white, in: RoundedRectangle(cornerRadius: 14))
    }
    private func fila(_ r: Rollo) -> some View {
        HStack(spacing: 14) {
            Cartucho(p: r.peli, lengua: false).frame(width: 46, height: 74)
            VStack(alignment: .leading, spacing: 2) {
                Text(r.peli.nombre).font(.system(size: 17, weight: .semibold))
                Text(r.fecha.dia + ", " + r.cam.nombre.lowercased()).font(.system(size: 15)).foregroundStyle(Color.tenue)
                if !r.listo { Text(lab.marcha?.rollo == r.id ? "Revelando \(r.hechas + 1) de \(r.fotos.count)" : "En cola, \(r.hechas) de \(r.fotos.count)").font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.negativo) }
            }
            Spacer(minLength: 8)
            if let f = r.fotos.first(where: \.revelada) { Copia(url: Almacen.archivo(r.id, f.id, "jpg"), lado: 300, marca: f.vez ?? 0).frame(width: 74, height: 74).clipShape(RoundedRectangle(cornerRadius: 3)) }
            Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tenue)
        }.padding(.vertical, 14).contentShape(Rectangle())
    }
}

// MARK: - Opciones

struct PantallaOpciones: View {
    @Environment(\.dismiss) private var cierra
    @AppStorage("x3") private var x3 = false
    @AppStorage("original") private var original = Original.foto

    var body: some View {
        VStack(spacing: 0) {
            HStack { Text("Opciones").font(.titulo(28)); Spacer(); Button { cierra() } label: { Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).frame(width: 44, height: 44) }.accessibilityLabel("Cerrar") }.padding(.leading, 20).padding(.trailing, 8).padding(.top, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Guardar también la original").font(.titulo(22)).padding(.top, 10).padding(.bottom, 6)
                    VStack(spacing: 0) {
                        fila(.foto, "Foto normal", "La del iPhone, sin película y a todo su tamaño.")
                        Divider().padding(.leading, 50)
                        fila(.raw, "RAW", "Para retocarla después. Ocupa entre 25 y 75 MB por foto.")
                        Divider().padding(.leading, 50)
                        fila(.no, "No guardarla", "Solo la copia revelada.")
                    }.background(.white, in: RoundedRectangle(cornerRadius: 12))
                    Text("Va a Fotos a la vez que la copia, solo con las fotos hechas desde Carrete.").font(.system(size: 15)).foregroundStyle(Color.tenue).padding(.top, 8)
                    if Objetivo.tieneX3 {
                        Text("Zoom").font(.titulo(22)).padding(.top, 26).padding(.bottom, 6)
                        Toggle(isOn: $x3) {
                            VStack(alignment: .leading, spacing: 1) {
                                Text("Usar el x3 del iPhone").font(.system(size: 17, weight: .semibold))
                                Text("El zoom llega a 105 mm, y a 135 en la réflex. Apagado, llega a 70 con la cámara principal.").font(.system(size: 15)).foregroundStyle(Color.tenue).fixedSize(horizontal: false, vertical: true)
                            }
                        }.tint(Color.negativo).padding(.vertical, 12).padding(.horizontal, 14).background(.white, in: RoundedRectangle(cornerRadius: 12))
                    }
                    Text("Carrete \(Version.corta) (\(Version.numero))").font(.system(size: 15)).foregroundStyle(Color.tenue).frame(maxWidth: .infinity).padding(.top, 30)
                }.padding(.horizontal, 20).padding(.bottom, 24)
            }
        }
        .background(Color.mesa.ignoresSafeArea()).foregroundStyle(Color.tinta).tint(.tinta).preferredColorScheme(.light)
    }
    private func fila(_ o: Original, _ t: String, _ d: String) -> some View {
        Button { original = o } label: {
            HStack(spacing: 14) {
                Image(systemName: original == o ? "largecircle.fill.circle" : "circle").font(.system(size: 22)).foregroundStyle(original == o ? Color.negativo : Color.tenue)
                VStack(alignment: .leading, spacing: 1) { Text(t).font(.system(size: 17, weight: .semibold)); Text(d).font(.system(size: 15)).foregroundStyle(Color.tenue).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true) }
                Spacer(minLength: 0)
            }.padding(.vertical, 10).padding(.horizontal, 14).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(original == o ? .isSelected : [])
    }
}

// MARK: - Poner un carrete

struct PantallaNuevo: View {
    var hecho: () -> Void
    @Environment(\.dismiss) private var cierra
    @AppStorage("peli") private var peli = "gold200"
    @AppStorage("cam") private var cam = "compacta"
    @AppStorage("fotos") private var n = 24
    @State private var sitio: String?

    var body: some View {
        VStack(spacing: 0) {
            HStack { Text("Poner un carrete").font(.titulo(28)); Spacer(); Button { cierra() } label: { Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).frame(width: 44, height: 44) }.accessibilityLabel("Cerrar") }.padding(.leading, 20).padding(.trailing, 8).padding(.top, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 0) { ForEach(Pelicula.todas) { p in
                            Button { withAnimation { sitio = p.id } } label: { Cartucho(p: p, lengua: p.id == peli).frame(width: 180, height: 148) }.buttonStyle(.plain).id(p.id)
                                .scrollTransition { c, f in c.scaleEffect(f.isIdentity ? 1 : 0.72).opacity(f.isIdentity ? 1 : 0.75) }
                        } }.scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.viewAligned).scrollPosition(id: $sitio, anchor: .center).contentMargins(.horizontal, margen, for: .scrollContent).padding(.top, 4).padding(.bottom, 8)
                    let p = Pelicula.de(peli)
                    VStack(spacing: 4) { Text(p.nombre).font(.titulo(30)); Text(p.dice).font(.system(size: 16)).foregroundStyle(Color.tenue).multilineTextAlignment(.center).frame(minHeight: 44, alignment: .top) }.frame(maxWidth: .infinity).padding(.horizontal, 28)
                    Text("Cámara").font(.titulo(22)).padding(.top, 8).padding(.horizontal, 20).padding(.bottom, 6)
                    VStack(spacing: 0) { ForEach(Camara.todas) { c in
                        Button { cam = c.id } label: {
                            HStack(spacing: 14) {
                                Image(systemName: cam == c.id ? "largecircle.fill.circle" : "circle").font(.system(size: 22)).foregroundStyle(cam == c.id ? Color.negativo : Color.tenue)
                                VStack(alignment: .leading, spacing: 1) { Text(c.nombre).font(.system(size: 17, weight: .semibold)); Text(c.dice).font(.system(size: 15)).foregroundStyle(Color.tenue).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true) }
                                Spacer(minLength: 0)
                            }.padding(.vertical, 8).padding(.horizontal, 14).contentShape(Rectangle())
                        }.buttonStyle(.plain).accessibilityAddTraits(cam == c.id ? .isSelected : [])
                        if c.id != Camara.todas.last?.id { Divider().padding(.leading, 50) }
                    } }.background(.white, in: RoundedRectangle(cornerRadius: 12)).padding(.horizontal, 20)
                    Text("Fotos").font(.titulo(22)).padding(.top, 14).padding(.horizontal, 20).padding(.bottom, 6)
                    HStack(spacing: 8) { ForEach([6, 12, 24, 36], id: \.self) { k in
                        Button { n = k } label: { Text("\(k)").font(.titulo(24)).foregroundStyle(n == k ? .white : Color.tinta).frame(maxWidth: .infinity, minHeight: 52).background(n == k ? Color.tinta : .white, in: RoundedRectangle(cornerRadius: 10)) }.buttonStyle(.plain).accessibilityAddTraits(n == k ? .isSelected : [])
                    } }.padding(.horizontal, 20)
                }.padding(.bottom, 12)
            }
            Button("Poner \(Pelicula.de(peli).corto), \(n) fotos") { Almacen.shared.pon(.de(peli), .de(cam), n); hecho() }.buttonStyle(BotonLleno()).padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 8)
        }
        .background(Color.mesa.ignoresSafeArea()).foregroundStyle(Color.tinta).tint(.tinta)
        .onAppear { sitio = peli }
        .onChange(of: sitio) { _, s in if let s, s != peli { peli = s; UISelectionFeedbackGenerator().selectionChanged() } }
    }
    private var margen: CGFloat { max(0, (UIScreen.main.bounds.width - 180) / 2) }
}

// MARK: - Un carrete: la tira mientras se revela, las copias cuando está

struct PantallaRollo: View {
    let id: UUID
    @Binding var ruta: [UUID]
    @ObservedObject var alm = Almacen.shared
    @ObservedObject var lab = Laboratorio.shared
    @State private var ver: Foto?
    @State private var aviso: String?
    @State private var borrar = false
    @State private var guardando = false

    var body: some View {
        if let r = alm.rollo(id) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Button { ruta = [] } label: { Label("Carretes", systemImage: "chevron.left").font(.system(size: 16, weight: .semibold)).frame(minHeight: 44) }
                        Spacer()
                        Menu {
                            if r.listo, alm.pesoOriginales(r) > 0 {
                                Button("Revelar otra vez", systemImage: "arrow.clockwise") { alm.otraVez(id) }
                                Button("Borrar los originales (\(ByteCountFormatter.string(fromByteCount: alm.pesoOriginales(r), countStyle: .file)))", systemImage: "externaldrive.badge.minus") { alm.borraOriginales(r) }
                            }
                            Button("Borrar el carrete", systemImage: "trash", role: .destructive) { borrar = true }
                        } label: { Image(systemName: "ellipsis").font(.system(size: 18, weight: .semibold)).frame(width: 44, height: 44) }.accessibilityLabel("Más opciones")
                    }
                    Text(r.peli.nombre).font(.titulo(34))
                    Text("\(r.cam.nombre). \(r.fotos.count) \(r.fotos.count == 1 ? "foto" : "fotos"), \(r.fecha.dia)").font(.system(size: 16)).foregroundStyle(Color.tenue).padding(.bottom, 16)
                    if r.listo { copias(r) } else { revelando(r) }
                }.padding(.horizontal, 20).padding(.bottom, 40)
            }
            .background(Color.mesa.ignoresSafeArea()).foregroundStyle(Color.tinta).toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $ver) { f in PantallaFoto(rollo: id, foto: f.id) { ver = nil } }
            #if targetEnvironment(simulator)
            .task { if let x = Prueba.abre { try? await Task.sleep(for: .seconds(1)); ver = r.fotos.first { $0.id == x } } }
            #endif
            .alert(aviso ?? "", isPresented: Binding(get: { aviso != nil }, set: { if !$0 { aviso = nil } })) { Button("Vale") {} }
            .confirmationDialog("¿Borrar este carrete?", isPresented: $borrar, titleVisibility: .visible) { Button("Borrar el carrete y sus fotos", role: .destructive) { ruta = []; alm.borra(id) } } message: { Text("Las que ya guardaste en Fotos se quedan.") }
        }
    }

    // la tira de negativos: naranja donde aún no hay nada, y las fotos van saliendo
    private func revelando(_ r: Rollo) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            let m = lab.marcha.flatMap { $0.rollo == id ? $0 : nil }
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) { Text(m == nil ? "En espera" : "Revelando \(min(r.hechas + 1, r.fotos.count)) de \(r.fotos.count)").font(.titulo(26)).foregroundStyle(Color.negativo); Spacer(); if let m { Text("\(Int(m.hecho * 100)) %").font(.titulo(22)).monospacedDigit() } }
                GeometryReader { g in ZStack(alignment: .leading) { Capsule().fill(Color.raya); Capsule().fill(Color.negativo).frame(width: g.size.width * (Double(r.hechas) + (m?.hecho ?? 0)) / Double(max(1, r.fotos.count))) } }.frame(height: 6)
                Text(m?.fase ?? "Empieza cuando acabe el que hay delante.").font(.system(size: 16)).foregroundStyle(Color.tenue)
            }
            let tiras = stride(from: 0, to: r.fotos.count, by: 3).map { Array(r.fotos[$0..<min($0 + 3, r.fotos.count)]) }
            VStack(spacing: 10) { ForEach(Array(tiras.enumerated()), id: \.offset) { i, t in tira(r, t, i * 3, m) } }
            Text("Puedes dejar el móvil quieto: la pantalla no se apaga. Si sales de la app se para, y al volver sigue por donde iba.").font(.system(size: 15)).foregroundStyle(Color.tenue)
        }
    }
    private func tira(_ r: Rollo, _ t: [Foto], _ desde: Int, _ m: Laboratorio.Marcha?) -> some View {
        GeometryReader { g in
            let w = g.size.width / 3, h = g.size.height
            ZStack(alignment: .topLeading) {
                Pelicula35(huecos: 24).fill(Color.hex(0x24130B), style: FillStyle(eoFill: true))
                ForEach(Array(t.enumerated()), id: \.element.id) { k, f in
                    Button { if f.revelada { ver = f } } label: {
                        ZStack {
                            LinearGradient(colors: [.hex(0xB65A2C), .hex(0x8E3E1C)], startPoint: .top, endPoint: .bottom)
                            if f.revelada { Copia(url: Almacen.archivo(r.id, f.id, "jpg"), lado: 400, marca: f.vez ?? 0) }
                            else if f.fallo { Text("Velada").font(.system(size: 14, weight: .semibold)).foregroundStyle(.white) }
                            else if let m, m.foto == f.id { GeometryReader { q in Rectangle().fill(.white.opacity(0.28)).frame(height: q.size.height * m.hecho).frame(maxHeight: .infinity, alignment: .bottom) } }
                            else { Text("\(desde + k + 1)").font(.titulo(22)).foregroundStyle(.white.opacity(0.75)) }
                        }.frame(width: w - 8, height: h * 0.68).clipShape(RoundedRectangle(cornerRadius: 2))
                    }.buttonStyle(.plain).offset(x: w * CGFloat(k) + 4, y: h * 0.16).accessibilityLabel("Foto \(desde + k + 1)" + (f.revelada ? ", revelada" : ""))
                }
            }
        }.aspectRatio(3 * 1.5 * 0.68, contentMode: .fit)
    }

    private func copias(_ r: Rollo) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            let faltan = r.fotos.filter { $0.revelada && !$0.enFotos }
            if faltan.isEmpty { Label("Todas guardadas en Fotos", systemImage: "checkmark").font(.system(size: 16, weight: .semibold)) }
            else { Button(guardando ? "Guardando…" : faltan.count == 1 ? "Guardar en Fotos" : "Guardar las \(faltan.count) en Fotos") { guardando = true; Task { aviso = await Guardar.en(r, faltan); guardando = false } }.buttonStyle(BotonLleno()).disabled(guardando) }
            HStack(alignment: .top, spacing: 12) { ForEach(0..<2, id: \.self) { c in VStack(spacing: 12) { ForEach(columna(r, c)) { f in
                Button { if f.revelada { ver = f } } label: {
                    Group { if f.revelada { Copia(url: Almacen.archivo(r.id, f.id, "jpg"), lado: 900, marca: f.vez ?? 0, llena: true) } else { Color.hex(0x3A1B0D).overlay { Text("Velada").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white) } } }
                        .aspectRatio(f.alta ? 2 / 3.0 : 1.5, contentMode: .fit).padding(6).background(.white).shadow(color: .black.opacity(0.16), radius: 3, y: 1.5)
                }.buttonStyle(.plain).accessibilityLabel("Foto \((r.fotos.firstIndex(of: f) ?? 0) + 1)")
            } } } }
        }
    }
    /// Cada foto, a la columna que va más corta.
    private func columna(_ r: Rollo, _ c: Int) -> [Foto] {
        var h = [0.0, 0.0], s: [[Foto]] = [[], []]
        for f in r.fotos { let k = h[0] <= h[1] ? 0 : 1; s[k].append(f); h[k] += f.alta ? 1.5 : 0.667 }
        return s[c]
    }
}

enum Guardar {
    static func en(_ r: Rollo, _ fs: [Foto]) async -> String? {
        let p = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard p == .authorized || p == .limited else { return "Carrete no puede guardar en Fotos. Dale permiso en Ajustes, Carrete, Fotos." }
        var bien = 0, sinOriginal = 0
        for f in fs {
            let n = "Carrete \(r.peli.corto) \((r.fotos.firstIndex { $0.id == f.id } ?? 0) + 1)"
            // la original primero: si se enseñan por orden de llegada, la copia queda la última
            if Opciones.original != .no, f.propia, f.originalEnFotos != true, await Almacen.shared.hayOriginal(r.id, f.id) {
                if await original(r, f, n) { await Almacen.shared.cambia(r.id, f.id) { $0.originalEnFotos = true } } else { sinOriginal += 1 }
            }
            if await mete(Almacen.archivo(r.id, f.id, "jpg"), n + ".jpg", f.fecha) { bien += 1; await Almacen.shared.cambia(r.id, f.id) { $0.enFotos = true } }
        }
        if bien < fs.count { return "Se han guardado \(bien) de \(fs.count). Mira si queda sitio en el iPhone y vuelve a intentarlo." }
        return sinOriginal == 0 ? nil : sinOriginal == 1 ? "La copia está guardada, pero la original no se ha podido guardar." : "Las copias están guardadas, pero \(sinOriginal) originales no se han podido guardar."
    }
    private static func mete(_ u: URL, _ nombre: String, _ fecha: Date) async -> Bool {
        do {
            try await PHPhotoLibrary.shared().performChanges { let q = PHAssetCreationRequest.forAsset(); let o = PHAssetResourceCreationOptions(); o.originalFilename = nombre; q.addResource(with: .photo, fileURL: u, options: o); q.creationDate = fecha }
            return true
        } catch { print("NO SE GUARDA", nombre, error.localizedDescription); return false }
    }
    /// La foto que hizo el iPhone: revelada por él, o el RAW tal cual.
    private static func original(_ r: Rollo, _ f: Foto, _ nombre: String) async -> Bool {
        let u = Almacen.archivo(r.id, f.id, "orig"), cruda = Opciones.original == .raw && f.raw, t = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + (cruda ? ".dng" : ".jpg"))
        defer { try? FileManager.default.removeItem(at: t) }
        let lista = await Task.detached(priority: .userInitiated) { autoreleasepool { cruda ? (try? FileManager.default.copyItem(at: u, to: t)) != nil : Luz.original(u, f, a: t) } }.value
        return lista ? await mete(t, nombre + (cruda ? " original.dng" : " original.jpg"), f.fecha) : false
    }
}

// MARK: - Una copia, en grande

struct PantallaFoto: View {
    let rollo: UUID
    @State var foto: UUID
    var cierra: () -> Void
    @ObservedObject var alm = Almacen.shared
    @ObservedObject var lab = Laboratorio.shared
    @State private var digital = false
    @State private var aviso: String?

    var body: some View {
        if let r = alm.rollo(rollo), let f = r.fotos.first(where: { $0.id == foto }) {
            VStack(spacing: 0) {
                HStack {
                    Button(action: cierra) { Image(systemName: "xmark").font(.system(size: 18, weight: .semibold)).frame(width: 48, height: 48) }.accessibilityLabel("Cerrar")
                    Spacer()
                    Text("\((r.fotos.firstIndex(of: f) ?? 0) + 1) de \(r.fotos.count)").font(.system(size: 16, weight: .semibold)).monospacedDigit()
                    Spacer()
                    ShareLink(item: Almacen.archivo(rollo, foto, "jpg")) { Image(systemName: "square.and.arrow.up").font(.system(size: 18, weight: .semibold)).frame(width: 48, height: 48) }.accessibilityLabel("Compartir")
                }.padding(.horizontal, 6)
                TabView(selection: $foto) { ForEach(r.fotos.filter(\.revelada)) { q in Lupa(url: Almacen.archivo(rollo, q.id, digital && q.id == foto ? "digital.jpg" : "jpg"), vez: q.vez ?? 0).tag(q.id) } }.tabViewStyle(.page(indexDisplayMode: .never))
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) { Text(digital ? "La foto del móvil" : r.peli.nombre).font(.titulo(24)); Text(digital ? "Como la habría hecho el iPhone, sin película" : "\(r.cam.nombre), \(Int((f.focal ?? r.cam.antigua).rounded())) mm\(f.redondo == true ? " en redondo" : ""). \(f.ficha)\(f.version.map { ". Revelada con la " + $0 } ?? "")").font(.system(size: 15)).foregroundStyle(.white.opacity(0.7)).fixedSize(horizontal: false, vertical: true) }
                    if f.rehacer == true {
                        HStack(spacing: 10) { ProgressView().tint(.white); Text(lab.marcha?.foto == f.id ? "Haciendo otra copia, \(Int((lab.marcha?.hecho ?? 0) * 100)) %" : "En cola para otra copia").font(.system(size: 16, weight: .medium)).monospacedDigit() }.frame(minHeight: 44)
                    } else if f.sinReflejos == true || (f.reflejos ?? 0) > 0.05, alm.hayOriginal(rollo, foto) {
                        Button { alm.reflejos(rollo, foto, quitar: f.sinReflejos != true) } label: { Label(f.sinReflejos == true ? "Poner los reflejos" : "Quitar los reflejos", systemImage: f.sinReflejos == true ? "circle.hexagongrid.fill" : "circle.hexagongrid").font(.system(size: 16, weight: .semibold)).frame(minHeight: 44).contentShape(Rectangle()) }.buttonStyle(.plain)
                    }
                    HStack(spacing: 10) {
                        Button(f.enFotos ? "Guardada" : "Guardar") { Task { aviso = await Guardar.en(r, [f]) } }.buttonStyle(BotonLleno(fondo: .white, letra: .tinta)).disabled(f.enFotos).opacity(f.enFotos ? 0.55 : 1)
                        Text("Mantén: digital").font(.system(size: 17, weight: .medium)).frame(maxWidth: .infinity, minHeight: 52).overlay(RoundedRectangle(cornerRadius: 10).stroke(.white.opacity(0.4), lineWidth: 1)).contentShape(Rectangle())
                            .gesture(DragGesture(minimumDistance: 0).onChanged { _ in digital = true }.onEnded { _ in digital = false }).accessibilityAddTraits(.isButton).accessibilityAction { digital.toggle() }
                    }
                }.padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 8)
            }
            .foregroundStyle(.white).background(Color.cuerpo.ignoresSafeArea()).preferredColorScheme(.dark)
            .alert(aviso ?? "", isPresented: Binding(get: { aviso != nil }, set: { if !$0 { aviso = nil } })) { Button("Vale") {} }
        }
    }
}

/// Foto que se acerca con dos dedos o tocando dos veces, hasta el tamaño real.
struct Lupa: UIViewRepresentable {
    let url: URL
    var vez = 0
    func makeCoordinator() -> C { C() }
    final class C: NSObject, UIScrollViewDelegate {
        let im = UIImageView(); var url: URL?, vez = 0
        func viewForZooming(in s: UIScrollView) -> UIView? { im }
        func scrollViewDidZoom(_ s: UIScrollView) { let a = s.bounds.size, c = s.contentSize; s.contentInset = UIEdgeInsets(top: max(0, (a.height - c.height) / 2), left: max(0, (a.width - c.width) / 2), bottom: 0, right: 0) }
        @objc func dos(_ g: UITapGestureRecognizer) { guard let s = g.view as? UIScrollView else { return }; if s.zoomScale > s.minimumZoomScale * 1.05 { s.setZoomScale(s.minimumZoomScale, animated: true) } else { let p = g.location(in: im), z = max(1 / UIScreen.main.scale, s.minimumZoomScale * 2), t = CGSize(width: s.bounds.width / z, height: s.bounds.height / z); s.zoom(to: CGRect(x: p.x - t.width / 2, y: p.y - t.height / 2, width: t.width, height: t.height), animated: true) } }
    }
    final class S: UIScrollView {
        var alCambiar: (() -> Void)?; private var antes = CGSize.zero
        override func layoutSubviews() { super.layoutSubviews(); if bounds.size != antes { antes = bounds.size; alCambiar?() } }
    }
    func makeUIView(context: Context) -> S {
        let s = S(); s.delegate = context.coordinator; s.showsVerticalScrollIndicator = false; s.showsHorizontalScrollIndicator = false; s.contentInsetAdjustmentBehavior = .never; s.addSubview(context.coordinator.im)
        let g = UITapGestureRecognizer(target: context.coordinator, action: #selector(C.dos(_:))); g.numberOfTapsRequired = 2; s.addGestureRecognizer(g); return s
    }
    func updateUIView(_ s: S, context: Context) {
        let c = context.coordinator; guard c.url != url || c.vez != vez else { return }; let primera = c.url == nil; c.url = url; c.vez = vez
        let u = url, n = vez
        Task.detached(priority: .userInitiated) {
            guard let i = UIImage(contentsOfFile: u.path)?.preparingForDisplay() else { return }
            await MainActor.run {
                guard c.url == u, c.vez == n else { return }
                if primera || c.im.image == nil { c.im.image = i; c.im.frame = CGRect(origin: .zero, size: i.size); s.contentSize = i.size; s.alCambiar = { [weak s] in s.map { Self.ajusta($0, c) } }; Self.ajusta(s, c) }
                else { c.im.contentMode = .scaleToFill; c.im.image = i }        // la digital, encajada en el mismo sitio
            }
        }
    }
    @MainActor static func ajusta(_ s: UIScrollView, _ c: C) {
        guard let t = c.im.image?.size, s.bounds.width > 0 else { return }
        s.zoomScale = 1; let b = c.im.bounds.size == .zero ? t : c.im.bounds.size, z = min(s.bounds.width / b.width, s.bounds.height / b.height)
        s.minimumZoomScale = z; s.maximumZoomScale = max(1, z * 2); s.zoomScale = z; c.scrollViewDidZoom(s)
    }
}
