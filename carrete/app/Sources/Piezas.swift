import SwiftUI
import UIKit

// MARK: - El cartucho de 35 mm (dibujo propio, sin los logotipos de nadie)

struct Cartucho: View {
    let p: Pelicula
    var lengua = true          // el trozo de película que asoma
    var body: some View {
        GeometryReader { g in
            let h = g.size.height, w = h * 0.56
            HStack(alignment: .center, spacing: 0) {
                ZStack {
                    // eje
                    RoundedRectangle(cornerRadius: h * 0.012).fill(Color.hex(0x1B1B1B)).frame(width: w * 0.30, height: h)
                    // cuerpo
                    VStack(spacing: 0) {
                        tapa(w, h)
                        ZStack {
                            Rectangle().fill(p.fondo)
                            HStack(spacing: 0) { Rectangle().fill(p.franja).frame(width: w * 0.20); Spacer(minLength: 0) }
                            Text(p.corto).font(.titulo(h * 0.155)).lineLimit(1).minimumScaleFactor(0.5).foregroundStyle(p.letra)
                                .frame(width: h * 0.62, height: w * 0.42, alignment: .leading).rotationEffect(.degrees(-90)).offset(x: -w * 0.04)
                            Text("\(p.iso)").font(.titulo(h * 0.115)).foregroundStyle(p.letra).fixedSize().rotationEffect(.degrees(-90)).offset(x: w * 0.30, y: h * 0.20)
                            // la luz sobre la chapa, por la izquierda
                            LinearGradient(stops: [.init(color: .black.opacity(0.34), location: 0), .init(color: .white.opacity(0.26), location: 0.22), .init(color: .clear, location: 0.42), .init(color: .black.opacity(0.38), location: 1)], startPoint: .leading, endPoint: .trailing)
                        }.frame(width: w * 0.95, height: h * 0.74)
                        tapa(w, h)
                    }
                }.frame(width: w, height: h).zIndex(1)
                if lengua {
                    Pelicula35(huecos: 5).fill(Color.hex(0x4A2A1C), style: FillStyle(eoFill: true)).frame(width: w * 0.72, height: h * 0.70)
                        .overlay(LinearGradient(colors: [.black.opacity(0.45), .clear], startPoint: .leading, endPoint: .center).frame(height: h * 0.70)).offset(x: -w * 0.06)
                }
            }.frame(width: g.size.width, height: g.size.height)
        }
        .accessibilityElement(children: .ignore).accessibilityLabel("Carrete " + p.nombre)
    }
    private func tapa(_ w: CGFloat, _ h: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: h * 0.02).fill(LinearGradient(colors: [.hex(0x3A3A3A), .hex(0x8D8D8B), .hex(0x2A2A2A)], startPoint: .leading, endPoint: .trailing)).frame(width: w, height: h * 0.075)
    }
}
/// Tira de película con sus perforaciones.
struct Pelicula35: Shape {
    var huecos: Int
    func path(in r: CGRect) -> Path {
        var p = Path(); p.addRect(r)
        let paso = r.width / CGFloat(huecos), w = paso * 0.42, h = r.height * 0.075
        for i in 0..<huecos { for y in [r.minY + h * 0.7, r.maxY - h * 1.7] { p.addRoundedRect(in: CGRect(x: r.minX + paso * (CGFloat(i) + 0.29), y: y, width: w, height: h), cornerSize: CGSize(width: h * 0.25, height: h * 0.25)) } }
        return p
    }
}

// MARK: - Imágenes en disco, a su tamaño

final class Miniaturas {
    static let caja: NSCache<NSString, UIImage> = { let c = NSCache<NSString, UIImage>(); c.totalCostLimit = 160_000_000; return c }()
    static func lee(_ u: URL, _ lado: Int, _ marca: Int) async -> UIImage? {
        let k = "\(u.path)|\(lado)|\(marca)" as NSString
        if let i = caja.object(forKey: k) { return i }
        return await Task.detached(priority: .userInitiated) {
            guard let s = CGImageSourceCreateWithURL(u as CFURL, nil),
                  let c = CGImageSourceCreateThumbnailAtIndex(s, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: lado, kCGImageSourceCreateThumbnailWithTransform: true, kCGImageSourceShouldCacheImmediately: true] as [CFString: Any] as CFDictionary) else { return nil }
            let i = UIImage(cgImage: c); caja.setObject(i, forKey: k, cost: c.bytesPerRow * c.height); return i
        }.value
    }
}
struct Copia: View {
    let url: URL, lado: Int, marca: Int
    var llena = true
    @State private var im: UIImage?
    var body: some View {
        Color.clear.overlay { if let im { Image(uiImage: im).resizable().aspectRatio(contentMode: llena ? .fill : .fit) } }.clipped()
            .task(id: "\(url.path)\(marca)") { im = await Miniaturas.lee(url, lado, marca) }
    }
}

struct BotonLleno: ButtonStyle {
    var fondo = Color.tinta, letra = Color.white
    func makeBody(configuration c: Configuration) -> some View {
        c.label.font(.system(size: 17, weight: .semibold)).foregroundStyle(letra).frame(maxWidth: .infinity, minHeight: 52).background(fondo, in: RoundedRectangle(cornerRadius: 10)).opacity(c.isPressed ? 0.75 : 1)
    }
}
struct BotonRaya: ButtonStyle {
    func makeBody(configuration c: Configuration) -> some View {
        c.label.font(.system(size: 16, weight: .medium)).foregroundStyle(Color.tinta).frame(maxWidth: .infinity, minHeight: 48).overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.tinta.opacity(0.35), lineWidth: 1)).contentShape(Rectangle()).opacity(c.isPressed ? 0.6 : 1)
    }
}
