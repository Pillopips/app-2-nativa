import SwiftUI

// MARK: - El carrete terminado, al completo: copias, negativos en grande y hoja de contactos

enum Vista: String { case copias, tiras, hoja }

/// La película sobre la caja de luz, un fotograma por pantalla y de borde a borde: se pasa con el dedo, como si se tirara de ella.
struct Tiras: View {
    let r: Rollo
    var abre: (Foto) -> Void
    @State private var actual: UUID?
    @GestureState private var aprieta = false       // con GestureState: si la pantalla se lleva el dedo, se suelta solo
    @State private var fijo = false
    private var alDerecho: Bool { aprieta || fijo }  // en positivo y, si se hizo de pie, de pie
    static let caja = Color.hex(0xF8F8F5), hueco = UIColor(red: 0.973, green: 0.973, blue: 0.961, alpha: 1)

    private var cual: Int { r.fotos.firstIndex { $0.id == actual } ?? 0 }
    var body: some View {
        let col = CuartoOscuro.colores(r.pelicula), dia = r.peli.diapositiva
        VStack(alignment: .leading, spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) { ForEach(Array(r.fotos.enumerated()), id: \.element.id) { k, f in
                    Fotograma(r: r, f: f, k: k, col: col, alDerecho: alDerecho && k == cual, cerca: abs(k - cual) < 2).containerRelativeFrame(.horizontal)
                } }.scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging).scrollPosition(id: $actual).scrollDisabled(alDerecho)
            .aspectRatio(38 / Tira.alto, contentMode: .fit).padding(.vertical, 16).background(Self.caja)
            .accessibilityElement(children: .contain).accessibilityIdentifier("pelicula")
            VStack(alignment: .leading, spacing: 14) {
                Text("\(cual + 1) de \(r.fotos.count)").font(.titulo(24)).monospacedDigit().accessibilityIdentifier("cual")
                HStack(spacing: 10) {
                    let f = r.fotos.indices.contains(cual) ? r.fotos[cual] : nil, hay = f?.revelada == true
                    if !dia || f?.alta == true {
                        Text(dia ? "Mantén: de pie" : "Mantén: positivo").font(.system(size: 17, weight: .medium)).lineLimit(1).minimumScaleFactor(0.8).frame(maxWidth: .infinity, minHeight: 52).background(alDerecho ? Color.tinta.opacity(0.1) : .clear, in: RoundedRectangle(cornerRadius: 10)).overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.tinta.opacity(0.35), lineWidth: 1)).contentShape(Rectangle())
                            .gesture(DragGesture(minimumDistance: 0).updating($aprieta) { _, x, _ in x = hay }).accessibilityAddTraits(.isButton).accessibilityAction { fijo.toggle() }.opacity(hay ? 1 : 0.4)
                    }
                    Button("Abrir la foto") { if let f { abre(f) } }.buttonStyle(BotonLleno()).disabled(!hay).opacity(hay ? 1 : 0.4)
                }
            }.padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 20)
            indice(dia)
        }
        .onAppear { if actual == nil { actual = r.fotos.first?.id } }
        #if targetEnvironment(simulator)
        .task { if let x = Prueba.env["PRUEBA_FOTOGRAMA"].flatMap(Int.init), r.fotos.indices.contains(x) { try? await Task.sleep(for: .seconds(1)); actual = r.fotos[x].id }; if Prueba.env["PRUEBA_POSITIVO"] == "1" { try? await Task.sleep(for: .seconds(2)); fijo = true } }
        #endif
    }
    /// Todo el carrete, para saltar a cualquiera.
    private func indice(_ dia: Bool) -> some View {
        ScrollViewReader { lector in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 5) { ForEach(Array(r.fotos.enumerated()), id: \.element.id) { k, f in
                    Button { withAnimation(abs(k - cual) < 4 ? .easeOut(duration: 0.3) : nil) { actual = f.id } } label: {
                        Mini(r: r, f: f, dia: dia).frame(width: 90, height: 60).clipShape(RoundedRectangle(cornerRadius: 3)).padding(4).overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.tinta, lineWidth: k == cual ? 2.5 : 0))
                    }.buttonStyle(.plain).id(f.id).accessibilityLabel("Ir a la foto \(k + 1)").accessibilityAddTraits(k == cual ? .isSelected : [])
                } }.padding(.horizontal, 16)
            }.frame(height: 68)
            .onChange(of: actual) { _, x in if let x { withAnimation(.easeOut(duration: 0.25)) { lector.scrollTo(x, anchor: .center) } } }
        }
    }
}

