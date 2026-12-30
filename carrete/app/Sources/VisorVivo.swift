import AVFoundation
import Metal
import QuartzCore
import SwiftUI

// MARK: - El carrete en el visor

/// Lo que se ha aprendido de este iPhone: cómo cambia él la luz al enseñarla. Sale de comparar el visor con el RAW de cada foto, se queda en el teléfono y no va a ninguna parte.
enum Afinado {
    struct Muestra { var rgb: [Float]; var w: Int; var h: Int; var blanco: [Float]; var lente: String }
    private static let llave = NSLock()
    private static var muestras: [UUID: Muestra] = [:], orden: [UUID] = []
    static func guarda(_ id: UUID, _ m: Muestra) { llave.lock(); muestras[id] = m; orden.append(id); if orden.count > 6 { muestras[orden.removeFirst()] = nil }; llave.unlock() }
    private static func saca(_ id: UUID) -> Muestra? { llave.lock(); defer { llave.unlock() }; return muestras.removeValue(forKey: id) }

    static func cocina(_ lente: String) -> CarreteCocina {
        var c = CarreteCocina(); carrete_cocina_serie(&c)
        if let d = UserDefaults.standard.data(forKey: "visor-" + lente), d.count == MemoryLayout<CarreteCocina>.size { _ = withUnsafeMutableBytes(of: &c) { d.copyBytes(to: $0) } }
        return c
    }
    static func veces(_ lente: String) -> Int { UserDefaults.standard.integer(forKey: "visor-n-" + lente) }
    static var fotos: Int { ["ancha", "ultra", "tele"].reduce(0) { $0 + veces($1) } }
    static func deCero() { for l in ["ancha", "ultra", "tele"] { UserDefaults.standard.removeObject(forKey: "visor-" + l); UserDefaults.standard.removeObject(forKey: "visor-n-" + l) } }

    /// Con la foto recién hecha y la luz de su RAW. Las primeras cuentan más; luego cada una mueve poco.
    static func aprende(_ f: Foto, _ e: Luz.Escena) {
        guard let m = saca(f.id), f.raw, !f.flash, f.redondo != true else { return }
        var c = cocina(m.lente), nueva = c
        guard carrete_mide(m.rgb, Int32(m.w), Int32(m.h), e.rgb, Int32(e.w), Int32(e.h), m.blanco, &nueva) == 1 else { print("VISOR: esta foto no sirve para afinar"); return }
        let n = veces(m.lente); carrete_cocina_junta(&c, &nueva, 1 / Float(min(n + 2, 10)))
        UserDefaults.standard.set(withUnsafeBytes(of: &c) { Data($0) }, forKey: "visor-" + m.lente); UserDefaults.standard.set(n + 1, forKey: "visor-n-" + m.lente)
        print("VISOR afinado con", n + 1, m.lente, "color", c.color)
    }
}

