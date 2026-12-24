import Foundation
// pincel ancho alto trazos.txt salida.f32      (cada línea: L o D, radio y los puntos x y …, en píxeles de la máscara)
let a = CommandLine.arguments, m = BrushMask(photoW: Int(a[1])!, photoH: Int(a[2])!)
for l in try! String(contentsOfFile: a[3], encoding: .utf8).split(separator: "\n") {
    let c = l.split(separator: " "), n = c.dropFirst().map { Double($0)! }, b = BrushMask.Brush(mode: c[0] == "L" ? .light : .dark, soft: 1, flow: 0.5, op: Double(Float(0.2)))
    let s = BrushMask.Stroke(last: (n[1], n[2]), R: max(0.8, n[0]), a: 1); m.stamp(s, n[1], n[2], s.R, 1, b)
    var i = 3; while i + 1 < n.count { m.strokeTo(s, (n[i], n[i + 1]), b); i += 2 }
    _ = m.end(s, b)
}
try! m.f.withUnsafeBytes { Data($0) }.write(to: URL(fileURLWithPath: a[4]))
