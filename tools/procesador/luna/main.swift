import Foundation
// uso: luna W H entrada.rgba [tabla.rgba …]     dice dónde está la luna y los ocho números de cada tabla
let a = CommandLine.arguments, w = Int(a[1])!, h = Int(a[2])!
let bytes = { (f: String) in [UInt8](try! Data(contentsOf: URL(fileURLWithPath: f))) }
let t0 = Date()
guard let m = Moon.find(rgba: bytes(a[3]), width: w, height: h) else { print("sin luna"); exit(0) }
print(m.x, m.y, m.r, m.ring, m.p2, m.p10, m.p50, m.p90, Int(Date().timeIntervalSince(t0) * 1000), "ms")
for f in a.dropFirst(4) { print(m.fit(table: bytes(f)).map { "\($0)" }.joined(separator: " ")) }
