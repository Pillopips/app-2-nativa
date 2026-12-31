import PhotosUI
import SwiftUI

// MARK: - Revelar fotos ya hechas, sin gastar carrete

/// Una foto de la galería, copiada aparte mientras se decide con qué revelarla.
struct Suelta: Identifiable, Hashable {
    let id = UUID(); let url: URL, foto: Foto
    static func trae(_ e: [PhotosPickerItem]) async -> [Suelta] {
        var v: [Suelta] = []
        for i in e { if let d = try? await i.loadTransferable(type: Data.self), let s = guarda(d) { v.append(s) } }
        return v
    }
    static func guarda(_ d: Data) -> Suelta? {
        let u = FileManager.default.temporaryDirectory.appendingPathComponent("suelta-" + UUID().uuidString)
        return (try? d.write(to: u)) != nil ? Suelta(url: u, foto: Traida.foto(d)) : nil
    }
    /// De un revelado que ya existe, para probarlo con otro carrete.
    static func de(_ r: Rollo) -> [Suelta] {
        r.fotos.compactMap { f in
            let o = Almacen.archivo(r.id, f.id, "orig"), u = FileManager.default.temporaryDirectory.appendingPathComponent("suelta-" + UUID().uuidString)
            guard (try? FileManager.default.copyItem(at: o, to: u)) != nil else { return nil }
            var g = Foto(); g.fecha = f.fecha; g.raw = f.raw; g.propia = f.propia; g.ev = f.ev; g.flash = f.flash; g.recorte = f.recorte; g.focal = f.focal; g.distancia = f.distancia; return Suelta(url: u, foto: g)
        }
    }
    static func limpia(_ v: [Suelta]) { for s in v { try? FileManager.default.removeItem(at: s.url) } }
}
struct Sueltas: Identifiable { let id = UUID(); let fotos: [Suelta] }

