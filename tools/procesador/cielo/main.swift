import Foundation
// uso: sky W H entrada.f32 salida.f32
let a = CommandLine.arguments, w = Int(a[1])!, h = Int(a[2])!
let d = try! Data(contentsOf: URL(fileURLWithPath: a[3]))
let px = d.withUnsafeBytes { Array($0.bindMemory(to: Float.self)) }
let t0 = Date()
guard let s = SkyFinder.find(px, w, h, subject: [], indoor: false) else { print("sin cielo"); exit(0) }
print(String(format: "%.0f ms horizonte %.3f luna %d", Date().timeIntervalSince(t0) * 1000, s.horizon, (0..<(w * h)).filter { s.moon[$0 * 4] > 0.5 }.count))
let out = s.loc + s.reach + s.moon
try! out.withUnsafeBufferPointer { Data(buffer: $0) }.write(to: URL(fileURLWithPath: a[4]))
