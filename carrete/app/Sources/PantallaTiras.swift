import SwiftUI

// MARK: - El carrete terminado, al completo: copias, negativos con lupa y hoja de contactos

enum Vista: String { case copias, tiras, hoja }

/// Las imágenes de un carrete para sus tiras: pequeñas todas, y en grande las que están bajo la lupa.
@MainActor final class Cuadros: ObservableObject {
    @Published private(set) var negativos: [UUID: UIImage] = [:]
    @Published private(set) var copias: [UUID: UIImage] = [:]
    @Published private(set) var grandes: [UUID: UIImage] = [:]
    func carga(_ r: Rollo) async {
        for f in r.fotos where f.revelada {
            if copias[f.id] == nil, let i = await Miniaturas.lee(Almacen.archivo(r.id, f.id, "jpg"), 420, f.vez ?? 0) { copias[f.id] = i }
            if Task.isCancelled { return }
        }
        guard !r.peli.diapositiva else { return }
        for f in r.fotos where f.revelada && negativos[f.id] == nil {
            if let u = await CuartoOscuro.hazlo({ CuartoOscuro.negativo(r, f) }), let i = await Miniaturas.lee(u, 420, f.vez ?? 0) { negativos[f.id] = i }
            if Task.isCancelled { return }
        }
    }
    func acerca(_ r: Rollo, _ fs: [Foto]) async {
        for f in fs where f.revelada && grandes[f.id] == nil { if let i = await Miniaturas.lee(Almacen.archivo(r.id, f.id, "jpg"), 1200, f.vez ?? 0) { if grandes.count > 8 { grandes = [:] }; grandes[f.id] = i }; if Task.isCancelled { return } }
    }
}

struct Tiras: View {
    let r: Rollo
    @Binding var quieta: Bool            // mientras se mueve la lupa, la pantalla no se desliza
    var abre: (Foto) -> Void
    @StateObject private var cuadros = Cuadros()
    @State private var lupa = CGPoint(x: 58, y: 17.5)       // en milímetros sobre las tiras
    @State private var agarre: CGSize?
    private static let aumento: CGFloat = 3.6, caja = Color.hex(0xF8F8F5), hueco = UIColor(red: 0.973, green: 0.973, blue: 0.961, alpha: 1)

    private var n: Int { Tira.cuantas(r.fotos.count) }
    private var alto: CGFloat { CGFloat(n) * Tira.paso - (Tira.paso - Tira.alto) }

