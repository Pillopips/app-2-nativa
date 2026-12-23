// Pasa fotos por el motor COMPLETO de la app (DevelopSession, con todos los deslizadores) en un Mac, sin iPhone.
// uso: prueba <carpeta de fotos> <carpeta de salida>   (los recursos y default.metallib van junto al ejecutable)
import CoreImage
import Foundation
import ImageIO
import Metal
import UniformTypeIdentifiers

let args = CommandLine.arguments
let inDir = URL(fileURLWithPath: args[1]), outDir = URL(fileURLWithPath: args[2])
let eng = ImageEngine.shared
print("GPU:", eng.device.name, "· error:", eng.initError ?? "ninguno", "· filtros:", FilterLibrary.shared.filters.count, "· Dream:", UIData.dreamLooks.count)
let srgb = CGColorSpace(name: CGColorSpace.sRGB)!

func cg(_ c: CIImage) -> CGImage? {
    let k = 330 / c.extent.height
    return eng.context.createCGImage(c.transformed(by: CGAffineTransform(scaleX: k, y: k)), from: CGRect(x: 0, y: 0, width: (c.extent.width * k).rounded(.down), height: 330),
                                     format: .RGBA8, colorSpace: srgb)
}
func sheet(_ rows: [[CGImage]], _ name: String) {
    let W = rows.map { $0.reduce(0) { $0 + $1.width + 4 } }.max() ?? 1, H = rows.count * 334
    let c = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: srgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    for (j, r) in rows.enumerated() {
        var x = 0
        for im in r { c.draw(im, in: CGRect(x: x, y: H - (j + 1) * 334, width: im.width, height: im.height)); x += im.width + 4 }
    }
    let d = CGImageDestinationCreateWithURL(outDir.appendingPathComponent(name + ".jpg") as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(d, c.makeImage()!, [kCGImageDestinationLossyCompressionQuality: 0.7] as CFDictionary)
    CGImageDestinationFinalize(d)
}

var sessions: [(String, DevelopSession)] = []
for f in try FileManager.default.contentsOfDirectory(at: inDir, includingPropertiesForKeys: nil).sorted(by: { $0.path < $1.path }) {
    guard let d = try? Data(contentsOf: f), let im = CIImage(data: d, options: [.applyOrientationProperty: true]), let s = DevelopSession(image: im) else { print("no abre", f.lastPathComponent); continue }
    let n = f.deletingPathExtension().lastPathComponent
    sessions.append((n, s))
    if n == "mesa" || n == "gato" {        // la misma foto a oscuras (interior de noche)
        let g = im.applyingFilter("CIExposureAdjust", parameters: ["inputEV": -3.2])
        if let c = eng.context.createCGImage(g, from: g.extent), let d = DevelopSession(image: CIImage(cgImage: c)) { sessions.append((n + "-oscura", d)) }
    }
}
func edit(_ fid: String, _ f: (inout Edit) -> Void = { _ in }) -> Edit {
    var e = Edit(); e.filterId = fid; e.fxSharp = StyleFXKind.startSharp(fid); f(&e); return e
}
var fails = 0
func run(_ s: DevelopSession, _ e: Edit) -> CGImage? {
    do { return cg(try s.preview(e)) } catch { print("ERROR", error.localizedDescription); fails += 1; return nil }
}
let only = { (n: [String]) in sessions.filter { n.contains($0.0) } }
func check(_ t: String, _ ok: Bool) { print(ok ? "BIEN" : "MAL", t); if !ok { fails += 1 } }
/// Diferencia media entre dos resultados (0…255).
func diff(_ a: CIImage, _ b: CIImage) -> Float {
    func px(_ c: CIImage) -> [UInt8] {
        let k = 200 / max(c.extent.width, c.extent.height), w = Int(c.extent.width * k), h = Int(c.extent.height * k)
        var o = [UInt8](repeating: 0, count: w * h * 4)
        eng.context.render(c.transformed(by: CGAffineTransform(scaleX: k, y: k)), toBitmap: &o, rowBytes: w * 4, bounds: CGRect(x: 0, y: 0, width: w, height: h), format: .RGBA8, colorSpace: srgb)
        return o
    }
    let x = px(a), y = px(b)
    guard x.count == y.count, !x.isEmpty else { return 999 }
    return zip(x, y).reduce(Float(0)) { $0 + abs(Float($1.0) - Float($1.1)) } / Float(x.count)
}
func layer(_ L: Layer, _ op: Float, _ mix: Int = 0) -> Layer { var l = L; l.op = op; l.blend = mix; return l }

func row(_ s: DevelopSession, _ es: [Edit]) -> [CGImage] { es.compactMap { run(s, $0) } }

// 1. Dream: normal, sin desenfoque, sin ruido, el doble de ruido, sujeto nítido, silueta y las otras cinco paletas
var dreams: [Edit] = [Edit(), edit("fx:dream2"), edit("fx:dream2") { $0.fxBlur = 0 }, edit("fx:dream2") { $0.fxGrain = 0 }, edit("fx:dream2") { $0.fxGrain = 2 },
                      edit("fx:dream2-sujeto"), edit("fx:dream2") { $0.fxSil = 1 }, edit("fx:dream"), edit("fx:dream") { $0.fxBlur = 0 }, edit("fx:dream") { $0.fxGrain = 0 }, edit("fx:dream-sujeto")]
for k in 1...5 { dreams.append(edit("fx:dream2") { $0.fxPal = k }) }
sheet(sessions.map { row($0.1, dreams) }, "A-dream")
// 2. Impreso 70: la luna y las estrellas a la vista
var prints: [Edit] = [Edit(), edit("fx:impreso"), edit("fx:impreso-rosa")]
for k in [0, 2, 3] { prints.append(edit("fx:impreso-arcoiris") { $0.fxPal = k }) }
sheet(only(["luna1", "luna2", "luna3", "luna4", "luna5", "atardecer", "sol", "arbol", "corredor", "shibuya"]).map { row($0.1, prints) }, "B-impreso")
// 3. Looks de cámara: el de antes y el de ahora
var cams: [(String, LookDef)] = []
for (k, l) in LookLibrary.all { for d in l where d.t != nil { cams.append((k, d)) } }
cams.sort { $0.1.name < $1.1.name }
var pairs: [Edit] = [Edit()]
for (k, l) in cams { pairs.append(edit(LookLibrary.id(k, l.title))); pairs.append(edit(LookLibrary.id(k, l.name))) }
sheet(only(["retrato", "mesa", "fiesta1", "fiesta2", "shibuya", "gato", "sol"]).map { row($0.1, pairs) }, "C-camara")
// 4. Capas: Dream encima al 50 % con cada mezcla, otra foto, fuga, polvo, y dos capas con marco
let first = FilterLibrary.shared.filters.first?.id
try? FileManager.default.createDirectory(at: LayerImages.shared.dir, withIntermediateDirectories: true)
if let other = only(["luna1", "atardecer"]).first?.1, let jpg = try? other.exportSDR(Edit(), quality: 0.9), let img = LayerImages.shared.store(jpg) {
    var stacks: [[Layer]] = [[]]
    for m in Layer.mixes { stacks.append([layer(.filter("fx:dream2"), 0.5, m.0)]) }
    stacks += [[.photo(img: img)], [.leak()], [.dust()]]
    var es: [Edit] = stacks.map { l in var e = Edit(); e.filterId = first; e.layers = l; return e }
    var framed = Edit()
    framed.filterId = first; framed.layers = [layer(.filter("fx:impreso-arcoiris"), 0.4), .leak()]
    framed[P.frStyle] = 1; framed[P.frFit] = 2; framed[P.frLum] = 1
    es.append(framed)
    sheet(only(["retrato", "sol", "shibuya", "gato"]).map { row($0.1, es) }, "D-capas")
}
for (n, s) in only(["retrato", "shibuya"]) {
    var direct = edit("fx:dream2"); direct.fxGrain = 1
    var cap = Edit(); cap.layers = [layer(.filter("fx:dream2"), 1)]
    if let a = try? s.preview(direct), let b = try? s.preview(cap) { check("\(n): una capa al 100 % es igual que elegir ese preajuste (\(diff(a, b)))", diff(a, b) < 1.2) }
    var hidden = Edit(); hidden.layers = [layer(.filter("fx:dream2"), 0.7)]; hidden.layers[0].vis = false
    if let a = try? s.preview(Edit()), let b = try? s.preview(hidden) { check("\(n): una capa oculta no cambia nada (\(diff(a, b)))", diff(a, b) < 0.6) }
    var full = edit("fx:dream2"); full.layers = [layer(.filter(first), 0.5), .leak()]
    let t0 = Date()
    let j = try? s.exportSDR(full), t1 = Date(), h = try? s.exportHDR(full)
    check(String(format: "%@: exporta con capas · JPG %.1f MB en %.1f s · HDR %.1f MB en %.1f s", n, Double(j?.count ?? 0) / 1e6, t1.timeIntervalSince(t0), Double(h?.count ?? 0) / 1e6, Date().timeIntervalSince(t1)), j != nil && h != nil)
    // tiempo de la vista previa: con la capa ya revelada, mover la opacidad tiene que ir suelto
    var m = full
    _ = try? s.preview(m)
    let t2 = Date()
    for k in 0..<10 { m.layers[0].op = Float(k) / 10; _ = try? s.preview(m) }
    print(String(format: "%@: mover la opacidad, %.0f ms por imagen", n, Date().timeIntervalSince(t2) * 100))
}
// 5. Lo guardado no se pierde: capas, ruido y looks retirados
do {
    var e = edit("fx:dream2"); e.fxGrain = 0.4; e.layers = [layer(.filter("look:film:Portra 400"), 0.3, 4), .leak(), .dust()]
    let back = try JSONDecoder().decode(Edit.self, from: JSONEncoder().encode(e))
    check("una edición con capas y ruido se guarda y se lee igual", back == e)
    check("los Dream antiguos ya no se ofrecen", LookLibrary.current("look:dream:Neón") == nil && !PresetCatalog.groups("dream").flatMap { $0.entries }.contains { ($0.fid ?? "").hasPrefix("look:dream:") })
    check("pero una foto que lleva uno lo conserva", LookLibrary.look(for: "look:dream:Neón") != nil && LookLibrary.current("look:dream:Neón") == nil)
    check("Dream sigue siendo el de siempre", StyleFXKind.from("fx:dream") == .dream && LookLibrary.current("fx:dream") == "fx:dream" && LookLibrary.displayName("fx:dream") == "Dream" && StyleFXKind.entries[0].0 == "fx:dream")
    for (k, l) in cams { check("«\(l.title)» de antes sigue estando", LookLibrary.look(for: LookLibrary.id(k, l.title))?.old == true && LookLibrary.current(LookLibrary.id(k, l.title)) == LookLibrary.id(k, l.name)) }
}
// 6. La luna: en qué fotos la ve y cómo queda con los filtros (0.42)
/// Brillo de la luna en un resultado: lo oscuro, lo medio y lo claro.
func moonLight(_ c: CIImage, _ m: Moon) -> (Float, Float, Float)? {
    let k = 1024 / max(c.extent.width, c.extent.height), w = Int(c.extent.width * k), h = Int(c.extent.height * k)
    guard let px = eng.pixels(c, w, h) else { return nil }
    var v: [Float] = []
    let r = m.r * Float(max(w, h)) - 1
    for y in 0..<h { for x in 0..<w {
        let dx = Float(x) + 0.5 - m.x * Float(w), dy = Float(y) + 0.5 - m.y * Float(h), i = (y * w + x) * 4
        if dx * dx + dy * dy < r * r { v.append((0.2126 * Float(px[i]) + 0.7152 * Float(px[i + 1]) + 0.0722 * Float(px[i + 2])) / 255) }
    } }
    v.sort()
    return v.count < 9 ? nil : (v[v.count / 10], v[v.count / 2], v[v.count * 9 / 10])
}
for (n, s) in sessions {
    let t0 = Date()
    guard let m = s.findMoon() else { print("LUNA", n, "no"); continue }
    print(String(format: "LUNA %@ sí en %.3f,%.3f r=%.4f brillo %.2f relieve %.2f cielo %.2f · %.0f ms", n, m.x, m.y, m.r, m.p50, m.p90 - m.p10, m.ring, Date().timeIntervalSince(t0) * 1000))
    guard let a = try? s.preview(Edit()), let o = moonLight(a, m) else { continue }
    var up = 0, flat = 0, all = 0
    for f in FilterLibrary.shared.filters {
        guard let b = try? s.preview(edit(f.id)), let q = moonLight(b, m) else { continue }
        all += 1
        if q.1 > o.1 + 0.05 { up += 1 }
        if q.2 - q.0 < 0.5 * (o.2 - o.0) { flat += 1 }
    }
    print("LUNA", n, "con", all, "filtros: más clara que en la foto en", up, "· con menos de la mitad del relieve en", flat)
}
print("orden:", sessions.map { $0.0 }.joined(separator: ", "))
print("fallos:", fails)
exit(fails == 0 ? 0 : 4)
