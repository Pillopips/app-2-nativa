import Photos
import PhotosUI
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
    @State private var elegidas: [PhotosPickerItem] = []
    @State private var trayendo = false
    @State private var sueltas: Sueltas?

    var body: some View {
        NavigationStack(path: $ruta) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline) { Text("Carretes").font(.titulo(40)); Spacer(); Button { opciones = true } label: { Image(systemName: "gearshape").font(.system(size: 18, weight: .semibold)).frame(width: 44, height: 44) }.accessibilityLabel("Opciones"); Button(action: volver) { Label("Cámara", systemImage: "camera").font(.system(size: 16, weight: .semibold)).frame(minHeight: 44) } }.padding(.top, 8)
                    Text("Carrete \(Version.corta) (\(Version.numero))").font(.system(size: 14)).foregroundStyle(Color.tenue).padding(.bottom, 14)
                    if let r = alm.puesto { puesto(r) } else { Button("Poner un carrete") { nuevo = true }.buttonStyle(BotonLleno()).padding(.bottom, 8) }
                    yaHecha
                    lista("Gastados", alm.rollos.filter { $0.cerrado && $0.suelto != true })
                    lista("Fotos sueltas", alm.rollos.filter { $0.suelto == true })
                }.padding(.horizontal, 20).padding(.bottom, 40)
            }
            .background(Color.mesa.ignoresSafeArea()).foregroundStyle(Color.tinta).tint(.tinta)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { PantallaRollo(id: $0, ruta: $ruta) }
        }
        .preferredColorScheme(.light)
        .sheet(isPresented: $nuevo) { PantallaNuevo { nuevo = false; volver() } }
        .sheet(isPresented: $opciones) { PantallaOpciones() }
        .fullScreenCover(item: $sueltas) { s in PantallaSuelta(fotos: s.fotos) { id in sueltas = nil; if let id { ruta = [id] } } }
        .onChange(of: elegidas) { _, e in guard !e.isEmpty else { return }; elegidas = []; trayendo = true; Task { let v = await Suelta.trae(e); trayendo = false; if !v.isEmpty { sueltas = Sueltas(fotos: v) } } }
        #if targetEnvironment(simulator)
        .task { if Prueba.env["PRUEBA_MODO"] == "opciones" { try? await Task.sleep(for: .seconds(1)); opciones = true }; if Prueba.env["PRUEBA_MODO"] == "suelta" { let v = Prueba.fotos.prefix(2).compactMap { (try? Data(contentsOf: $0)).flatMap(Suelta.guarda) }; if !v.isEmpty { sueltas = Sueltas(fotos: v) } } }
        #endif
        .confirmationDialog("¿Rebobinar antes de acabarlo?", isPresented: Binding(get: { rebobinar != nil }, set: { if !$0 { rebobinar = nil } }), titleVisibility: .visible, presenting: rebobinar) { r in
            Button(r.fotos.isEmpty ? "Quitar el carrete" : "Rebobinar y revelar \(r.fotos.count)") { let v = r.fotos.isEmpty; alm.rebobina(r.id); if !v { ruta = [r.id] } }
        } message: { r in Text(r.fotos.isEmpty ? "No has hecho ninguna foto con él." : "Las \(r.quedan) que quedan se pierden, como en un carrete de verdad.") }
    }

    @ViewBuilder private func lista(_ t: String, _ rs: [Rollo]) -> some View {
        if !rs.isEmpty { Text(t).font(.titulo(22)).padding(.top, 30).padding(.bottom, 2) }
        ForEach(rs) { r in NavigationLink(value: r.id) { fila(r) }.buttonStyle(.plain); Divider().overlay(Color.raya) }
    }
    private var yaHecha: some View {
        PhotosPicker(selection: $elegidas, maxSelectionCount: 36, selectionBehavior: .ordered, matching: .images, preferredItemEncoding: .current) {
            HStack(spacing: 14) {
                Image(systemName: "photo.on.rectangle").font(.system(size: 20, weight: .semibold)).frame(width: 30)
                VStack(alignment: .leading, spacing: 1) { Text("Revelar una foto ya hecha").font(.system(size: 17, weight: .semibold)); Text("No gasta carrete").font(.system(size: 15)).foregroundStyle(Color.tenue) }
                Spacer(minLength: 0)
                if trayendo { ProgressView() } else { Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tenue) }
            }.padding(.vertical, 12).padding(.horizontal, 16).background(.white, in: RoundedRectangle(cornerRadius: 14)).contentShape(Rectangle())
        }.buttonStyle(.plain).disabled(trayendo).padding(.top, 12)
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
    @AppStorage("visor") private var visor = false
    @AppStorage("completo") private var completo = false
    @AppStorage("soloPapel") private var soloPapel = false
    @AppStorage("album") private var album = Album.uno
    @State private var afinado = Afinado.fotos
    @State private var sinAcceso = Albumes.sinAcceso
    @Environment(\.openURL) private var abreURL

    var body: some View {
        VStack(spacing: 0) {
            HStack { Text("Opciones").font(.titulo(28)); Spacer(); Button { cierra() } label: { Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).frame(width: 44, height: 44) }.accessibilityLabel("Cerrar") }.padding(.leading, 20).padding(.trailing, 8).padding(.top, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Visor").font(.titulo(22)).padding(.top, 10).padding(.bottom, 6)
                    VStack(spacing: 0) {
                        interruptor("Ver el carrete en el visor", "Encuadras ya con los colores del carrete que lleves puesto. Apagado, no los ves hasta disparar.", $visor)
                        if visor, afinado > 0 {
                            Divider().padding(.leading, 14)
                            HStack { Text(afinado == 1 ? "Afinado con 1 foto de este iPhone" : "Afinado con \(afinado) fotos de este iPhone").font(.system(size: 15)).foregroundStyle(Color.tenue); Spacer(); Button("Borrar") { Afinado.deCero(); afinado = 0 }.font(.system(size: 15, weight: .semibold)).frame(minHeight: 44) }.padding(.horizontal, 14)
                        }
                    }.background(.white, in: RoundedRectangle(cornerRadius: 12))
                    if visor { nota("Se va afinando solo: compara lo que enseña el visor con cada foto en RAW que haces. Eso se queda en este iPhone.") }
                    Text("Carrete terminado").font(.titulo(22)).padding(.top, 26).padding(.bottom, 6)
                    VStack(spacing: 0) {
                        fila(!completo, "Solo las copias", "Las fotos en dos columnas.") { completo = false }
                        Divider().padding(.leading, 50)
                        fila(completo, "Completo", "Copias, negativos y hoja de contactos.") { completo = true }
                    }.background(.white, in: RoundedRectangle(cornerRadius: 12))
                    Text("Álbum en Fotos").font(.titulo(22)).padding(.top, 26).padding(.bottom, 6)
                    VStack(spacing: 0) {
                        fila(album == .uno, "Uno para todo", "Las copias van al álbum «Carrete».") { album = .uno }
                        Divider().padding(.leading, 50)
                        fila(album == .rollo, "Uno por carrete", "Cada carrete en su álbum, dentro de la carpeta «Carrete».") { album = .rollo }
                        Divider().padding(.leading, 50)
                        fila(album == .no, "Sin álbum", "Solo en la galería, con las demás fotos.") { album = .no }
                    }.background(.white, in: RoundedRectangle(cornerRadius: 12))
                    if sinAcceso, album != .no {
                        nota("Ahora mismo se guardan sin álbum: para usarlo, iOS pide acceso completo a Fotos.")
                        Button("Abrir Ajustes") { if let u = URL(string: UIApplication.openSettingsURLString) { abreURL(u) } }.font(.system(size: 16, weight: .semibold)).frame(minHeight: 44)
                    } else if album != .no { nota("Lo que ya guardaste antes no se mueve. Las originales van a la galería, sin álbum.") }
                    Text("Fotos con papel").font(.titulo(22)).padding(.top, 26).padding(.bottom, 6)
                    VStack(spacing: 0) {
                        fila(!soloPapel, "Guardar las dos", "A Fotos van la del papel y la de sin papel.") { soloPapel = false }
                        Divider().padding(.leading, 50)
                        fila(soloPapel, "Solo la del papel", "La de sin papel se queda en Carrete.") { soloPapel = true }
                    }.background(.white, in: RoundedRectangle(cornerRadius: 12))
                    Text("Guardar también la original").font(.titulo(22)).padding(.top, 26).padding(.bottom, 6)
                    VStack(spacing: 0) {
                        fila(original == .foto, "Foto normal", "La del iPhone, sin película y a todo su tamaño.") { original = .foto }
                        Divider().padding(.leading, 50)
                        fila(original == .raw, "RAW", "Para retocarla después. Ocupa entre 25 y 75 MB por foto.") { original = .raw }
                        Divider().padding(.leading, 50)
                        fila(original == .no, "No guardarla", "Solo la copia revelada.") { original = .no }
                    }.background(.white, in: RoundedRectangle(cornerRadius: 12))
                    nota("Va a Fotos a la vez que la copia, solo con las fotos hechas desde Carrete.")
                    if Objetivo.tieneX3 {
                        Text("Zoom").font(.titulo(22)).padding(.top, 26).padding(.bottom, 6)
                        interruptor("Usar el x3 del iPhone", "El zoom llega a 105 mm, y a 135 en la réflex. Apagado, llega a 70 con la cámara principal.", $x3).background(.white, in: RoundedRectangle(cornerRadius: 12))
                    }
                    creditos
                    Text("Carrete \(Version.corta) (\(Version.numero))").font(.system(size: 15)).foregroundStyle(Color.tenue).frame(maxWidth: .infinity).padding(.top, 30)
                }.padding(.horizontal, 20).padding(.bottom, 24)
            }
        }
        .background(Color.mesa.ignoresSafeArea()).foregroundStyle(Color.tinta).tint(.tinta).preferredColorScheme(.light)
    }
    private func nota(_ t: String) -> some View { Text(t).font(.system(size: 15)).foregroundStyle(Color.tenue).fixedSize(horizontal: false, vertical: true).padding(.top, 8) }
    private func interruptor(_ t: String, _ d: String, _ v: Binding<Bool>) -> some View {
        Toggle(isOn: v) { VStack(alignment: .leading, spacing: 1) { Text(t).font(.system(size: 17, weight: .semibold)); Text(d).font(.system(size: 15)).foregroundStyle(Color.tenue).fixedSize(horizontal: false, vertical: true) } }
            .tint(Color.negativo).padding(.vertical, 12).padding(.horizontal, 14).accessibilityIdentifier(t)
    }
    private func fila(_ si: Bool, _ t: String, _ d: String, _ elige: @escaping () -> Void) -> some View {
        Button(action: elige) {
            HStack(spacing: 14) {
                Image(systemName: si ? "largecircle.fill.circle" : "circle").font(.system(size: 22)).foregroundStyle(si ? Color.negativo : Color.tenue)
                VStack(alignment: .leading, spacing: 1) { Text(t).font(.system(size: 17, weight: .semibold)); Text(d).font(.system(size: 15)).foregroundStyle(Color.tenue).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true) }
                Spacer(minLength: 0)
            }.padding(.vertical, 10).padding(.horizontal, 14).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(si ? .isSelected : [])
    }
    // los datos de películas y papeles son de otros y su licencia pide decirlo
    private var creditos: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Créditos").font(.titulo(22)).padding(.top, 26)
            Text("Las películas y los papeles se simulan con datos medidos por otras personas, combinados y adaptados para Carrete:")
            Text("Papeles de color: [spektrafilm](https://github.com/andreavolpato/spektrafilm), de Andrea Volpato.")
            Text("Papel Ilford, Ektachrome P1600 y ScotchChrome: [Analog Medium Creator](https://github.com/alchemy-color/analog-medium-creator), de Paulo Cunha Martins, Alchemy Color.")
            Text("Películas: [Fotufilm](https://fotufilm.com), de MUAStudio Inc.")
            Text("Los tres, con licencia [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/deed.es); las tablas de Carrete hechas con ellos se comparten con la misma.")
            Text("Distancias: Depth Anything V2 Small, versión de Apple (Apache 2.0).")
            Text("Las marcas son de sus dueños. Carrete no tiene relación con ellos.")
        }.font(.system(size: 15)).foregroundStyle(Color.tenue).tint(Color.negativo).fixedSize(horizontal: false, vertical: true)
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
        .onAppear { if !Pelicula.todas.contains(where: { $0.id == peli }) { peli = "gold200" }; sitio = peli }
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
    @State private var vista = Vista.copias
    @State private var otro: Sueltas?
    @AppStorage("completo") private var completo = false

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
                            if r.listo, !sinOriginal(r).isEmpty { Button("Guardar las originales en Fotos", systemImage: "square.and.arrow.down") { let v = sinOriginal(r); guardando = true; Task { aviso = await Guardar.originales(r, v, Opciones.original == .raw ? .raw : .foto); guardando = false } }.disabled(guardando) }
                        } label: { Image(systemName: "ellipsis").font(.system(size: 18, weight: .semibold)).frame(width: 44, height: 44) }.accessibilityLabel("Más opciones")
                    }
                    Text(r.peli.nombre).font(.titulo(34))
                    Text("\(r.cam.nombre). \(r.fotos.count) \(r.fotos.count == 1 ? "foto" : "fotos"), \(r.fecha.dia)").font(.system(size: 16)).foregroundStyle(Color.tenue).padding(.bottom, 16)
                    if !r.listo { revelando(r) } else if completo, r.suelto != true { terminado(r) } else { copias(r) }
                }.padding(.horizontal, 20).padding(.bottom, 40)
            }
            .background(Color.mesa.ignoresSafeArea()).foregroundStyle(Color.tinta).toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $ver) { f in PantallaFoto(rollo: id, foto: f.id, cierra: { ver = nil }, otro: r.suelto == true && !r.fotos.filter({ alm.hayOriginal(id, $0.id) }).isEmpty ? { ver = nil; pruebaOtro(r) } : nil) }
            .fullScreenCover(item: $otro) { s in PantallaSuelta(fotos: s.fotos) { n in otro = nil; if let n { ruta = [n] } } }
            #if targetEnvironment(simulator)
            .onAppear { if let v = Prueba.env["PRUEBA_VISTA"].flatMap(Vista.init(rawValue:)) { vista = v } }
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

    /// Las que tienen original y aún no la han mandado a Fotos.
    private func sinOriginal(_ r: Rollo) -> [Foto] { r.fotos.filter { $0.revelada && $0.propia && $0.originalEnFotos != true && alm.hayOriginal(id, $0.id) } }
    /// Con la pantalla de la foto aún cerrándose no se puede abrir otra.
    private func pruebaOtro(_ r: Rollo) { DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { let v = Suelta.de(r); if !v.isEmpty { otro = Sueltas(fotos: v) } } }

    private func terminado(_ r: Rollo) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            let hay: [(Vista, String)] = r.peli.diapositiva ? [(.copias, "Copias"), (.tiras, "Diapositivas")] : [(.copias, "Copias"), (.tiras, "Negativos"), (.hoja, "Hoja")]
            HStack(spacing: 3) { ForEach(hay, id: \.0) { v, t in
                Button { vista = v } label: { Text(t).font(.system(size: 16, weight: .semibold)).foregroundStyle(vista == v ? .white : Color.tinta).frame(maxWidth: .infinity, minHeight: 44).background(vista == v ? Color.tinta : .clear, in: RoundedRectangle(cornerRadius: 8)).contentShape(Rectangle()) }.buttonStyle(.plain).accessibilityAddTraits(vista == v ? .isSelected : [])
            } }.padding(3).background(Color.hex(0xDCDCD9), in: RoundedRectangle(cornerRadius: 10))
            switch vista {
            case .copias: copias(r)
            case .tiras: Tiras(r: r) { ver = $0 }.padding(.horizontal, -20)        // de borde a borde
            case .hoja: if r.peli.diapositiva { copias(r) } else { Hoja(r: r) }
            }
        }
    }
    private func copias(_ r: Rollo) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            let faltan = r.fotos.filter { $0.revelada && !$0.guardada }
            if faltan.isEmpty { Label("Todas guardadas en Fotos", systemImage: "checkmark").font(.system(size: 16, weight: .semibold)) }
            else { Button(guardando ? "Guardando…" : faltan.count == 1 ? "Guardar en Fotos" : "Guardar las \(faltan.count) en Fotos") { guardando = true; Task { aviso = await Guardar.en(r, faltan); guardando = false } }.buttonStyle(BotonLleno()).disabled(guardando) }
            if r.suelto == true, r.fotos.contains(where: { alm.hayOriginal(id, $0.id) }) { Button("Probar otro carrete") { let v = Suelta.de(r); if !v.isEmpty { otro = Sueltas(fotos: v) } }.buttonStyle(BotonRaya()) }
            HStack(alignment: .top, spacing: 12) { ForEach(0..<2, id: \.self) { c in VStack(spacing: 12) { ForEach(columna(r, c)) { f in
                Button { if f.revelada { ver = f } } label: {
                    Group { if f.revelada { Copia(url: Almacen.visible(r.id, f), lado: 900, marca: f.vez ?? 0, llena: true) } else { Color.hex(0x3A1B0D).overlay { Text("Velada").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white) } } }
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
    static let sinPermiso = "Carrete no puede guardar en Fotos. Dale permiso en Ajustes, Carrete, Fotos."
    /// Para meterlas en un álbum hace falta acceso completo. Si no lo da, se guardan igual, sin álbum.
    static func permiso(album: Bool) async -> Bool {
        if album { let p = await PHPhotoLibrary.requestAuthorization(for: .readWrite); if p == .authorized || p == .limited { return true } }
        let p = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        return p == .authorized || p == .limited
    }
    /// De una en una: si se pide dos veces lo mismo (dos toques, o desde la foto y desde el carrete), la segunda espera y ve que ya está.
    @MainActor private static var antes: Task<String?, Never>?
    @MainActor private static func enFila(_ f: @escaping () async -> String?) async -> String? { let a = antes, t = Task { () -> String? in _ = await a?.value; return await f() }; antes = t; return await t.value }
    @MainActor static func en(_ r: Rollo, _ fs: [Foto]) async -> String? { await enFila { await todas(r, fs) } }
    @MainActor static func hoja(_ u: URL, _ r: Rollo) async -> String? { await enFila { await laHoja(u, r) } }
    private static func todas(_ r: Rollo, _ fs: [Foto]) async -> String? {
        guard await permiso(album: Opciones.album != .no) else { return sinPermiso }
        let album = await Albumes.para(r)
        var bien = 0, sinOriginal = 0
        for pedida in fs {
            guard let f = await Almacen.shared.rollo(r.id)?.fotos.first(where: { $0.id == pedida.id }) else { continue }      // como está ahora, no como estaba al pedirla
            let n = nombre(r, f)
            // la original primero: si se enseñan por orden de llegada, la copia queda la última
            if Opciones.original != .no, f.propia, f.originalEnFotos != true, await Almacen.shared.hayOriginal(r.id, f.id) {
                if await original(r, f, n, Opciones.original) { await Almacen.shared.cambia(r.id, f.id) { $0.originalEnFotos = true } } else { sinOriginal += 1 }
            }
            var ok = true
            if !f.enFotos, f.papel == nil || !Opciones.soloPapel { ok = await mete(Almacen.archivo(r.id, f.id, "jpg"), n + ".jpg", f.fecha, album); if ok { await Almacen.shared.cambia(r.id, f.id) { $0.enFotos = true } } }
            if ok, let p = f.papel, f.papelEnFotos != p { // la del papel, después: queda la última
                ok = await CuartoOscuro.hazlo { CuartoOscuro.papel(r, f, p) }
                if ok { ok = await mete(Almacen.archivo(r.id, f.id, p + ".jpg"), "\(n) \(Papel.de(p)?.nombre ?? p).jpg", f.fecha, album) }
                if ok { await Almacen.shared.cambia(r.id, f.id) { $0.papelEnFotos = p } }
            }
            if ok { bien += 1 }
        }
        if bien < fs.count { return "Se han guardado \(bien) de \(fs.count). Mira si queda sitio en el iPhone y vuelve a intentarlo." }
        return sinOriginal == 0 ? nil : sinOriginal == 1 ? "La copia está guardada, pero la original no se ha podido guardar." : "Las copias están guardadas, pero \(sinOriginal) originales no se han podido guardar."
    }
    /// Solo las originales, cuando se piden a mano.
    static func originales(_ r: Rollo, _ fs: [Foto], _ que: Original) async -> String? {
        guard await permiso(album: false) else { return sinPermiso }
        var bien = 0
        for f in fs { if await original(r, f, nombre(r, f), que) { bien += 1; await Almacen.shared.cambia(r.id, f.id) { $0.originalEnFotos = true } } }
        if bien < fs.count { return fs.count == 1 ? "No se ha podido guardar la original. Mira si queda sitio en el iPhone." : "Se han guardado \(bien) de \(fs.count) originales. Mira si queda sitio en el iPhone y vuelve a intentarlo." }
        return fs.count == 1 ? "La original está en Fotos." : "Las \(fs.count) originales están en Fotos."
    }
    private static func laHoja(_ u: URL, _ r: Rollo) async -> String? {
        guard await permiso(album: Opciones.album != .no) else { return sinPermiso }
        return await mete(u, "Carrete \(r.peli.corto) hoja.jpg", Date(), await Albumes.para(r)) ? "La hoja está en Fotos." : "No se ha podido guardar. Mira si queda sitio en el iPhone."
    }
    private static func nombre(_ r: Rollo, _ f: Foto) -> String { "Carrete \(r.peli.corto) \((r.fotos.firstIndex { $0.id == f.id } ?? 0) + 1)" }
    private static func mete(_ u: URL, _ nombre: String, _ fecha: Date, _ album: PHAssetCollection? = nil) async -> Bool {
        do {
            try await PHPhotoLibrary.shared().performChanges {
                let q = PHAssetCreationRequest.forAsset(); let o = PHAssetResourceCreationOptions(); o.originalFilename = nombre; q.addResource(with: .photo, fileURL: u, options: o); q.creationDate = fecha
                if let album, let p = q.placeholderForCreatedAsset { PHAssetCollectionChangeRequest(for: album)?.addAssets([p] as NSArray) }
            }
            return true
        } catch {
            print("NO SE GUARDA", nombre, error.localizedDescription)
            return album == nil ? false : await mete(u, nombre, fecha)         // que un álbum que falla no deje la foto sin guardar
        }
    }
    /// La foto que hizo el iPhone: revelada por él, o el RAW tal cual.
    private static func original(_ r: Rollo, _ f: Foto, _ nombre: String, _ que: Original) async -> Bool {
        let u = Almacen.archivo(r.id, f.id, "orig"), cruda = que == .raw && f.raw, t = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + (cruda ? ".dng" : ".jpg"))
        defer { try? FileManager.default.removeItem(at: t) }
        let lista = await Task.detached(priority: .userInitiated) { autoreleasepool { cruda ? (try? FileManager.default.copyItem(at: u, to: t)) != nil : Luz.original(u, f, a: t) } }.value
        return lista ? await mete(t, nombre + (cruda ? " original.dng" : " original.jpg"), f.fecha) : false
    }
}

// MARK: - El álbum de Carrete en Fotos

/// iOS solo deja crear álbumes con acceso completo a Fotos. Carrete no mira las demás fotos: busca su álbum, y si no está, lo hace.
enum Albumes {
    static var sinAcceso: Bool { [.denied, .restricted, .limited].contains(PHPhotoLibrary.authorizationStatus(for: .readWrite)) }
    private static let clave = "albumes"
    private final class Apunte { var id: String? }
    private static var sitios: [String: String] { get { UserDefaults.standard.dictionary(forKey: clave) as? [String: String] ?? [:] } set { UserDefaults.standard.set(newValue, forKey: clave) } }

    static func para(_ r: Rollo) async -> PHAssetCollection? {
        guard Opciones.album != .no, PHPhotoLibrary.authorizationStatus(for: .readWrite) == .authorized else { return nil }
        if Opciones.album == .uno { return await album("uno", "Carrete", dentro: nil) }
        let c = await carpeta()
        return r.suelto == true ? await album("sueltas", "Fotos sueltas", dentro: c) : await album(r.id.uuidString, "\(r.peli.nombre), \(r.fecha.dia)", dentro: c, unico: false)
    }
    /// `unico`: si no se sabe cuál es (la app se instaló de nuevo), vale uno que ya se llame igual.
    private static func album(_ k: String, _ titulo: String, dentro: PHCollectionList?, unico: Bool = true) async -> PHAssetCollection? {
        if let i = sitios[k], let a = PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [i], options: nil).firstObject { return a }
        if unico { let o = PHFetchOptions(); o.predicate = NSPredicate(format: "title = %@", titulo); if let a = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .albumRegular, options: o).firstObject { sitios[k] = a.localIdentifier; return a } }
        let i = Apunte()
        do {
            try await PHPhotoLibrary.shared().performChanges {
                let q = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: titulo), p = q.placeholderForCreatedAssetCollection; i.id = p.localIdentifier
                if let dentro { PHCollectionListChangeRequest(for: dentro)?.addChildCollections([p] as NSArray) }
            }
        } catch { print("SIN ÁLBUM", titulo, error.localizedDescription); return nil }
        guard let i = i.id else { return nil }
        sitios[k] = i; return PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [i], options: nil).firstObject
    }
    private static func carpeta() async -> PHCollectionList? {
        if let i = sitios["carpeta"], let c = PHCollectionList.fetchCollectionLists(withLocalIdentifiers: [i], options: nil).firstObject { return c }
        let o = PHFetchOptions(); o.predicate = NSPredicate(format: "title = %@", "Carrete")
        if let c = PHCollectionList.fetchCollectionLists(with: .folder, subtype: .regularFolder, options: o).firstObject { sitios["carpeta"] = c.localIdentifier; return c }
        let i = Apunte()
        do { try await PHPhotoLibrary.shared().performChanges { i.id = PHCollectionListChangeRequest.creationRequestForCollectionList(withTitle: "Carrete").placeholderForCreatedCollectionList.localIdentifier } } catch { print("SIN CARPETA", error.localizedDescription); return nil }
        guard let i = i.id else { return nil }
        sitios["carpeta"] = i; return PHCollectionList.fetchCollectionLists(withLocalIdentifiers: [i], options: nil).firstObject
    }
}
