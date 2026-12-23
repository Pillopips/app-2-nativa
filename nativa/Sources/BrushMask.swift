import Compression
import Foundation
import Metal

/// Pincel (como en la web): máscara con signo por píxel (−1 oscurecer … +1 aclarar) más una zona de piel (0…1), de hasta 2048 px en el
/// lado largo y en el sistema de la foto ORIGINAL (no gira ni se recorta: los trazos siguen a la foto aunque cambie el recorte).
/// Cada trazo guarda las losas de 64×64 que tocó (antes y después) para deshacerlo dentro del historial.
final class BrushMask {
    static let long = 2048, tile = 64

    let w: Int, h: Int
    private(set) var f: [Float]
    private(set) var s: [Float]
    private var bytes: [UInt8]               // RGBA8: R = aclarar, G = oscurecer, B = piel
    private(set) var any = false
    private(set) var anyS = false
    private var dirty0 = Int.max, dirty1 = -1
    private var tex: MTLTexture?
    private let lock = NSLock()

    struct Tile { let x0, y0, x1, y1: Int; var before: [Float]; var after: [Float] = [] }
    struct Patch { var tiles: [Tile] }

    init(photoW: Int, photoH: Int) {
        let k = min(1, Double(BrushMask.long) / Double(max(photoW, photoH)))
        w = max(1, Int((Double(photoW) * k).rounded())); h = max(1, Int((Double(photoH) * k).rounded()))
        f = [Float](repeating: 0, count: w * h)
        s = [Float](repeating: 0, count: w * h)
        bytes = [UInt8](repeating: 0, count: w * h * 4)
        for i in 0..<(w * h) { bytes[i * 4 + 3] = 255 }
        dirty0 = 0; dirty1 = h - 1
    }

    // MARK: píxeles

    @inline(__always) private func set(_ i: Int, _ v: Float, _ k: Float) {
        f[i] = v; s[i] = k
        let p = i * 4
        bytes[p] = v > 0 ? UInt8(min(255, (v * 255).rounded())) : 0
        bytes[p + 1] = v < 0 ? UInt8(min(255, (-v * 255).rounded())) : 0
        bytes[p + 2] = UInt8(min(255, max(0, (k * 255).rounded())))
    }

    private func markDirty(_ y0: Int, _ y1: Int) {
        dirty0 = min(dirty0, y0); dirty1 = max(dirty1, y1)
    }

    func scan() {
        var a = false, b = false
        for i in 0..<f.count {
            if !a && abs(f[i]) > 0.002 { a = true }
            if !b && s[i] > 0.002 { b = true }
            if a && b { break }
        }
        anyS = b; any = a || b
    }

    // MARK: losas (para deshacer)

    private func grab(_ x0: Int, _ y0: Int, _ x1: Int, _ y1: Int) -> [Float] {
        let tw = x1 - x0, n = tw * (y1 - y0)
        var b = [Float](repeating: 0, count: 2 * n)
        for y in y0..<y1 {
            for x in x0..<x1 {
                let k = (y - y0) * tw + (x - x0)
                b[k] = f[y * w + x]; b[n + k] = s[y * w + x]
            }
        }
        return b
    }

    func tileCopy(_ tx: Int, _ ty: Int) -> Tile {
        let t = BrushMask.tile
        let x0 = tx * t, y0 = ty * t, x1 = min(w, x0 + t), y1 = min(h, y0 + t)
        return Tile(x0: x0, y0: y0, x1: x1, y1: y1, before: grab(x0, y0, x1, y1))
    }

    func apply(_ t: Tile, _ arr: [Float]) {
        let tw = t.x1 - t.x0, n = tw * (t.y1 - t.y0)
        guard arr.count == 2 * n else { return }
        for y in t.y0..<t.y1 { for x in t.x0..<t.x1 { let k = (y - t.y0) * tw + (x - t.x0); set(y * w + x, arr[k], arr[n + k]) } }
        markDirty(t.y0, t.y1 - 1)
    }

    func applyPatch(_ p: Patch, after: Bool) {
        lock.lock(); defer { lock.unlock() }
        for t in p.tiles { apply(t, after ? t.after : t.before) }
        scan()
    }

