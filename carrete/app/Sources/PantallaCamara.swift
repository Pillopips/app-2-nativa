import AVFoundation
import PhotosUI
import SwiftUI

struct PantallaCamara: View {
    @ObservedObject var alm = Almacen.shared
    @ObservedObject var lab = Laboratorio.shared
    @StateObject private var ojo = Objetivo()
    @StateObject private var post = Postura()
    @Environment(\.scenePhase) private var fase
    var visible: Bool
    var irACarretes: () -> Void
    var ponerCarrete: () -> Void
    @State private var flash = false
    @State private var comp = 0.0
    @State private var foco: CGPoint?
    @State private var focal = 24.0
    @State private var redondo = false           // el 0,5 en círculo, de ojo de pez
    @AppStorage("x3") private var conX3 = false
    @AppStorage("visor") private var conCarrete = false      // ver el carrete antes de disparar
    @State private var pinza: Double?            // focal al empezar a mover el zoom
    @GestureState private var pellizco = false
    @GestureState private var arrastre = false
    @State private var tapado = false
    @State private var prueba: (UUID, UUID)?     // a toda pantalla, solo si se pide
    @State private var asoma: (UUID, UUID)?      // la última, en pequeño: no tapa ni frena
    @State private var guardado: Date?           // un toque dado un instante antes de que cupiera otra foto
    @State private var ultimoDisparo = Date.distantPast
    @State private var elegidas: [PhotosPickerItem] = []
    @State private var acabado: UUID?

    private var r: Rollo? { alm.puesto }
    private var tele: Double? { conX3 ? ojo.mmTele : nil }
    private var enUltra: Bool { r?.cam.zoom == true && ojo.hayUltra && focal < 23 }
    private var quedan: Int { max(0, (r?.quedan ?? 0) - ojo.enMarcha) }       // se descuentan al disparar, no al llegar

