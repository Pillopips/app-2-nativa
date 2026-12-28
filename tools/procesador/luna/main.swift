import Foundation
// uso: luna W H entrada.rgba x y [valor[/tamaño[/resplandor]] tabla.rgba|- intensidad …]     dice dónde está la luna (la que ve sola; con x ≥ 0, la que hay donde se toca)
// y los números que recibe el sombreador con cada valor del control, tabla e intensidad
let a = CommandLine.arguments, w = Int(a[1])!, h = Int(a[2])!, tx = Float(a[4])!, ty = Float(a[5])!
let bytes = { (f: String) in [UInt8](try! Data(contentsOf: URL(fileURLWithPath: f))) }
let t0 = Date(), px = bytes(a[3])
guard let m = tx >= 0 ? Moon.at(rgba: px, width: w, height: h, tx: tx, ty: ty) : Moon.find(rgba: px, width: w, height: h) else { print("sin luna"); exit(0) }
print(m.x, m.y, m.r, m.ring, m.p2, m.p10, m.p50, m.p90, m.halo, Int(Date().timeIntervalSince(t0) * 1000), "ms")
var i = 6
while i + 2 < a.count {
    let t = a[i + 1] == "-" ? nil : bytes(a[i + 1]), mix = Float(a[i + 2])!
    let v = a[i].split(separator: "/").map { Float($0)! }
    print(m.numbers(m.fit(table: t, mix: mix), value: v[0], size: v.count > 1 ? v[1] : 0, glow: v.count > 2 ? v[2] : 0, table: t, mix: mix).map { "\($0)" }.joined(separator: " "))
    i += 3
}