    /// Vacía la máscara; devuelve el parche para deshacer (nil si ya estaba vacía).
    func clearPatch() -> Patch? {
        lock.lock(); defer { lock.unlock() }
        guard any else { return nil }
        var tiles: [Tile] = []
        let T = BrushMask.tile
        for ty in 0..<((h + T - 1) / T) {
            for tx in 0..<((w + T - 1) / T) {
                var t = tileCopy(tx, ty)
                guard t.before.contains(where: { $0 != 0 }) else { continue }
                t.after = [Float](repeating: 0, count: t.before.count)
                apply(t, t.after)
                tiles.append(t)
            }
        }
        any = false; anyS = false
        return Patch(tiles: tiles)
    }

    // MARK: trazo

    enum Mode: String { case light, dark, skin, erase }

    final class Stroke {
        var tiles: [Int: Tile] = [:]
        var cov: [Int: [Float]] = [:]          // cobertura del trazo por losa (0…1)
        var side: [Int: [UInt8]] = [:]         // lo mismo según el lado por el que pasó el pincel (8 lados por píxel, y cuál de ellos es el mayor)
        var straight: [Float] = []             // lo que una pasada recta deja a los lados, según lo que deja de frente
        var last: (Double, Double)
        var carry = 0.0
        var n = 1
        let R: Double
        let a: Double
        init(last: (Double, Double), R: Double, a: Double) { self.last = last; self.R = R; self.a = a }
    }

    struct Brush { var mode: Mode; var soft: Double; var flow: Double; var op: Double }

    static func spacing(_ R: Double) -> Double { max(0.6, 0.08 * R) }
    static func alpha(_ R: Double, flow: Double) -> Double { 1 - pow(1 - min(0.97, flow), spacing(R) / (2 * R)) }

    /// Con una pasada recta, un píxel que recibe `i / 255` de frente recibe esto (0…255) en diagonal, por delante y por detrás.
    private static func straightSides(_ feather: Double) -> [Float] {
        func w(_ d: Double) -> Double { let t = min(1, max(0, (1 - d) / feather)); return t * t * (3 - 2 * t) }
        var out = [Float](repeating: 0, count: 256), d = 1.0
        for i in 0..<256 {
            while d > 0, w(d) < Double(i) / 255 { d -= 0.002 }
            out[i] = Float(w(2.55 * max(0, d)) * 255 + 6)
        }
        return out
    }

    private func touch(_ S: Stroke, _ x0: Int, _ y0: Int, _ x1: Int, _ y1: Int) {
        let T = BrushMask.tile
        for ty in (y0 / T)...((y1 - 1) / T) {
            for tx in (x0 / T)...((x1 - 1) / T) {
                let key = ty * 8192 + tx
                if S.tiles[key] == nil { S.tiles[key] = tileCopy(tx, ty) }
            }
        }
    }

