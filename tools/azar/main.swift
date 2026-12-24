import Foundation
import Metal
let dev = MTLCreateSystemDefaultDevice()!, q = dev.makeCommandQueue()!
print("GPU:", dev.name)
let lib = try! dev.makeLibrary(URL: URL(fileURLWithPath: CommandLine.arguments[1]))
func corre(_ n: String, _ e: [Float], _ bytes: Int, _ tam: MTLSize) -> Data {
    let p = try! dev.makeComputePipelineState(function: lib.makeFunction(name: n)!), o = dev.makeBuffer(length: bytes)!, i = dev.makeBuffer(bytes: e, length: e.count * 4)!
    let c = q.makeCommandBuffer()!, k = c.makeComputeCommandEncoder()!
    k.setComputePipelineState(p); k.setBuffer(i, offset: 0, index: 0); k.setBuffer(o, offset: 0, index: 1)
    k.dispatchThreads(tam, threadsPerThreadgroup: MTLSize(width: 8, height: 1, depth: 1)); k.endEncoding(); c.commit(); c.waitUntilCompleted()
    return Data(bytes: o.contents(), count: bytes)
}
// semillas repartidas entre 1 y 9999; claves: 1, 2…13 (+10, +20) y 91, 92
var e: [Float] = []
for j in 0..<240 { let s = Float((j * 41) % 9999 + 1); for k in 1...33 { e += [s + 1, Float(k)] }; e += [s, 91, s, 92] }
let a = corre("azar", e, e.count * 2, MTLSize(width: e.count / 2, height: 1, depth: 1))
var f = Data()
for j in 0..<24 { f += corre("fuga", [0.7, 20, 35, Float((j * 417) % 9999 + 1), 6], 24 * 16 * 12, MTLSize(width: 24, height: 16, depth: 1)) }
for t in 0..<6 { f += corre("fuga", [0.7, 20, 35, 1234, Float(t)], 24 * 16 * 12, MTLSize(width: 24, height: 16, depth: 1)) }
for (n, d) in [("AZAR", a), ("FUGA", f)] { print("DATOS \(n)"); print(d.base64EncodedString(options: .lineLength76Characters)); print("DATOS-FIN") }