    // en tres trozos porque, junto, el compilador no puede con él
    private var tapa: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                arriba
                GeometryReader { g in
                    let w = min(g.size.width - 24, g.size.height / 1.5)
                    visor(CGSize(width: w, height: w * 1.5)).position(x: g.size.width / 2, y: g.size.height / 2)
                }
                exposicion.padding(.top, 10)
            }
            // se pellizca en cualquier sitio menos sobre el disparador, para no hacer una foto sin querer
            .contentShape(Rectangle()).accessibilityElement(children: .contain).accessibilityIdentifier("zona")
            .simultaneousGesture(MagnifyGesture(minimumScaleDelta: 0).updating($pellizco) { _, s, _ in s = true }.onChanged { varia($0.magnification) })
            abajo
        }
        .background(Color.cuerpo.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
    private var mandos: some View {
        tapa
        .onAppear { focal = r?.cam.focal ?? 24; arranca(); post.empieza() }
        #if targetEnvironment(simulator)
        .task { if let x = Prueba.env["PRUEBA_FOCAL"].flatMap(Double.init) { try? await Task.sleep(for: .seconds(4)); focal = x; redondo = Prueba.env["PRUEBA_REDONDO"] == "1" } }
        #endif
        .onChange(of: focal) { _, f in foco = nil; if f != 13 { redondo = false }; ojo.pon(focal: f, moviendo: pellizco || arrastre) }
        .onChange(of: pellizco || arrastre) { _, m in if !m { pinza = nil; ojo.pon(focal: focal) } }
        .onChange(of: conX3) { _, _ in if let c = r?.cam { focal = min(focal, c.tope(tele: tele)); ojo.pon(focal: focal) } }
        .onChange(of: ojo.hayUltra) { _, h in if !h, r?.cam.zoom == true { focal = max(focal, 24) } }
        .onChange(of: foco) { _, p in if p == nil { ojo.sueltaFoco() } }
    }
    var body: some View {
        mandos
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("AVCaptureDeviceSubjectAreaDidChangeNotification"))) { _ in foco = nil }
        .onChange(of: visible) { _, v in if v { arranca() } else { ojo.para() } }
        .onChange(of: fase) { _, f in if f == .active, visible { arranca() } else if f == .background { ojo.para() } }
        .onChange(of: r?.id) { _, _ in flash = r?.camara == "desechable"; comp = 0; redondo = false; focal = r?.cam.focal ?? 24; if visible { arranca() } }
        .onChange(of: lab.ultima?.foto) { _, _ in
            guard let u = lab.ultima, let q = r ?? alm.rollo(u.rollo), u.rollo == q.id, visible else { return }
            withAnimation(.easeOut(duration: 0.2)) { asoma = (u.rollo, u.foto) }
            let esta = u.foto
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) { if asoma?.1 == esta { withAnimation { asoma = nil } } }
        }
        .onChange(of: ojo.lista) { _, l in if l, let g = guardado { guardado = nil; if Date().timeIntervalSince(g) < 0.7 { dispara() } } }
        .onChange(of: elegidas) { _, e in guard !e.isEmpty else { return }; elegidas = []; Task { await trae(e) } }
        .alert("No ha salido la foto", isPresented: Binding(get: { ojo.fallo != nil }, set: { if !$0 { ojo.fallo = nil } })) { Button("Vale") {} } message: { Text("No se ha gastado ningún fotograma. " + (ojo.fallo ?? "")) }
        .alert("Se acabó el carrete", isPresented: Binding(get: { acabado != nil }, set: { if !$0 { acabado = nil } })) {
            Button("Revelar ahora") { if let a = acabado { alm.rebobina(a); irACarretes() } }
            Button("Luego", role: .cancel) {}
        } message: { Text("Tarda más o menos un minuto por foto. Deja la app abierta mientras revela; si sales, sigue por donde iba al volver.") }
    }

    private func arranca() { guard visible, r != nil else { return }; ojo.arranca(focal: focal) }

    // MARK: arriba
    private var arriba: some View {
        HStack {
            if let r, r.cam.flash {
                Button { flash.toggle() } label: { Image(systemName: flash ? "bolt.fill" : "bolt.slash").font(.system(size: 19)).frame(width: 48, height: 48) }
                    .foregroundStyle(flash ? Color.hex(0xF2B45A) : .white).accessibilityLabel(flash ? "Quitar el flash" : "Poner el flash")
            } else { Color.clear.frame(width: 48, height: 48) }
            Spacer()
            if let r { VStack(spacing: 1) { Text(r.peli.nombre).font(.titulo(18)); Text("\(r.cam.nombre), \(Int(focal.rounded())) mm").font(.system(size: 13)).foregroundStyle(.white.opacity(0.65)) } }
            Spacer()
            if r != nil {
                PhotosPicker(selection: $elegidas, maxSelectionCount: max(1, r?.quedan ?? 1), selectionBehavior: .ordered, matching: .images, preferredItemEncoding: .current) { Image(systemName: "photo.badge.plus").font(.system(size: 19)).frame(width: 48, height: 48) }
                    .foregroundStyle(.white).accessibilityLabel("Gastar fotogramas con fotos que ya tienes")
            } else { Color.clear.frame(width: 48, height: 48) }
        }.padding(.horizontal, 6).frame(height: 54).foregroundStyle(.white)
    }

    // MARK: visor
    @ViewBuilder private func visor(_ t: CGSize) -> some View {
        Color.black.overlay { ZStack {
            if let r {
                #if targetEnvironment(simulator)
                if let u = Prueba.visor { Copia(url: u, lado: 1600, marca: 0).frame(width: t.width, height: t.height).scaleEffect(max(1, focal / 24)).allowsHitTesting(false) }
                #endif
                let k = min(1, ojo.base / focal), s = 1.125 * t.width / k
                Color.clear.frame(width: t.width, height: t.height).overlay { Previa(sesion: ojo.sesion, boton: dispara).frame(width: s, height: s * 4 / 3) }.allowsHitTesting(false)
                    .opacity(ojo.sinCamara ? 0 : 1)
                if conCarrete { conElCarrete(r, t, k) }
                if redondo { circulo(t) } else { marcas(t) }
                if let foco { RoundedRectangle(cornerRadius: 2).stroke(.white, lineWidth: 1.5).frame(width: 62, height: 62).position(foco) }
                if ojo.denegado { Text("Carrete no puede usar la cámara. Dale permiso en Ajustes, Carrete, Cámara.").font(.system(size: 16)).multilineTextAlignment(.center).padding(28) }
                objetivos(r).frame(maxHeight: .infinity, alignment: .bottom).padding(.bottom, 8)
                if let a = asoma, prueba == nil { asomada(a) }
                if let p = prueba { laPrueba(p) }
                if tapado { Color.black }
                Color.black.opacity(ojo.cambiando ? 1 : 0).animation(.easeOut(duration: 0.12), value: ojo.cambiando).allowsHitTesting(false)
            } else { vacio }
        }.frame(width: t.width, height: t.height) }
        .foregroundStyle(.white)
        .frame(width: t.width, height: t.height).clipShape(RoundedRectangle(cornerRadius: 6)).contentShape(Rectangle())
        .onTapGesture { p in toca(p, t) }
    }
    private func conElCarrete(_ r: Rollo, _ t: CGSize, _ parte: Double) -> some View {
        let a = Vivo.Ajuste(pelicula: r.pelicula, camara: r.camara, focal: focal, comp: r.cam.enfoca ? comp : 0, angulo: post.angulo, parte: parte, redondo: redondo)
        return VisorConCarrete(vivo: ojo.vivo, ajuste: a).frame(width: t.width, height: t.height).allowsHitTesting(false)
    }
    /// Zoom a cualquier milímetro, pellizcando o arrastrando por los botones. Da la misma foto que tocar el número.
    private func varia(_ veces: Double) {
        guard let c = r?.cam, c.zoom else { return }
        let paradas = c.paradas(ultra: ojo.hayUltra, tele: tele), menor = paradas[0], mayor = c.tope(tele: tele)
        let desde = pinza ?? focal, x = min(max(desde * veces, menor), mayor)
        if pinza == nil { pinza = desde }
        if paradas.contains(where: { (focal - $0) * (x - $0) < 0 }) { UISelectionFeedbackGenerator().selectionChanged() }      // un toquecito al pasar por cada marca
        focal = x
        #if targetEnvironment(simulator)
        Prueba.apunta("dedos x\(String(format: "%.2f", veces)) desde \(Int(desde)) = \(Int(x)) mm")
        #endif
    }
    /// Los números del zoom: los aumentos, como en la cámara del iPhone, y debajo los milímetros.
    @ViewBuilder private func objetivos(_ r: Rollo) -> some View {
        if r.cam.zoom {
            let f = r.cam.paradas(ultra: ojo.hayUltra, tele: tele), puesto = f.last { $0 <= focal + 0.5 } ?? f[0]
            VStack(spacing: 8) {
                if enUltra {
                    Button { if !redondo { focal = 13 }; redondo.toggle(); foco = nil; UISelectionFeedbackGenerator().selectionChanged() } label: {
                        Label("Redondo", systemImage: redondo ? "circle.inset.filled" : "circle").font(.system(size: 14, weight: .semibold)).foregroundStyle(redondo ? Color.hex(0xF2B45A) : .white)
                            .padding(.horizontal, 14).frame(height: 36).background(.black.opacity(0.6), in: Capsule()).padding(.vertical, 4).contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityAddTraits(redondo ? .isSelected : []).transition(.opacity)
                }
                HStack(spacing: 4) { ForEach(f, id: \.self) { x in
                    let si = x == puesto, mm = si ? focal : x
                    Button { withAnimation(.easeInOut(duration: 0.35)) { focal = x } } label: {
                        VStack(spacing: -1) {
                            Text(Self.aumentos(mm) + "×").font(.system(size: si ? 16 : 14, weight: .semibold)).monospacedDigit()
                            Text("\(Int(mm.rounded())) mm").font(.system(size: 11, weight: .medium)).monospacedDigit().opacity(0.85)
                        }
                        .foregroundStyle(si ? Color.hex(0xF2B45A) : .white).frame(width: 54, height: 54)
                        .background { Circle().fill(.black.opacity(0.6)).padding(si ? 0 : 3) }.contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityLabel("Zoom a \(Int(x)) milímetros").accessibilityAddTraits(si ? .isSelected : [])
                } }
                .highPriorityGesture(DragGesture(minimumDistance: 8).updating($arrastre) { _, s, _ in s = true }.onChanged { v in varia(exp(v.translation.width / 230 * log(r.cam.tope(tele: tele) / f[0]))) })
            }.animation(.easeOut(duration: 0.2), value: enUltra)
        }
    }
    /// 24 mm es 1; con un decimal solo si hace falta.
    static func aumentos(_ mm: Double) -> String {
        let x = (mm / 24 * 10).rounded() / 10
        return String(format: x == x.rounded() ? "%.0f" : "%.1f", x).replacingOccurrences(of: ".", with: ",")
    }
    private func circulo(_ t: CGSize) -> some View { // lo que quedará dentro del círculo
        Path { p in let d = t.width * 0.97; p.addRect(CGRect(origin: .zero, size: t)); p.addEllipse(in: CGRect(x: (t.width - d) / 2, y: (t.height - d) / 2, width: d, height: d)) }
            .fill(.black, style: FillStyle(eoFill: true)).allowsHitTesting(false).accessibilityHidden(true)
    }
    private func marcas(_ t: CGSize) -> some View { // las líneas de encuadre de un visor de verdad
        Path { p in let m: CGFloat = 16, l: CGFloat = 26, w = t.width, h = t.height
            for (x, y, a, b) in [(m, m, 1.0, 1.0), (w - m, m, -1.0, 1.0), (m, h - m, 1.0, -1.0), (w - m, h - m, -1.0, -1.0)] { p.move(to: CGPoint(x: x + l * a, y: y)); p.addLine(to: CGPoint(x: x, y: y)); p.addLine(to: CGPoint(x: x, y: y + l * b)) }
        }.stroke(.white.opacity(0.8), lineWidth: 1.5).allowsHitTesting(false)
    }
    private var vacio: some View {
        VStack(spacing: 18) {
            Text("Sin carrete").font(.titulo(34))
            Text("Elige una película y cuántas fotos quieres.").font(.system(size: 16)).foregroundStyle(.white.opacity(0.7)).multilineTextAlignment(.center)
            Button("Poner un carrete", action: ponerCarrete).buttonStyle(BotonLleno(fondo: .white, letra: .tinta)).frame(width: 220)
        }.padding(24)
    }
    private func asomada(_ a: (UUID, UUID)) -> some View {
        let alta = alm.rollo(a.0)?.fotos.first { $0.id == a.1 }?.alta ?? true
        return Button { withAnimation { prueba = a; asoma = nil } } label: {
            Copia(url: Almacen.archivo(a.0, a.1, "prueba.jpg"), lado: 500, marca: alm.vuelta).frame(width: alta ? 92 : 132, height: alta ? 138 : 88).background(Color.black)
                .clipShape(RoundedRectangle(cornerRadius: 4)).overlay(RoundedRectangle(cornerRadius: 4).stroke(.white, lineWidth: 2)).shadow(color: .black.opacity(0.5), radius: 6, y: 2)
        }.buttonStyle(.plain).padding(12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .transition(.move(edge: .trailing).combined(with: .opacity)).accessibilityLabel("Ver la prueba en grande").accessibilityIdentifier("asoma")
    }
    private func laPrueba(_ p: (UUID, UUID)) -> some View {
        ZStack(alignment: .bottom) {
            Color.black
            Copia(url: Almacen.archivo(p.0, p.1, "prueba.jpg"), lado: 1200, marca: alm.vuelta, llena: false)
            Text("Prueba rápida. La buena sale al revelar").font(.system(size: 14, weight: .medium)).padding(.horizontal, 12).padding(.vertical, 8).background(.black.opacity(0.7), in: Capsule()).padding(.bottom, 12)
        }.transition(.opacity)
    }
    private func toca(_ p: CGPoint, _ t: CGSize) {
        if prueba != nil { withAnimation { prueba = nil }; return }
        guard let r, r.cam.enfoca, !redondo else { return }
        foco = p; tamVisor = t
        // del recorte del visor al sensor, que está tumbado
        let k = min(1, ojo.base / focal), s = 1.125 * t.width / k, x = 0.5 + (p.x - t.width / 2) / s, y = 0.5 + (p.y - t.height / 2) / (s * 4 / 3)
        ojo.enfoca(CGPoint(x: y, y: 1 - x))
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    // MARK: exposición
    @ViewBuilder private var exposicion: some View {
        if let r, r.cam.enfoca {
            HStack(spacing: 12) {
                Button { comp = max(-2, comp - 0.5) } label: { Image(systemName: "minus").frame(width: 44, height: 40) }.accessibilityLabel("Menos luz")
                HStack(spacing: 0) { ForEach(-4...4, id: \.self) { i in
                    Capsule().fill(Double(i) / 2 == comp ? Color.white : .white.opacity(0.35)).frame(width: Double(i) / 2 == comp ? 3 : 1.5, height: i % 2 == 0 ? 16 : 9).frame(maxWidth: .infinity)
                } }.frame(width: 150)
                Button { comp = min(2, comp + 0.5) } label: { Image(systemName: "plus").frame(width: 44, height: 40) }.accessibilityLabel("Más luz")
            }
            .font(.system(size: 16, weight: .medium)).foregroundStyle(.white)
            .overlay(alignment: .trailing) { if comp != 0 { Text((comp > 0 ? "+" : "−") + String(format: "%g", abs(comp)).replacingOccurrences(of: ".", with: ",")).font(.system(size: 15, weight: .semibold).monospacedDigit()).foregroundStyle(.white).offset(x: 40) } }
            .accessibilityElement(children: .contain)
        } else { Color.clear.frame(height: 40) }
    }

    // MARK: abajo: la ventanilla del carrete, el disparador y las copias
    private var abajo: some View {
        HStack {
            Button(action: irACarretes) {
                ZStack { // ventanilla de la tapa: se ve qué carrete hay dentro
                    RoundedRectangle(cornerRadius: 8).fill(Color.black)
                    if let r { HStack(spacing: 7) { Cartucho(p: r.peli, lengua: false).frame(width: 34, height: 54); VStack(alignment: .leading, spacing: 0) { Text("\(quedan)").font(.titulo(30)).monospacedDigit().contentTransition(.numericText(countsDown: true)); Text(quedan == 1 ? "queda" : "quedan").font(.system(size: 13)).foregroundStyle(.white.opacity(0.65)) } } }
                    else { Image(systemName: "film").font(.system(size: 22)) }
                    RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.22), lineWidth: 1.5)
                }.frame(width: 106, height: 72)
            }.foregroundStyle(.white).accessibilityLabel(r.map { "\($0.peli.nombre), quedan \(quedan). Ver tus carretes" } ?? "Tus carretes")
            Spacer()
            Button(action: dispara) {
                ZStack { Circle().stroke(.white, lineWidth: 3).frame(width: 80, height: 80); Circle().fill(Color.negativo).frame(width: 66, height: 66).opacity(ojo.ocupada || r == nil ? 0.4 : 1) }
            }.disabled(r == nil).accessibilityLabel("Disparar")
            Spacer()
            Button { if let u = r?.fotos.last, let r { withAnimation { prueba = (r.id, u.id) } } } label: {
                ZStack { RoundedRectangle(cornerRadius: 8).fill(Color.black); if let r, let u = r.fotos.last { ProgressView().tint(.white); Copia(url: Almacen.archivo(r.id, u.id, "prueba.jpg"), lado: 300, marca: alm.vuelta).clipShape(RoundedRectangle(cornerRadius: 8)) }; RoundedRectangle(cornerRadius: 8).stroke(.white.opacity(0.22), lineWidth: 1.5) }.frame(width: 72, height: 72)
            }.frame(width: 106, alignment: .trailing).disabled(r?.fotos.isEmpty ?? true).accessibilityLabel("Ver la última prueba")
        }.padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 14)
    }

    // MARK: disparar
    private func dispara() {
        guard let r, visible else { return }
        guard quedan > 0 else { if ojo.enMarcha == 0 { acabado = r.id }; return }
        guard ojo.lista else { guardado = Date(); return }      // aún no cabe otra: sale sola en cuanto quepa
        if prueba != nil { prueba = nil }
        ultimoDisparo = Date()
        var f = Foto(); f.comp = r.cam.enfoca ? comp : 0; f.focal = focal; f.recorte = min(1, ojo.base / focal); if redondo { f.redondo = true }
        // el punto tocado, en la foto ya derecha
        if let p = foco { f.toque = true; let u = focoRel(p); (f.focoX, f.focoY) = post.angulo == 0 ? (u.y, 1 - u.x) : post.angulo == 180 ? (1 - u.y, u.x) : (u.x, u.y) }
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        withAnimation(.linear(duration: 0.03)) { tapado = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) { withAnimation(.linear(duration: 0.05)) { tapado = false } }
        if conCarrete, !redondo { ojo.vivo.apunta(f.id) }
        ojo.dispara(flash: flash && r.cam.flash, foto: f, angulo: post.angulo) { d, g in
            alm.expon(aparte: g, original: d, en: r.id) { bien in
                withAnimation { ojo.llego() }
                if !bien { ojo.fallo = "Puede que no quede sitio en el iPhone." }
                if alm.puesto?.id == r.id, alm.rollo(r.id)?.quedan == 0 { DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) { if alm.puesto?.id == r.id { acabado = r.id } } }
            }
        }
        // el punto de enfoque aguanta mientras se dispara seguido y se suelta después
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { if Date().timeIntervalSince(ultimoDisparo) > 2.4 { foco = nil } }
    }
    @State private var tamVisor = CGSize(width: 1, height: 1.5)
    private func focoRel(_ p: CGPoint) -> CGPoint { CGPoint(x: min(max(p.x / tamVisor.width, 0), 1), y: min(max(p.y / tamVisor.height, 0), 1)) }

    private func trae(_ e: [PhotosPickerItem]) async {
        for i in e {
            guard let r = alm.puesto, r.quedan > 0, let d = try? await i.loadTransferable(type: Data.self) else { continue }
            alm.expon(Traida.foto(d), original: d, en: r.id)
        }
        if let r = alm.puesto, r.quedan == 0 { acabado = r.id }
    }
}

