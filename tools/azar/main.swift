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
// los sombreadores de verdad de la app: la fuga de Efectos (develop) y la de una capa (capas), sobre una foto casi negra de 24 × 16
let j = try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[2]))) as! [String: Any]
func nums(_ k: String) -> [Float] { (j[k] as! [Any]).map { Float(truncating: $0 as! NSNumber) } }
func tex(_ w: Int, _ h: Int, _ t: MTLTextureType = .type2D) -> MTLTexture { let d = MTLTextureDescriptor(); d.textureType = t; d.width = w; d.height = h; d.pixelFormat = .rgba32Float; d.usage = [.shaderRead, .shaderWrite]; if t == .type2DArray { d.arrayLength = 6 }; return dev.makeTexture(descriptor: d)! }
let W = 24, H = 16, src = tex(W, H), nada = tex(1, 1), out = tex(W, H); var px = [Float](repeating: 0.02, count: W * H * 4); for i in 0..<(W * H) { px[i * 4 + 3] = 1 }
src.replace(region: MTLRegionMake2D(0, 0, W, H), mipmapLevel: 0, withBytes: px, bytesPerRow: W * 16)
func real(_ n: String, _ t: [MTLTexture], _ b: [[Float]]) -> Data {
    let p = try! dev.makeComputePipelineState(function: lib.makeFunction(name: n)!), c = q.makeCommandBuffer()!, k = c.makeComputeCommandEncoder()!; k.setComputePipelineState(p)
    for (i, x) in t.enumerated() { k.setTexture(x, index: i) }; for (i, x) in b.enumerated() { k.setBytes(x, length: x.count * 4, index: i) }
    k.dispatchThreads(MTLSize(width: W, height: H, depth: 1), threadsPerThreadgroup: MTLSize(width: 8, height: 8, depth: 1)); k.endEncoding(); c.commit(); c.waitUntilCompleted()
    var o = [Float](repeating: 0, count: W * H * 4); out.getBytes(&o, bytesPerRow: W * 16, from: MTLRegionMake2D(0, 0, W, H), mipmapLevel: 0); return o.withUnsafeBytes { Data($0) }
}
var P = nums("P"); let X = nums("X"), vacias = nums("LY"); var dv = Data(), cp = Data()
var dt = [src, src, tex(1, 1, .type3D), out, nada, nada, nada, nada, nada, tex(1, 1, .type2DArray)]; dt += [MTLTexture](repeating: nada, count: 7)
for j in 0..<24 {
    let s = Float((j * 417) % 9999 + 1); P[Int(nums("S")[0])] = s; dv += real("develop", dt, [P, X, nums("CRV"), vacias, nums("HB")])
    var l = vacias; l[0] = 1; l[4] = 1; l[5] = 1; l[6] = 0; l[7] = 1; l[20] = 6; l[21] = 20; l[22] = s; l[23] = 35; l[36] = 0.7
    var st = [Float](repeating: 0, count: 16); st[0] = 24; st[1] = 16; st[2] = 24; st[3] = 16; cp += real("capas", [src, nada, out, nada, nada, nada, nada, nada, nada], [P, st, l])
}
var g: [Float] = []; for j in 0..<240 { g.append(Float((j * 41) % 9999 + 1)) }
let x = corre("fijos", g, 240 * 160, MTLSize(width: 240, height: 1, depth: 1))
for (n, d) in [("AZAR", a), ("FUGA", f), ("FIJOS", x), ("DEVELOP", dv), ("CAPAS", cp)] { print("DATOS \(n)"); print(d.base64EncodedString(options: .lineLength76Characters)); print("DATOS-FIN") }