/// Un trozo de película del ancho de la pantalla. Las hechas de pie van tumbadas, como en un carrete de verdad.
private struct Fotograma: View {
    let r: Rollo, f: Foto, k: Int, col: [UIColor], alDerecho: Bool, cerca: Bool
    @State private var im: UIImage?
    @State private var positivo: UIImage?
    var body: some View {
        let dia = r.peli.diapositiva, vuelta = alDerecho && !dia
        GeometryReader { g in
            let s = g.size.width / 38
            ZStack {
                // en positivo, el borde claro del negativo también se le da la vuelta
                Canvas { c, _ in c.withCGContext { q in
                    q.scaleBy(x: s, y: s); q.translateBy(x: -1, y: 0)
                    Tira.dibuja(q, [.init(im: dia || (vuelta && !f.alta) ? positivo : vuelta ? nil : im, alta: f.alta)], desde: k, nombre: r.peli.nombre, borde: vuelta ? UIColor(red: 0.09, green: 0.075, blue: 0.06, alpha: 1) : col[0], letra: vuelta ? UIColor(red: 0.95, green: 0.905, blue: 0.84, alpha: 1) : col[1], hueco: Tiras.hueco, sigue: true)
                } }
                if alDerecho, f.alta, let positivo { Color.cuerpo; Image(uiImage: positivo).resizable().aspectRatio(contentMode: .fit) }
                if f.revelada, !dia, im == nil, !alDerecho { ProgressView() }
            }
        }
        .aspectRatio(38 / Tira.alto, contentMode: .fit).accessibilityElement().accessibilityLabel(f.revelada ? "Fotograma \(k + 1)" : "Fotograma \(k + 1), velado")
        // las de lejos se sueltan: 36 en grande no caben
        .task(id: "\(cerca) \(f.vez ?? 0) \(f.revelada)") {
            guard f.revelada else { return }
            guard cerca else { im = nil; positivo = nil; return }
            let r = self.r, f = self.f
            if !r.peli.diapositiva, let u = await CuartoOscuro.yaMismo({ CuartoOscuro.negativo(r, f) }), !Task.isCancelled { im = await Miniaturas.lee(u, 1300, f.vez ?? 0) }
            if !Task.isCancelled { positivo = await Miniaturas.lee(Almacen.archivo(r.id, f.id, "jpg"), 1300, f.vez ?? 0) }
        }
    }
}

private struct Mini: View {
    let r: Rollo, f: Foto, dia: Bool
    @State private var im: UIImage?
    var body: some View {
        Color.hex(0xCDCDC9).overlay { if let im { Image(uiImage: im).resizable().aspectRatio(contentMode: .fill) } }
            .task(id: "\(f.vez ?? 0) \(f.revelada)") {
                guard f.revelada else { return }
                let r = self.r, f = self.f; var u: URL? = Almacen.archivo(r.id, f.id, "jpg")
                if !dia { u = await CuartoOscuro.hazlo { CuartoOscuro.negativo(r, f) } }
                guard let u, !Task.isCancelled, let i = await Miniaturas.lee(u, 280, f.vez ?? 0) else { return }
                im = f.alta ? i.cgImage.map { UIImage(cgImage: $0, scale: 1, orientation: .left) } ?? i : i          // tumbada, como en la tira
            }
    }
}

struct Hoja: View {
    let r: Rollo
    @State private var hoja: URL?
    @State private var tam = CGSize(width: 128, height: 150)
    @State private var mal = false
    @State private var guardando = false
    @State private var aviso: String?
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let hoja {
                HStack(spacing: 10) {
                    Button(guardando ? "Guardando…" : "Guardar la hoja en Fotos") { guardando = true; Task { aviso = await Guardar.hoja(hoja, r); guardando = false } }.buttonStyle(BotonLleno()).disabled(guardando)
                    ShareLink(item: hoja) { Image(systemName: "square.and.arrow.up").font(.system(size: 18, weight: .semibold)).frame(width: 52, height: 52).overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.tinta.opacity(0.35), lineWidth: 1)) }.accessibilityLabel("Compartir la hoja")
                }
                Copia(url: hoja, lado: Int(1100 * max(1, tam.height / tam.width)), marca: 0, llena: false).aspectRatio(tam.width / tam.height, contentMode: .fit).shadow(color: .black.opacity(0.18), radius: 4, y: 2).accessibilityLabel("Hoja de contactos").accessibilityIdentifier("hoja")
                Text("Todas las tiras sobre el mismo papel y con la misma luz, como en el laboratorio. Por eso alguna sale más clara o más oscura que en su copia.").font(.system(size: 15)).foregroundStyle(Color.tenue)
            } else if mal { Text("No se ha podido hacer la hoja de este carrete.").font(.system(size: 16)) }
            else { HStack(spacing: 10) { ProgressView(); Text("Haciendo la hoja").font(.system(size: 16, weight: .medium)) }.frame(maxWidth: .infinity, minHeight: 160) }
        }
        .task(id: r.fotos.map { $0.vez ?? 0 }) {
            let q = r
            if let u = await CuartoOscuro.hazlo({ CuartoOscuro.hoja(q) }) {
                if let s = CGImageSourceCreateWithURL(u as CFURL, nil), let p = CGImageSourceCopyPropertiesAtIndex(s, 0, nil) as? [CFString: Any], let w = p[kCGImagePropertyPixelWidth] as? Double, let h = p[kCGImagePropertyPixelHeight] as? Double { tam = CGSize(width: w, height: h) }
                hoja = u
            } else { mal = true }
        }
        .alert(aviso ?? "", isPresented: Binding(get: { aviso != nil }, set: { if !$0 { aviso = nil } })) { Button("Vale") {} }
    }
}