/// El visor con el carrete puesto, encima del de siempre: si algo falla, se ve el de debajo.
private struct VisorConCarrete: View {
    @ObservedObject var vivo: Vivo
    let ajuste: Vivo.Ajuste
    var body: some View { VistaViva(vivo: vivo, ajuste: ajuste).opacity(vivo.listo ? 1 : 0).animation(.easeOut(duration: 0.15), value: vivo.listo).accessibilityElement().accessibilityLabel("Visor con el carrete").accessibilityIdentifier(vivo.listo ? "vivo" : "vivo-espera") }
}

/// Una foto que ya existía: se lee de ella la luz que había y si es RAW.
enum Traida {
    static func foto(_ d: Data) -> Foto {
        var f = Foto(); f.propia = false
        guard let s = CGImageSourceCreateWithData(d as CFData, nil) else { return f }
        let tipo = (CGImageSourceGetType(s) as String?) ?? "", p = CGImageSourceCopyPropertiesAtIndex(s, 0, nil) as? [CFString: Any], ex = p?[kCGImagePropertyExifDictionary] as? [CFString: Any]
        f.raw = tipo.contains("raw") || p?[kCGImagePropertyDNGDictionary] != nil
        func n(_ v: Any?) -> Double? { (v as? NSNumber)?.doubleValue ?? (v as? [NSNumber])?.first?.doubleValue }
        if let N = n(ex?[kCGImagePropertyExifFNumber]), let t = n(ex?[kCGImagePropertyExifExposureTime]), let i = n(ex?[kCGImagePropertyExifISOSpeedRatings]), N > 0, t > 0, i > 0 { f.ev = log2(N * N / t) - log2(i / 100) }
        if let t = ex?[kCGImagePropertyExifDateTimeOriginal] as? String { let q = DateFormatter(); q.dateFormat = "yyyy:MM:dd HH:mm:ss"; q.locale = Locale(identifier: "en_US_POSIX"); if let x = q.date(from: t) { f.fecha = x } }
        return f
    }
}