    var body: some View {
        let col = CuartoOscuro.colores(r.pelicula)
        VStack(alignment: .leading, spacing: 12) {
            Self.caja.clipShape(RoundedRectangle(cornerRadius: 4)).aspectRatio(Tira.largo / alto, contentMode: .fit).overlay { GeometryReader { g in
                let s = g.size.width / Tira.largo
                ZStack(alignment: .topLeading) {
                    ForEach(0..<n, id: \.self) { t in
                        Canvas { c, _ in c.withCGContext { q in q.scaleBy(x: s, y: s); pinta(q, t, positivo: false, col) } }
                            .frame(width: g.size.width, height: Tira.alto * s).offset(y: CGFloat(t) * Tira.paso * s)
                    }
                    Color.clear.contentShape(Rectangle()).gesture(SpatialTapGesture().onEnded { ve(a: CGPoint(x: $0.location.x / s, y: $0.location.y / s)) })
                    laLupa(s, col)
                }
            } }
            .accessibilityElement(children: .contain).accessibilityIdentifier("tiras")
            Text("Arrastra la lupa por la película o toca un fotograma. Toca la lupa para abrir esa foto.").font(.system(size: 15)).foregroundStyle(Color.tenue)
        }
        .onAppear { if n > 1 { lupa.y = Tira.paso + Tira.alto / 2 } }
        .task(id: r.fotos.map { $0.vez ?? 0 }) { await cuadros.carga(r) }
        .task(id: debajo.map(\.id)) { await cuadros.acerca(r, debajo) }
    }
    private func laLupa(_ s: CGFloat, _ col: [UIColor]) -> some View {
        let d: CGFloat = 164, e = s * Self.aumento, m = CGPoint(x: (d - 16) / 2, y: (d - 16) / 2), radio = m.x / e
        return Canvas { c, _ in c.withCGContext { q in
            q.setFillColor(Self.hueco.cgColor); q.fill(CGRect(x: 0, y: 0, width: d, height: d))
            q.translateBy(x: m.x, y: m.y); q.scaleBy(x: e, y: e); q.translateBy(x: -lupa.x, y: -lupa.y)
            for t in 0..<n where CGFloat(t) * Tira.paso < lupa.y + radio && CGFloat(t) * Tira.paso + Tira.alto > lupa.y - radio { q.saveGState(); q.translateBy(x: 0, y: CGFloat(t) * Tira.paso); pinta(q, t, positivo: true, col); q.restoreGState() }
        } }
        .frame(width: d - 16, height: d - 16).clipShape(Circle()).padding(8).background(Circle().fill(Color.hex(0x161616))).overlay(Circle().stroke(Color.hex(0x555555), lineWidth: 1.5)).shadow(color: .black.opacity(0.4), radius: 10, y: 8)
        .contentShape(Circle())
        .highPriorityGesture(DragGesture(minimumDistance: 0, coordinateSpace: .global).onChanged { v in
            quieta = true
            let a = agarre ?? CGSize(width: lupa.x, height: lupa.y); agarre = a
            let x: CGFloat = a.width + v.translation.width / s, y: CGFloat = a.height + v.translation.height / s
            lupa = CGPoint(x: min(max(x, 0), Tira.largo), y: min(max(y, 0), alto))
        }.onEnded { v in
            agarre = nil; quieta = false
            if hypot(v.translation.width, v.translation.height) < 5, let f = foto(en: lupa), f.revelada { abre(f) }
        })
        .accessibilityElement().accessibilityLabel(foto(en: lupa).flatMap { f in r.fotos.firstIndex(of: f) }.map { "Lupa sobre la foto \($0 + 1)" } ?? "Lupa").accessibilityIdentifier("lupa").accessibilityAddTraits(.isButton)
        .position(x: lupa.x * s, y: lupa.y * s)
    }
    /// Lo que hay en ese punto de la película.
    private func foto(en p: CGPoint) -> Foto? {
        let t = Int(p.y / Tira.paso), i = min(2, max(0, Int((p.x - 1) / 38))), k = t * 3 + i
        return t >= 0 && k >= 0 && k < r.fotos.count ? r.fotos[k] : nil
    }
    private func ve(a p: CGPoint) {
        guard let f = foto(en: p), let k = r.fotos.firstIndex(of: f) else { return }
        withAnimation(.easeOut(duration: 0.2)) { lupa = CGPoint(x: Tira.sitio(k % 3).midX, y: CGFloat(k / 3) * Tira.paso + Tira.alto / 2) }
    }
    private var debajo: [Foto] {
        var v: [Foto] = []; let vecinos: [(CGFloat, CGFloat)] = [(0, 0), (-7, 0), (7, 0), (0, -7), (0, 7)]; for (x, y) in vecinos { if let f = foto(en: CGPoint(x: lupa.x + x, y: lupa.y + y)), !v.contains(f) { v.append(f) } }; return v
    }
    private func pinta(_ q: CGContext, _ t: Int, positivo: Bool, _ col: [UIColor]) {
        let fs = Array(r.fotos[(t * 3)..<min(t * 3 + 3, r.fotos.count)]), dia = r.peli.diapositiva
        let cs = fs.map { f in Tira.Cuadro(im: positivo ? cuadros.grandes[f.id] ?? cuadros.copias[f.id] : dia ? cuadros.copias[f.id] : cuadros.negativos[f.id], alta: f.alta) }
        // bajo la lupa se ve en positivo, así que el borde claro del negativo también se le da la vuelta
        let vuelta = positivo && !dia
        Tira.dibuja(q, cs, desde: t * 3, nombre: r.peli.nombre, borde: vuelta ? UIColor(red: 0.09, green: 0.075, blue: 0.06, alpha: 1) : col[0], letra: vuelta ? UIColor(red: 0.95, green: 0.905, blue: 0.84, alpha: 1) : col[1], hueco: Self.hueco)
    }
}

struct Hoja: View {
    let r: Rollo
    @State private var hoja: URL?
    @State private var tam = CGSize(width: 128, height: 150)
    @State private var mal = false
    @State private var aviso: String?
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let hoja {
                HStack(spacing: 10) {
                    Button("Guardar la hoja en Fotos") { Task { aviso = await Guardar.hoja(hoja, r) } }.buttonStyle(BotonLleno())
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