    /// Un toque del pincel. Cada trazo lleva su «cobertura» (lo más cerca del centro que ha pasado el pincel por cada píxel):
    /// el píxel queda en (valor al empezar el trazo) → (destino) × opacidad × cobertura. Así un trazo es suave y uniforme
    /// (repasar dentro del mismo trazo no lo va oscureciendo a manchas) y los trazos nuevos se suman poco a poco, como en VSCO.
    /// Al rellenar un cielo en zigzag, entre dos pasadas vecinas se suma lo que llega por cada lado: si no, quedaban franjas de luz.
    func stamp(_ S: Stroke, _ cx: Double, _ cy: Double, _ R: Double, _ a: Double, _ b: Brush) {
        lock.lock(); defer { lock.unlock() }
        let x0 = max(0, Int(floor(cx - R))), x1 = min(w, Int(ceil(cx + R)) + 1)
        let y0 = max(0, Int(floor(cy - R))), y1 = min(h, Int(ceil(cy + R)) + 1)
        guard x1 > x0, y1 > y0 else { return }
        touch(S, x0, y0, x1, y1)
        let feather = max(0.02, b.soft * 0.98, 1.2 / R), R2 = R * R
        let op = Float(min(1, max(0, b.op)))
        let T = BrushMask.tile
        if S.straight.isEmpty { S.straight = BrushMask.straightSides(feather) }
        let straight = S.straight
        for ty in (y0 / T)...((y1 - 1) / T) {
            for tx in (x0 / T)...((x1 - 1) / T) {
                let key = ty * 8192 + tx
                guard let tl = S.tiles[key] else { continue }
                let tw = tl.x1 - tl.x0, tn = tw * (tl.y1 - tl.y0)
                var cv = S.cov.removeValue(forKey: key) ?? [Float](repeating: 0, count: tn)
                var sd = S.side.removeValue(forKey: key) ?? [UInt8](repeating: 0, count: tn * 9)
                let ya = max(y0, tl.y0), yb = min(y1, tl.y1), xa = max(x0, tl.x0), xb = min(x1, tl.x1)
                if ya < yb && xa < xb {
                    cv.withUnsafeMutableBufferPointer { cv in sd.withUnsafeMutableBufferPointer { sd in tl.before.withUnsafeBufferPointer { before in
                        for y in ya..<yb {
                            let dy = Double(y) + 0.5 - cy, dy2 = dy * dy
                            if dy2 >= R2 { continue }
                            for x in xa..<xb {
                                let dx = Double(x) + 0.5 - cx, d2 = dx * dx + dy2
                                if d2 >= R2 { continue }
                                let q = (y - tl.y0) * tw + (x - tl.x0)
                                if cv[q] >= 1 { continue }
                                var t = (1 - d2.squareRoot() / R) / feather
                                if t > 1 { t = 1 }
                                let wg = Float(t * t * (3 - 2 * t))
                                // de qué lado queda el píxel: 0 derecha, 2 abajo, 4 izquierda, 6 arriba y las diagonales entre medias
                                let ax = abs(dx), ay = abs(dy), k: Int
                                if ay < 0.4142 * ax { k = dx > 0 ? 0 : 4 }
                                else if ax < 0.4142 * ay { k = dy > 0 ? 2 : 6 }
                                else if dy > 0 { k = dx > 0 ? 1 : 3 }
                                else { k = dx > 0 ? 7 : 5 }
                                let o = q * 9, w8 = UInt8(wg * 255 + 0.5)
                                if w8 > sd[o + k] {
                                    sd[o + k] = w8
                                    if w8 > sd[o + Int(sd[o + 8])] { sd[o + 8] = UInt8(k) }
                                } else if wg <= cv[q] { continue }
                                // lo que llega por el lado más cercano, por el de enfrente y, en las esquinas del zigzag, por los otros dos
                                // (menos lo que ya deja ahí una pasada recta)
                                let top = Int(sd[o + 8])
                                let both = Float(sd[o + top]) + Float(sd[o + (top + 4) & 7])
                                let turn = max(0, Float(min(sd[o + (top + 2) & 7], sd[o + (top + 6) & 7])) - straight[Int(sd[o + top])])
                                let cw = min(1, max(wg, (both + turn) / 255))
                                if cw <= cv[q] { continue }
                                cv[q] = cw
                                let c = op * cw
                                let v0 = before[q], k0 = before[tn + q]
                                let i = y * w + x
                                var nv = f[i], nk = s[i]
                                switch b.mode {
                                case .light: nv = v0 + (1 - v0) * c
                                case .dark: nv = v0 + (-1 - v0) * c
                                case .skin: nk = k0 + (1 - k0) * c
                                case .erase: nv = v0 * (1 - c); nk = k0 * (1 - c)
                                }
                                set(i, nv, nk)
                            }
                        }
                    } } }
                }
                S.cov[key] = cv
                S.side[key] = sd
            }
        }
        if b.mode != .erase { any = true }
        if b.mode == .skin { anyS = true }
        markDirty(y0, y1 - 1)
    }

    func strokeTo(_ S: Stroke, _ p: (Double, Double), _ b: Brush) {
        let sp = BrushMask.spacing(S.R), dx = p.0 - S.last.0, dy = p.1 - S.last.1, len = (dx * dx + dy * dy).squareRoot()
        guard len > 1e-6 else { return }
        var t = sp - S.carry
        while t <= len {
            stamp(S, S.last.0 + dx * t / len, S.last.1 + dy * t / len, S.R, S.a, b)
            S.n += 1; t += sp
        }
        S.carry = len - (t - sp); S.last = p
    }

    /// Termina el trazo: devuelve el parche (antes / después) para el historial.
    func end(_ S: Stroke, _ b: Brush) -> Patch {
        lock.lock(); defer { lock.unlock() }
        var tiles = Array(S.tiles.values)
        for j in tiles.indices { tiles[j].after = grab(tiles[j].x0, tiles[j].y0, tiles[j].x1, tiles[j].y1) }
        scan()
        return Patch(tiles: tiles)
    }