/// Coge la imagen de la cámara, averigua cuatro veces por segundo qué haría el carrete con ella y la pinta así.
final class Vivo: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    /// Lo que la cámara mide en ese momento.
    struct Medida { var ev: Double, blanco: (Float, Float)?, p3: Bool, raw: Bool, lente: String }
    struct Ajuste: Equatable { var pelicula = "", camara = "", focal = 24.0, comp = 0.0, angulo: CGFloat = 90, parte = 1.0, redondo = false }
    private struct Tabla { var luz: MTLTexture, color: MTLTexture, mapa: MTLTexture, angulo: Float }

    @Published private(set) var listo = false          // hasta que hay tabla se ve el visor de siempre, que está debajo
    let salida = AVCaptureVideoDataOutput()
    let capa = CAMetalLayer()
    var mide: () -> Medida? = { nil }

    private let cola = DispatchQueue(label: "visor", qos: .userInteractive), tablas = DispatchQueue(label: "tablas", qos: .userInitiated)
    private let llave = NSLock()
    private var _ajuste = Ajuste(), quiere: UUID?
    private var antes: Tabla?, ahora: Tabla?, desde = 0.0, haciendo = false, ultima = 0.0, caras: (m: [Float], w: Int, h: Int)?, ultimaCara = 0.0
    private let gpu = MTLCreateSystemDefaultDevice()
    private var pedidos: MTLCommandQueue?, pinta: MTLRenderPipelineState?, cacheT: CVMetalTextureCache?, propia: MTLTexture?
    private static let N = 33

    /// La gráfica y sus tablas se preparan la primera vez que hacen falta: con el visor apagado no cuesta nada.
    func enciende() -> Bool {
        guard pinta == nil, let gpu else { return pinta != nil }
        capa.device = gpu; capa.pixelFormat = .bgra8Unorm; capa.framebufferOnly = true; capa.colorspace = CGColorSpace(name: CGColorSpace.sRGB); capa.isOpaque = true; capa.maximumDrawableCount = 3
        pedidos = gpu.makeCommandQueue(); CVMetalTextureCacheCreate(nil, nil, gpu, nil, &cacheT)
        do {
            let l = try gpu.makeLibrary(source: Self.codigo, options: nil), d = MTLRenderPipelineDescriptor()
            d.vertexFunction = l.makeFunction(name: "v"); d.fragmentFunction = l.makeFunction(name: "f"); d.colorAttachments[0].pixelFormat = .bgra8Unorm
            pinta = try gpu.makeRenderPipelineState(descriptor: d)
        } catch { print("VISOR SIN GRÁFICA", error) }
        salida.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        salida.alwaysDiscardsLateVideoFrames = true
        // fotogramas del tamaño de la pantalla, no los de 12 MP de la foto
        if let e = intenta({ self.salida.automaticallyConfiguresOutputBufferDimensions = false; self.salida.deliversPreviewSizedOutputBuffers = true }) { print("VISOR", e) }
        salida.setSampleBufferDelegate(self, queue: cola)
        return pinta != nil
    }

    var ajuste: Ajuste {
        get { llave.lock(); defer { llave.unlock() }; return _ajuste }
        set {
            llave.lock(); let otro = newValue.pelicula != _ajuste.pelicula || newValue.camara != _ajuste.camara, cambia = newValue != _ajuste; _ajuste = newValue
            if otro { antes = nil; ahora = nil }; if cambia { ultima = 0 }                  // lo que se toca se ve enseguida
            llave.unlock()
            if otro, listo { DispatchQueue.main.async { self.listo = false } }
        }
    }
    /// La foto que se acaba de disparar: el fotograma siguiente se guarda para compararlo con su RAW.
    func apunta(_ id: UUID) { llave.lock(); quiere = id; llave.unlock() }

    func captureOutput(_ o: AVCaptureOutput, didOutput s: CMSampleBuffer, from c: AVCaptureConnection) { if let b = CMSampleBufferGetImageBuffer(s) { cuadro(b, mide()) } }

    /// El trozo de la imagen que se ve y se revela, en el sensor, que está tumbado: lo mismo que recorta la foto a 3:2.
    static func zona(_ parte: Double) -> [Float] { let w = Float(min(1, parte)), h: Float = w * 8 / 9; return [(1 - w) / 2, (1 - h) / 2, w, h] }
    private static func muestra(_ b: CVPixelBuffer, _ a: Ajuste, _ p3: Bool, _ lado: Int) -> (rgb: [Float], w: Int, h: Int)? {
        guard let p = CVPixelBufferGetBaseAddress(b) else { return nil }
        let w = a.angulo == 90 ? lado * 2 / 3 : lado, h = a.angulo == 90 ? lado : lado * 2 / 3
        var s = [Float](repeating: 0, count: w * h * 3)
        carrete_muestra(p.assumingMemoryBound(to: UInt8.self), Int32(CVPixelBufferGetBytesPerRow(b)), Int32(CVPixelBufferGetWidth(b)), Int32(CVPixelBufferGetHeight(b)), zona(a.parte), Int32(a.angulo), p3 ? 1 : 0, &s, Int32(w), Int32(h))
        return (s, w, h)
    }
    private static func blanco(_ m: Medida) -> [Float] {
        var q: [Float] = [1, 0, 0, 0, 1, 0, 0, 0, 1]
        if m.raw, let b = m.blanco { carrete_blanco(b.0, b.1, &q) }         // la foto se revela con luz de día fija, no con el blanco que elige el iPhone
        return q
    }

    fileprivate func cuadro(_ b: CVPixelBuffer, _ m: Medida?) {
        let t = CACurrentMediaTime()
        llave.lock(); let a = _ajuste, id = quiere, caliente = ProcessInfo.processInfo.thermalState.rawValue >= ProcessInfo.ThermalState.serious.rawValue
        let toca = !haciendo && t - ultima > (caliente ? 0.9 : 0.24) && !a.pelicula.isEmpty; quiere = nil; llave.unlock()
        if let m, toca || id != nil, CVPixelBufferLockBaseAddress(b, .readOnly) == kCVReturnSuccess {
            if let id, let s = Self.muestra(b, a, m.p3, 360) { Afinado.guarda(id, .init(rgb: s.rgb, w: s.w, h: s.h, blanco: Self.blanco(m), lente: m.lente)) }
            let mini = toca ? Self.muestra(b, a, m.p3, 180) : nil, cara = toca && t - ultimaCara > 0.7 ? Self.muestra(b, a, m.p3, 420) : nil
            CVPixelBufferUnlockBaseAddress(b, .readOnly)
            if let mini {
                if cara != nil { ultimaCara = t }
                llave.lock(); haciendo = true; ultima = t; llave.unlock()
                tablas.async { self.calcula(mini, cara, m, a) }
            }
        }
        dibuja(b, a, t)
    }

    private func calcula(_ s: (rgb: [Float], w: Int, h: Int), _ cara: (rgb: [Float], w: Int, h: Int)?, _ m: Medida, _ a: Ajuste) {
        _ = Laboratorio.shared; let reloj0 = CACurrentMediaTime(); _ = reloj0
        defer { llave.lock(); haciendo = false; llave.unlock() }
        if let q = cara { caras = Luz.digital(Luz.Escena(rgb: q.rgb, w: q.w, h: q.h), lado: max(q.w, q.h)).flatMap { Gente.busca($0, recorte: false).peso(alta: q.h > q.w) } }      // la copia también se hace para la cara
        let N = Self.N, bl = Self.blanco(m); var c = Afinado.cocina(m.lente), luz = s.rgb
        let medio = carrete_medio(luz, Int32(s.w), Int32(s.h)); carrete_descocina(&luz, Int32(s.w * s.h), &c, bl, medio)
        var t1 = [UInt16](repeating: 0, count: N * N * N * 4), t2 = t1, mapa = [Float](repeating: 0, count: s.w * s.h)
        carrete_tabla_luz(&c, bl, medio, m.p3 ? 1 : 0, Int32(N), &t1)
        var k = CarreteAjustes(ev: Float(m.ev), comp: Float(a.comp), claro: 0, foco_x: 0.5, foco_y: 0.5, semilla: 3, noche: !m.raw && m.ev < 8 ? 1 : 0, liso: 1, lado: 180, polvo: 0, focal: a.redondo ? 0 : Float(max(24, a.focal)), foco_q: 0, sin_azar: 1, sin_reflejos: 0, con_tintes: 0)
        let bien = con(caras?.m) { carrete_tabla(luz, Int32(s.w), Int32(s.h), $0, Int32(caras?.w ?? 0), Int32(caras?.h ?? 0), a.redondo ? "pez" : a.camara, a.pelicula, &k, Int32(N), &t2, &mapa) }
        #if targetEnvironment(simulator)
        cuantas += 1; if cuantas % 20 == 1 { print("VISOR tabla en \(Int((CACurrentMediaTime() - reloj0) * 1000)) ms", a.pelicula); fflush(stdout) }
        #endif
        guard bien == 1, let x = cubo(t1), let y = cubo(t2), let z = plano(mapa.map { (v: Float) -> UInt16 in let u: Float = (v + 6) / 12; return UInt16(min(max(u, 0), 1) * 65535) }, s.w, s.h) else { return }
        llave.lock()
        if a.pelicula == _ajuste.pelicula, a.camara == _ajuste.camara { antes = ahora; ahora = Tabla(luz: x, color: y, mapa: z, angulo: Float(a.angulo)); desde = CACurrentMediaTime() }
        llave.unlock()
    }
    private func cubo(_ v: [UInt16]) -> MTLTexture? {
        let d = MTLTextureDescriptor(); d.textureType = .type3D; d.pixelFormat = .rgba16Unorm; d.width = Self.N; d.height = Self.N; d.depth = Self.N; d.usage = .shaderRead
        guard let t = gpu?.makeTexture(descriptor: d) else { return nil }
        t.replace(region: MTLRegionMake3D(0, 0, 0, Self.N, Self.N, Self.N), mipmapLevel: 0, slice: 0, withBytes: v, bytesPerRow: Self.N * 8, bytesPerImage: Self.N * Self.N * 8); return t
    }
    private func plano(_ v: [UInt16], _ w: Int, _ h: Int) -> MTLTexture? {
        let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r16Unorm, width: w, height: h, mipmapped: false); d.usage = .shaderRead
        guard let t = gpu?.makeTexture(descriptor: d) else { return nil }
        t.replace(region: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0, withBytes: v, bytesPerRow: w * 2); return t
    }

    private func dibuja(_ b: CVPixelBuffer, _ a: Ajuste, _ t: Double) {
        llave.lock(); let nueva = ahora, vieja = antes ?? ahora, d0 = desde; llave.unlock()
        guard let x = nueva, let y = vieja, let pinta, capa.drawableSize.width > 1, let q = pedidos?.makeCommandBuffer() else { return }
        let w = CVPixelBufferGetWidth(b), h = CVPixelBufferGetHeight(b); var ref: CVMetalTexture?, foto: MTLTexture?
        if let cacheT, CVMetalTextureCacheCreateTextureFromImage(nil, cacheT, b, nil, .bgra8Unorm, w, h, 0, &ref) == kCVReturnSuccess { foto = ref.flatMap { CVMetalTextureGetTexture($0) } }
        if foto == nil { // sin atajo entre la cámara y la gráfica: se copia
            if propia?.width != w || propia?.height != h { let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: w, height: h, mipmapped: false); d.usage = .shaderRead; propia = gpu?.makeTexture(descriptor: d) }
            CVPixelBufferLockBaseAddress(b, .readOnly); if let p = CVPixelBufferGetBaseAddress(b) { propia?.replace(region: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0, withBytes: p, bytesPerRow: CVPixelBufferGetBytesPerRow(b)) }; CVPixelBufferUnlockBaseAddress(b, .readOnly); foto = propia
        }
        guard let im = foto, let lienzo = capa.nextDrawable() else { return }
        let r = MTLRenderPassDescriptor(); r.colorAttachments[0].texture = lienzo.texture; r.colorAttachments[0].loadAction = .dontCare; r.colorAttachments[0].storeAction = .store
        guard let e = q.makeRenderCommandEncoder(descriptor: r) else { return }
        // de una tabla a la siguiente, poco a poco: que no vaya a saltos
        let u = Self.zona(a.parte) + [Float(min(1, max(0, (t - d0) / 0.3))), y.angulo, x.angulo, 0]
        e.setRenderPipelineState(pinta)
        for (i, z) in [im, y.luz, y.color, y.mapa, x.luz, x.color, x.mapa].enumerated() { e.setFragmentTexture(z, index: i) }
        e.setFragmentBytes(u, length: u.count * 4, index: 0); e.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3); e.endEncoding()
        let guarda = ref; q.addCompletedHandler { _ in _ = guarda }                       // la imagen de la cámara, viva hasta que la gráfica acabe
        q.present(lienzo); q.commit()
        if !listo { DispatchQueue.main.async { self.listo = true } }
    }

    // va dentro de la app como texto y lo prepara el iPhone al abrir: son cuatro líneas
    private static let codigo = """
    #include <metal_stdlib>
    using namespace metal;
    struct V { float4 p [[position]]; float2 u; };
    struct U { float4 zona; float mezcla, a0, a1, nada; };
    vertex V v(uint i [[vertex_id]]) { float2 q = float2((i << 1) & 2, i & 2); V o; o.p = float4(q * 2 - 1, 0, 1); o.u = float2(q.x, 1 - q.y); return o; }
    constant float LM = 11.644307;
    static float3 carrete(float3 c, float2 s, float ang, texture3d<float> luz, texture3d<float> color, texture2d<float> mapa, sampler z) {
        const float a = 32. / 33., b = .5 / 33.;
        float3 l = (exp2(luz.sample(z, c * a + b).rgb * LM) - 1) / 400;
        float2 m = ang == 90 ? float2(1 - s.y, s.x) : ang == 180 ? 1 - s : s;
        l *= exp2(mapa.sample(z, m).r * 12 - 6);
        return color.sample(z, saturate(log2(1 + 400 * l) / LM) * a + b).rgb;
    }
    fragment float4 f(V v [[stage_in]], constant U &u [[buffer(0)]], texture2d<float> im [[texture(0)]], texture3d<float> l0 [[texture(1)]], texture3d<float> c0 [[texture(2)]], texture2d<float> m0 [[texture(3)]], texture3d<float> l1 [[texture(4)]], texture3d<float> c1 [[texture(5)]], texture2d<float> m1 [[texture(6)]]) {
        constexpr sampler z(filter::linear, address::clamp_to_edge);
        float2 s = float2(v.u.y, 1 - v.u.x);
        float3 c = im.sample(z, u.zona.xy + s * u.zona.zw).rgb, o = carrete(c, s, u.a1, l1, c1, m1, z);
        if (u.mezcla < 1) o = mix(carrete(c, s, u.a0, l0, c0, m0, z), o, u.mezcla);
        return float4(o, 1);
    }
    """

    #if targetEnvironment(simulator)
    // el simulador no tiene cámara: una foto hace de imagen, tumbada como el sensor
    private var reloj: DispatchSourceTimer?, falsa: CVPixelBuffer?, cuantas = 0
    func finge(_ u: URL) {
        guard reloj == nil else { return }
        cola.async {
            guard self.enciende(), let q = CuartoOscuro.lee(u, lado: 1400) else { return }
            let W = 960, H = 720; var hueco: CVPixelBuffer?
            CVPixelBufferCreate(nil, W, H, kCVPixelFormatType_32BGRA, [kCVPixelBufferMetalCompatibilityKey: true, kCVPixelBufferIOSurfacePropertiesKey: [:] as [String: Any]] as [CFString: Any] as CFDictionary, &hueco)
            guard let b = hueco, CVPixelBufferLockBaseAddress(b, []) == kCVReturnSuccess, let p = CVPixelBufferGetBaseAddress(b)?.assumingMemoryBound(to: UInt8.self) else { return }
            let fila = CVPixelBufferGetBytesPerRow(b), ancho = min(Double(q.w), Double(q.h) * 0.75), alto = ancho / 0.75, x0 = (Double(q.w) - ancho) / 2, y0 = (Double(q.h) - alto) / 2
            for y in 0..<H { for x in 0..<W { // de pie: u = 1 - y, v = x
                let u: Double = 1 - (Double(y) + 0.5) / Double(H), v: Double = (Double(x) + 0.5) / Double(W), i = min(max(Int(x0 + u * ancho), 0), q.w - 1), j = min(max(Int(y0 + v * alto), 0), q.h - 1), s = (j * q.w + i) * 3, d = y * fila + x * 4
                p[d] = q.b[s + 2]; p[d + 1] = q.b[s + 1]; p[d + 2] = q.b[s]; p[d + 3] = 255
            } }
            CVPixelBufferUnlockBaseAddress(b, []); self.falsa = b
            let r = DispatchSource.makeTimerSource(queue: self.cola); r.schedule(deadline: .now(), repeating: 0.1)
            r.setEventHandler { [weak self] in guard let self, let b = self.falsa else { return }; self.cuadro(b, Medida(ev: 12, blanco: (0.33242, 0.34743), p3: false, raw: true, lente: "ancha")) }
            r.resume(); self.reloj = r
        }
    }
    #endif
}

struct VistaViva: UIViewRepresentable {
    let vivo: Vivo, ajuste: Vivo.Ajuste
    final class V: UIView {
        var vivo: Vivo?
        override func layoutSubviews() {
            super.layoutSubviews(); guard let c = vivo?.capa else { return }
            if c.superlayer !== layer { layer.addSublayer(c) }
            CATransaction.begin(); CATransaction.setDisableActions(true); c.frame = bounds; let e = min(UIScreen.main.scale, 2.5)
            c.contentsScale = e; c.drawableSize = CGSize(width: bounds.width * e, height: bounds.height * e); CATransaction.commit()
        }
    }
    func makeUIView(context: Context) -> V {
        let v = V(); v.vivo = vivo; v.isUserInteractionEnabled = false; vivo.ajuste = ajuste
        #if targetEnvironment(simulator)
        if let u = Prueba.visor { vivo.finge(u) }
        #endif
        return v
    }
    func updateUIView(_ v: V, context: Context) { vivo.ajuste = ajuste }
}
