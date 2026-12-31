import SwiftUI

// MARK: - Una copia, en grande: el papel, la luz y guardarla

struct PantallaFoto: View {
    let rollo: UUID
    @State var foto: UUID
    var cierra: () -> Void
    var otro: (() -> Void)?              // solo en las fotos sueltas: probar otro carrete
    @ObservedObject var alm = Almacen.shared
    @ObservedObject var lab = Laboratorio.shared
    @State private var digital = false
    @State private var aviso: String?
    // los papeles: se ve al momento una prueba y detrás entra la copia buena. Cada foto lleva el suyo, así se puede pasar de foto o tocar otro sin esperar
    @State private var haciendo: [UUID: String] = [:]
    @State private var tareas: [UUID: Task<Void, Never>] = [:]
    @State private var rapida: (foto: UUID, im: UIImage)?
    @State private var guardandoOriginal = false
    @State private var guardando: Set<UUID> = []
    // la luz: se mueve viendo una prueba, y luego se hace la copia
    @State private var conLuz = false
    @State private var luz = 0.0
    @State private var lista: Laboratorio.Preparada?
    @State private var boceto: UIImage?

    var body: some View {
        if let r = alm.rollo(rollo), let f = r.fotos.first(where: { $0.id == foto }) {
            VStack(spacing: 0) {
                cabecera(r, f)
                imagen(r, f)
                VStack(alignment: .leading, spacing: 12) {
                    pie(r, f)
                    if conLuz { mandoLuz(r, f) } else {
                        if !r.peli.papeles.isEmpty { papeles(r, f) }
                        extras(r, f)
                        botones(r, f)
                    }
                }.padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 8)
            }
            .foregroundStyle(.white).background(Color.cuerpo.ignoresSafeArea()).preferredColorScheme(.dark)
            .alert(aviso ?? "", isPresented: Binding(get: { aviso != nil }, set: { if !$0 { aviso = nil } })) { Button("Vale") {} }
            .onChange(of: foto) { _, _ in sinLuz() }
            #if targetEnvironment(simulator)
            .task { if let p = Prueba.env["PRUEBA_PAPEL"], !p.isEmpty { try? await Task.sleep(for: .seconds(2)); elige(r, f, p) }; if Prueba.env["PRUEBA_LUZ"] == "1" { conLuz = true; luz = 1; await prepara(r, f) } }
            #endif
        }
    }

    private func cabecera(_ r: Rollo, _ f: Foto) -> some View {
        HStack {
            Button(action: cierra) { Image(systemName: "xmark").font(.system(size: 18, weight: .semibold)).frame(width: 48, height: 48) }.accessibilityLabel("Cerrar")
            Spacer()
            Text("\((r.fotos.firstIndex(of: f) ?? 0) + 1) de \(r.fotos.count)").font(.system(size: 16, weight: .semibold)).monospacedDigit()
            Spacer()
            ShareLink(item: Almacen.visible(rollo, f)) { Image(systemName: "square.and.arrow.up").font(.system(size: 18, weight: .semibold)).frame(width: 48, height: 48) }.accessibilityLabel("Compartir")
        }.padding(.horizontal, 6)
    }
    private func imagen(_ r: Rollo, _ f: Foto) -> some View {
        TabView(selection: $foto) { ForEach(r.fotos.filter(\.revelada)) { q in
            Lupa(url: digital && q.id == foto ? Almacen.archivo(rollo, q.id, "digital.jpg") : Almacen.visible(rollo, q), vez: q.vez ?? 0, rapida: digital ? nil : rapida.flatMap { $0.foto == q.id ? $0.im : nil }).tag(q.id)
        } }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .overlay { if conLuz { ZStack { Color.cuerpo; if let boceto { Image(uiImage: boceto).resizable().aspectRatio(contentMode: .fit).accessibilityIdentifier("prueba-luz") } else { ProgressView().tint(.white) } } } }
    }
    private func pie(_ r: Rollo, _ f: Foto) -> some View {
        let p = Papel.de(haciendo[f.id] ?? f.papel), datos = "\(r.cam.nombre), \(Int((f.focal ?? r.cam.antigua).rounded())) mm\(f.redondo == true ? " en redondo" : ""). \(f.ficha)\(f.version.map { ". Revelada con la " + $0 } ?? "")"
        return VStack(alignment: .leading, spacing: 2) {
            Text(digital ? "La foto del móvil" : r.peli.nombre).font(.titulo(24))
            Text(digital ? "Como la habría hecho el iPhone, sin película" : conLuz ? "Prueba rápida. La copia buena tarda como al revelarla." : p.map { "Papel \($0.nombre). \($0.dice)" } ?? datos).font(.system(size: 15)).foregroundStyle(.white.opacity(0.7)).fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: el papel. Sin papel es la copia de siempre, y nunca se toca
    private func papeles(_ r: Rollo, _ f: Foto) -> some View {
        HStack(spacing: 2) {
            boton(r, f, nil, "Sin", "papel")
            ForEach(r.peli.papeles) { p in boton(r, f, p.id, p.arriba, p.abajo) }
        }.padding(3).background(Color.hex(0x2B2B2A), in: RoundedRectangle(cornerRadius: 10)).disabled(f.rehacer == true)
    }
    private func boton(_ r: Rollo, _ f: Foto, _ id: String?, _ a: String, _ b: String) -> some View {
        let si = (haciendo[f.id] ?? f.papel) == id, espera = id != nil && haciendo[f.id] == id
        return Button { elige(r, f, id) } label: {
            VStack(spacing: 0) { Text(a); Text(b) }.font(.system(size: 14, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8).opacity(espera ? 0.25 : 1)
                .overlay { if espera { ProgressView().tint(.black) } }
                .foregroundStyle(si ? Color.tinta : .white).frame(maxWidth: .infinity, minHeight: 48).background(si ? Color.white : .clear, in: RoundedRectangle(cornerRadius: 8)).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel(id == nil ? "Sin papel" : "Papel \(a) \(b)").accessibilityAddTraits(si ? .isSelected : [])
    }
    private func elige(_ r: Rollo, _ f: Foto, _ id: String?) {
        tareas[f.id]?.cancel(); tareas[f.id] = nil; haciendo[f.id] = nil
        // los que ya están hechos, y el de sin papel, solo hay que ponerlos
        guard let id, !CuartoOscuro.hayPapel(rollo, f.id, id) else { rapida = nil; if f.papel != id { alm.cambia(rollo, f.id) { $0.papel = id } }; return }
        haciendo[f.id] = id
        tareas[f.id] = Task {
            let i = await CuartoOscuro.yaMismo { CuartoOscuro.papelRapido(r, f, id) }
            guard !Task.isCancelled else { return }
            if let i { rapida = (f.id, i) }
            let bien = await CuartoOscuro.yaMismo { CuartoOscuro.papel(r, f, id) }
            guard !Task.isCancelled else { return }                  // se ha tocado otro mientras tanto: manda el último
            if bien { alm.cambia(rollo, f.id) { $0.papel = id } } else { aviso = "No se ha podido hacer la copia en ese papel." }
            haciendo[f.id] = nil; tareas[f.id] = nil; if rapida?.foto == f.id { rapida = nil }
        }
    }

    // MARK: otra copia: con más o menos luz, o sin los círculos
    @ViewBuilder private func extras(_ r: Rollo, _ f: Foto) -> some View {
        if f.rehacer == true {
            HStack(spacing: 10) { ProgressView().tint(.white); Text(lab.marcha?.foto == f.id ? "Haciendo otra copia, \(Int((lab.marcha?.hecho ?? 0) * 100)) %" : "En cola para otra copia").font(.system(size: 16, weight: .medium)).monospacedDigit() }.frame(minHeight: 44)
        } else if alm.hayOriginal(rollo, foto) {
            HStack(spacing: 18) {
                Button { luz = f.luz ?? 0; conLuz = true; Task { await prepara(r, f) } } label: { Label((f.luz ?? 0) == 0 ? "Luz" : "Luz \(Self.pasos(f.luz ?? 0))", systemImage: "sun.max").font(.system(size: 16, weight: .semibold)).frame(minHeight: 44).contentShape(Rectangle()) }.buttonStyle(.plain).accessibilityIdentifier("luz")
                if f.sinReflejos == true || (f.reflejos ?? 0) > 0.05 {
                    Button { alm.reflejos(rollo, foto, quitar: f.sinReflejos != true) } label: { Label(f.sinReflejos == true ? "Poner reflejos" : "Quitar reflejos", systemImage: f.sinReflejos == true ? "circle.hexagongrid.fill" : "circle.hexagongrid").font(.system(size: 16, weight: .semibold)).frame(minHeight: 44).contentShape(Rectangle()) }.buttonStyle(.plain)
                }
                if f.propia { laOriginal(r, f) }
                if let otro { Button(action: otro) { Label("Otro carrete", systemImage: "film").font(.system(size: 16, weight: .semibold)).frame(minHeight: 44).contentShape(Rectangle()) }.buttonStyle(.plain) }
            }.lineLimit(1).minimumScaleFactor(0.8)
        }
    }
    /// La original, a mano: sin pasar por Opciones ni cambiar lo que haya puesto allí.
    private func laOriginal(_ r: Rollo, _ f: Foto) -> some View {
        Menu {
            Section(f.originalEnFotos == true ? "Ya hay una en Fotos" : "Guardar en Fotos sin película") {
                Button("Foto normal", systemImage: "photo") { guardaOriginal(r, f, .foto) }
                if f.raw { Button("RAW, para retocar", systemImage: "slider.horizontal.3") { guardaOriginal(r, f, .raw) } }
            }
        } label: {
            Label { Text("Original") } icon: { if guardandoOriginal { ProgressView().tint(.white) } else { Image(systemName: f.originalEnFotos == true ? "checkmark.circle" : "square.and.arrow.down") } }
                .font(.system(size: 16, weight: .semibold)).frame(minHeight: 44).contentShape(Rectangle())
        }.menuOrder(.fixed).disabled(guardandoOriginal).accessibilityLabel("Guardar la original").accessibilityIdentifier("original")
    }
    private func guardaOriginal(_ r: Rollo, _ f: Foto, _ que: Original) {
        guardandoOriginal = true
        Task { aviso = await Guardar.originales(r, [f], que); guardandoOriginal = false }
    }
    private func botones(_ r: Rollo, _ f: Foto) -> some View {
        let va = guardando.contains(f.id), rotulo: String = va ? "Guardando…" : f.guardada ? "Guardada" : "Guardar"
        return HStack(spacing: 10) {
            Button(rotulo) { guardando.insert(f.id); Task { aviso = await Guardar.en(r, [f]); guardando.remove(f.id) } }.buttonStyle(BotonLleno(fondo: .white, letra: .tinta)).disabled(f.guardada || haciendo[f.id] != nil || va).opacity(f.guardada || va ? 0.55 : 1)
            Text("Mantén: digital").font(.system(size: 17, weight: .medium)).frame(maxWidth: .infinity, minHeight: 52).overlay(RoundedRectangle(cornerRadius: 10).stroke(.white.opacity(0.4), lineWidth: 1)).contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { _ in digital = true }.onEnded { _ in digital = false }).accessibilityAddTraits(.isButton).accessibilityAction { digital.toggle() }
        }
    }

    static func pasos(_ x: Double) -> String { x == 0 ? "0" : (x > 0 ? "+" : "−") + String(format: "%g", abs(x)).replacingOccurrences(of: ".", with: ",") }
    private func mandoLuz(_ r: Rollo, _ f: Foto) -> some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Button { luz = max(-2, luz - 0.5) } label: { Image(systemName: "minus").frame(width: 48, height: 44).contentShape(Rectangle()) }.accessibilityLabel("Menos luz").accessibilityIdentifier("luz-menos")
                HStack(spacing: 0) { ForEach(-4...4, id: \.self) { i in
                    Capsule().fill(Double(i) / 2 == luz ? Color.white : .white.opacity(0.35)).frame(width: Double(i) / 2 == luz ? 3 : 1.5, height: i % 2 == 0 ? 18 : 10).frame(maxWidth: .infinity)
                } }
                Button { luz = min(2, luz + 0.5) } label: { Image(systemName: "plus").frame(width: 48, height: 44).contentShape(Rectangle()) }.accessibilityLabel("Más luz").accessibilityIdentifier("luz-mas")
                Text(Self.pasos(luz)).font(.system(size: 17, weight: .semibold)).monospacedDigit().frame(width: 44, alignment: .trailing).accessibilityIdentifier("pasos")
            }.buttonStyle(.plain).font(.system(size: 17, weight: .medium))
            HStack(spacing: 10) {
                Button("Dejarla como está") { sinLuz() }.buttonStyle(.plain).font(.system(size: 17, weight: .medium)).frame(maxWidth: .infinity, minHeight: 52).overlay(RoundedRectangle(cornerRadius: 10).stroke(.white.opacity(0.4), lineWidth: 1))
                Button("Hacer la copia") { alm.luz(rollo, foto, luz); sinLuz() }.buttonStyle(BotonLleno(fondo: .white, letra: .tinta)).disabled(luz == (f.luz ?? 0)).opacity(luz == (f.luz ?? 0) ? 0.55 : 1)
            }
        }
        .task(id: "\(luz) \(lista == nil)") { await prueba(r, f) }
    }
    private func sinLuz() { conLuz = false; lista = nil; boceto = nil }
    private func prepara(_ r: Rollo, _ f: Foto) async {
        let u = Almacen.archivo(rollo, f.id, "orig"), focal = f.focal ?? r.cam.antigua
        let p = await CuartoOscuro.yaMismo { Laboratorio.prepara(u, f, lado: 1200, focal: focal) }
        guard conLuz, foto == f.id else { return }
        if let p { lista = p } else { sinLuz(); aviso = "No se ha podido abrir la original." }
    }
    private func prueba(_ r: Rollo, _ f: Foto) async {
        guard let p = lista else { return }
        var g = f; g.luz = luz; let q = g
        let i = await CuartoOscuro.yaMismo { Laboratorio.boceto(p, q, pelicula: r.pelicula, camara: r.camara, lado: 1080).map { UIImage(cgImage: $0) } }
        if !Task.isCancelled, let i { boceto = i }
    }
}