struct PantallaSuelta: View {
    let fotos: [Suelta]
    var cierra: (UUID?) -> Void            // con el revelado que se acaba de encargar, si se ha encargado
    @AppStorage("peliSuelta") private var peli = "gold200"
    @AppStorage("camSuelta") private var cam = "compacta"
    @State private var cual = 0
    @State private var grande: Laboratorio.Preparada?
    @State private var chica: Laboratorio.Preparada?
    @State private var vista: UIImage?
    @State private var minis: [String: UIImage] = [:]
    @State private var mal = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { Suelta.limpia(fotos); cierra(nil) } label: { Image(systemName: "xmark").font(.system(size: 18, weight: .semibold)).frame(width: 48, height: 48) }.accessibilityLabel("Cerrar")
                Spacer(); Text(fotos.count == 1 ? "Revelar una foto" : "Revelar \(fotos.count) fotos").font(.system(size: 16, weight: .semibold)); Spacer()
                Color.clear.frame(width: 48, height: 48)
            }.padding(.horizontal, 6)
            Color.clear.overlay {
                if let vista { Image(uiImage: vista).resizable().aspectRatio(contentMode: .fit).accessibilityLabel("Prueba con \(Pelicula.de(peli).nombre)").accessibilityIdentifier("boceto") }
                else if mal { Text("Esta foto no se puede abrir.").font(.system(size: 16)) } else { ProgressView().tint(.white) }
            }.clipped()
            if fotos.count > 1 { varias }
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 1) { Text(Pelicula.de(peli).nombre).font(.titulo(24)); Text("Prueba rápida. El grano y el desenfoque salen al revelar.").font(.system(size: 15)).foregroundStyle(.white.opacity(0.7)) }.padding(.horizontal, 20)
                carretes
                HStack(spacing: 3) { ForEach(Camara.todas) { c in
                    Button { cam = c.id } label: { Text(c.nombre).font(.system(size: 15, weight: .semibold)).foregroundStyle(cam == c.id ? Color.tinta : .white).frame(maxWidth: .infinity, minHeight: 44).background(cam == c.id ? Color.white : .clear, in: RoundedRectangle(cornerRadius: 8)).contentShape(Rectangle()) }.buttonStyle(.plain).accessibilityAddTraits(cam == c.id ? .isSelected : [])
                } }.padding(3).background(Color.hex(0x2B2B2A), in: RoundedRectangle(cornerRadius: 10)).padding(.horizontal, 20)
                Button("Revelar con \(Pelicula.de(peli).corto)") { let id = Almacen.shared.sueltas(.de(peli), .de(cam), fotos.map { ($0.foto, $0.url) }); Suelta.limpia(fotos); cierra(id) }.buttonStyle(BotonLleno(fondo: .white, letra: .tinta)).disabled(mal).padding(.horizontal, 20)
            }.padding(.top, 12).padding(.bottom, 8)
        }
        .foregroundStyle(.white).background(Color.cuerpo.ignoresSafeArea()).preferredColorScheme(.dark)
        .onAppear { if !Pelicula.todas.contains(where: { $0.id == peli }) { peli = "gold200" } }
        .task(id: cual) { await abre() }
        .task(id: "\(peli) \(cam) \(grande == nil) \(cual)") { await prueba() }
        .task(id: "\(cam) \(chica == nil) \(cual)") { await tira() }
    }
    private var varias: some View {
        ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 6) { ForEach(Array(fotos.enumerated()), id: \.element.id) { i, s in
            Button { cual = i } label: { Copia(url: s.url, lado: 200, marca: 0).frame(width: 52, height: 52).clipShape(RoundedRectangle(cornerRadius: 3)).overlay(RoundedRectangle(cornerRadius: 3).stroke(.white, lineWidth: i == cual ? 2.5 : 0)) }.buttonStyle(.plain).accessibilityLabel("Foto \(i + 1)").accessibilityAddTraits(i == cual ? .isSelected : [])
        } }.padding(.horizontal, 20).padding(.vertical, 3) }.frame(height: 58).padding(.top, 8)
    }
    private var carretes: some View {
        ScrollViewReader { lector in
            ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 8) { ForEach(Pelicula.todas) { p in
                Button { withAnimation { peli = p.id } } label: {
                    VStack(spacing: 5) {
                        ZStack { p.fondo; if let i = minis[p.id] { Image(uiImage: i).resizable().aspectRatio(contentMode: .fill) } }.frame(width: 74, height: 74).clipShape(RoundedRectangle(cornerRadius: 4)).overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.hex(0xF2B45A), lineWidth: p.id == peli ? 3 : 0))
                        Text(p.corto).font(.system(size: 13, weight: .semibold)).foregroundStyle(p.id == peli ? Color.hex(0xF2B45A) : .white).lineLimit(1)
                    }.frame(width: 78).contentShape(Rectangle())
                }.buttonStyle(.plain).id(p.id).accessibilityLabel(p.nombre).accessibilityAddTraits(p.id == peli ? .isSelected : [])
            } }.padding(.horizontal, 20).padding(.vertical, 2) }
            .onAppear { lector.scrollTo(peli, anchor: .center) }
        }
    }

    private var focal: Double { fotos[cual].foto.focal ?? Camara.de(cam).antigua }
    private func abre() async {
        grande = nil; chica = nil; vista = nil; minis = [:]; mal = false
        let s = fotos[cual], f = focal
        let p = await CuartoOscuro.hazlo { (Laboratorio.prepara(s.url, s.foto, lado: 1000, focal: f), Laboratorio.prepara(s.url, s.foto, lado: 240, focal: f)) }
        guard !Task.isCancelled else { return }
        if let g = p.0 { grande = g; chica = p.1 } else { mal = true }
    }
    private func prueba() async {
        guard let g = grande else { return }
        let f = fotos[cual].foto, p = peli, c = cam
        let i = await CuartoOscuro.yaMismo { Laboratorio.boceto(g, f, pelicula: p, camara: c, lado: 1000).map { UIImage(cgImage: $0) } }
        if !Task.isCancelled, let i { vista = i }
    }
    private func tira() async {
        guard let g = chica else { return }
        let f = fotos[cual].foto, c = cam
        for p in Pelicula.todas {
            let i = await CuartoOscuro.hazlo { Laboratorio.boceto(g, f, pelicula: p.id, camara: c, lado: 240).map { UIImage(cgImage: $0) } }
            if Task.isCancelled { return }
            if let i { minis[p.id] = i }
        }
    }
}