    func cancel(_ S: Stroke) {
        lock.lock(); defer { lock.unlock() }
        for t in S.tiles.values { apply(t, t.before) }
        scan()
    }

    // MARK: textura para el sombreador

    func texture(device: MTLDevice) -> MTLTexture? {
        lock.lock(); defer { lock.unlock() }
        if tex == nil {
            let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: w, height: h, mipmapped: false)
            d.usage = [.shaderRead]
            d.storageMode = .shared
            tex = device.makeTexture(descriptor: d)
            dirty0 = 0; dirty1 = h - 1
        }
        if let t = tex, dirty1 >= dirty0 {
            let y0 = max(0, dirty0), y1 = min(h - 1, dirty1)
            bytes.withUnsafeBytes { raw in
                t.replace(region: MTLRegionMake2D(0, y0, w, y1 - y0 + 1), mipmapLevel: 0,
                          withBytes: raw.baseAddress!.advanced(by: y0 * w * 4), bytesPerRow: w * 4)
            }
            dirty0 = Int.max; dirty1 = -1
        }
        return tex
    }

    // MARK: guardar (tono con signo + piel, 1 byte cada uno, comprimido)

    func pack() -> Data? {
        lock.lock(); defer { lock.unlock() }
        guard any else { return nil }
        var raw = Data(count: 2 * w * h)
        raw.withUnsafeMutableBytes { (p: UnsafeMutableRawBufferPointer) in
            let b = p.bindMemory(to: UInt8.self)
            for i in 0..<(w * h) {
                b[i] = UInt8(bitPattern: Int8(max(-127, min(127, (f[i] * 127).rounded()))))
                b[w * h + i] = UInt8(min(255, max(0, (s[i] * 255).rounded())))
            }
        }
        guard let z = BrushMask.compress(raw) else { return nil }
        var out = Data("PMSK".utf8)
        var ww = UInt32(w).littleEndian, hh = UInt32(h).littleEndian
        out.append(Data(bytes: &ww, count: 4)); out.append(Data(bytes: &hh, count: 4))
        out.append(z)
        return out
    }

    static func unpack(_ d: Data, photoW: Int, photoH: Int) -> BrushMask? {
        guard d.count > 12, d.prefix(4) == Data("PMSK".utf8) else { return nil }
        let w = Int(d.subdata(in: 4..<8).withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }.littleEndian)
        let h = Int(d.subdata(in: 8..<12).withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }.littleEndian)
        let m = BrushMask(photoW: photoW, photoH: photoH)
        guard m.w == w, m.h == h, let raw = decompress(d.subdata(in: 12..<d.count), size: 2 * w * h), raw.count == 2 * w * h else { return nil }
        raw.withUnsafeBytes { (p: UnsafeRawBufferPointer) in
            let b = p.bindMemory(to: UInt8.self)
            for i in 0..<(w * h) { m.set(i, Float(Int8(bitPattern: b[i])) / 127, Float(b[w * h + i]) / 255) }
        }
        m.scan()
        m.dirty0 = 0; m.dirty1 = h - 1
        return m
    }

    private static func compress(_ d: Data) -> Data? {
        let cap = d.count + 1024
        var out = Data(count: cap)
        let n = out.withUnsafeMutableBytes { (o: UnsafeMutableRawBufferPointer) in
            d.withUnsafeBytes { (i: UnsafeRawBufferPointer) in
                compression_encode_buffer(o.bindMemory(to: UInt8.self).baseAddress!, cap, i.bindMemory(to: UInt8.self).baseAddress!, d.count, nil, COMPRESSION_ZLIB)
            }
        }
        guard n > 0 else { return nil }
        return out.prefix(n)
    }

    private static func decompress(_ d: Data, size: Int) -> Data? {
        var out = Data(count: size)
        let n = out.withUnsafeMutableBytes { (o: UnsafeMutableRawBufferPointer) in
            d.withUnsafeBytes { (i: UnsafeRawBufferPointer) in
                compression_decode_buffer(o.bindMemory(to: UInt8.self).baseAddress!, size, i.bindMemory(to: UInt8.self).baseAddress!, d.count, nil, COMPRESSION_ZLIB)
            }
        }
        return n == size ? out : nil
    }
}