/// Foto que se acerca con dos dedos o tocando dos veces, hasta el tamaño real.
struct Lupa: UIViewRepresentable {
    let url: URL
    var vez = 0
    var rapida: UIImage?                 // una prueba para enseñar mientras llega la buena, en el mismo sitio y con el mismo zoom
    func makeCoordinator() -> C { C() }
    final class C: NSObject, UIScrollViewDelegate {
        let im = UIImageView(); var url: URL?, vez = 0; weak var rapida: UIImage?; var conRapida = false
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
        let c = context.coordinator
        if let rapida { if c.rapida !== rapida, c.im.image != nil { c.im.contentMode = .scaleToFill; c.im.image = rapida }; c.rapida = rapida; c.conRapida = true }
        let vuelve = c.conRapida && rapida == nil; if vuelve { c.conRapida = false; c.rapida = nil }      // se ha quitado la prueba: se pone la que toque
        guard c.url != url || c.vez != vez || vuelve else { return }; let primera = c.url == nil; c.url = url; c.vez = vez
        let u = url, n = vez
        Task.detached(priority: .userInitiated) {
            guard let i = UIImage(contentsOfFile: u.path)?.preparingForDisplay() else { return }
            await MainActor.run {
                guard c.url == u, c.vez == n, !c.conRapida || c.im.image == nil else { return }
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
