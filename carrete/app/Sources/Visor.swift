import AVFoundation
import AVKit
import CoreMotion
import ImageIO
import SwiftUI

// MARK: - La cámara de verdad: el gran angular y el tele del iPhone, en ProRAW si lo tiene (varias tomas juntas: más margen en las luces y menos ruido) o en RAW

/// Mientras se dispara, el laboratorio espera: la cámara necesita todo el móvil.
enum Turno {
    private static let c = NSLock(); private static var n = 0, t = Date.distantPast
    static func entra() { c.lock(); n += 1; t = Date(); c.unlock() }
    static func sale() { c.lock(); n = max(0, n - 1); c.unlock() }
    static var ocupado: Bool { c.lock(); defer { c.unlock() }; return Date().timeIntervalSince(t) < (n > 0 ? 8 : 0.7) }      // con tope, por si una foto no llegara nunca
    static func espera(_ basta: () -> Bool = { false }) { while ocupado, !basta() { Thread.sleep(forTimeInterval: 0.05) } }
}

/// Una foto ya disparada que el iPhone aún está procesando. Puede haber varias a la vez.
private final class Toma {
    var foto: Foto; let hecho: (Data, Foto) -> Void
    var mitad = false, entregada = false, fin = false
    init(_ f: Foto, _ h: @escaping (Data, Foto) -> Void) { foto = f; hecho = h }
}

final class Objetivo: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate, AVCapturePhotoOutputReadinessCoordinatorDelegate {
    let sesion = AVCaptureSession()
    private let salida = AVCapturePhotoOutput()
    private let cola = DispatchQueue(label: "camara")
    private var disp: AVCaptureDevice?
    let vivo = Vivo()                             // el carrete en el visor, si se activa en Opciones
    private var paraVisor: (d: AVCaptureDevice, lente: String, raw: Bool)?      // con la llave: lo lee la cola del visor
    private var tomas: [Int64: Toma] = [:]
    private let llave = NSLock()                  // las tomas se tocan desde la cola de la cámara y desde la de las fotos
    private var portero: AVCapturePhotoOutputReadinessCoordinator?      // dice cuándo cabe otra foto
    private var solapa = false                    // el iPhone admite otra foto mientras procesa la anterior
    private var soltar = 0
    private var focal = 24.0, enCola = 24.0        // enCola: la focal del iPhone, para usar dentro de la cola
    private var ancha: AVCaptureDevice?, tele: AVCaptureDevice?, ultra: AVCaptureDevice?, baseTele = 0.0
    static let tieneX3: Bool = {
        #if targetEnvironment(simulator)
        return true
        #else
        return AVCaptureDevice.default(.builtInTelephotoCamera, for: .video, position: .back).map { equivale($0, 77) > 60 } ?? false
        #endif
    }()
    @Published var hayUltra = false               // el 0,5
    @Published var mmTele: Double?                // el x3: sus milímetros
    @Published var denegado = false
    @Published var sinCamara = false
    @Published var cambiando = false             // pasando de una lente del iPhone a otra
    @Published var fallo: String?
    @Published var enMarcha = 0                   // fotos disparadas que aún no han llegado al carrete
    @Published var lista = true                   // cabe otra foto ya
    @Published var ocupada = false                // procesando: tardará un poco en admitir otra
    @Published var base = 24.0                    // focal equivalente del iPhone, por el ancho

    override init() { super.init(); vivo.mide = { [weak self] in self?.medida() } }
    /// Lo que la cámara mide ahora: la luz, y de qué color es el blanco que ha elegido.
    private func medida() -> Vivo.Medida? {
        llave.lock(); let q = paraVisor; llave.unlock()
        guard let (d, lente, raw) = q else { return nil }
        let t = d.exposureDuration.seconds, i = Double(d.iso), N = Double(d.lensAperture)
        guard t > 0, i > 0, N > 0 else { return nil }
        var xy: (Float, Float)?; let g = d.deviceWhiteBalanceGains, m = d.maxWhiteBalanceGain, k = { (v: Float) in min(max(1, v), m) }
        _ = intenta { let c = d.chromaticityValues(for: .init(redGain: k(g.redGain), greenGain: k(g.greenGain), blueGain: k(g.blueGain))); if c.x > 0.1, c.y > 0.1 { xy = (c.x, c.y) } }
        return .init(ev: log2(N * N / t) - log2(i / 100) - (d.exposureMode == .custom ? 1 : 0), blanco: xy, p3: d.activeColorSpace == .P3_D65, raw: raw, lente: lente)
    }

    func arranca(focal f: Double) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: cola.async { self.monta(f) }
        case .notDetermined: AVCaptureDevice.requestAccess(for: .video) { ok in if ok { self.cola.async { self.monta(f) } } else { DispatchQueue.main.async { self.denegado = true } } }
        default: denegado = true
        }
    }
    func para() { cola.async { if self.sesion.isRunning { self.sesion.stopRunning() } } }

    /// Focal equivalente a 35 mm, por el ancho que ve.
    private static func equivale(_ d: AVCaptureDevice, _ si: Double) -> Double {
        let recta = d.isGeometricDistortionCorrectionSupported && d.isGeometricDistortionCorrectionEnabled       // el 0,5 se endereza y pierde un poco de ángulo
        let v = Double(recta ? d.activeFormat.geometricDistortionCorrectedVideoFieldOfView : d.activeFormat.videoFieldOfView) * .pi / 180
        return v > 0.1 && v < 3 ? 36 / (2 * tan(v / 2)) : si
    }
    private func toca48(_ r: Double) -> Bool { r < 0.56 }     // si se aprovecha poco del encuadre, hacen falta los 48 MP

    /// El zoom puesto: si hace falta, se pasa al 0,5 o al x3 del iPhone.
    /// Con el dedo aún moviéndose no se cambia de lente, que corta la imagen un momento: se cambia al soltar.
    func pon(focal f: Double, moviendo: Bool = false) {
        cola.async {
            self.focal = f; let d = self.elige(f)
            guard self.sesion.isRunning, self.disp !== d, !(moviendo && (d === self.tele || d === self.ultra || self.disp === self.ultra)) else { return }
            if self.hayTomas { self.cola.asyncAfter(deadline: .now() + 0.3) { if self.focal == f { self.pon(focal: f, moviendo: moviendo) } }; return }      // con una foto a medias no se cambia de cámara
            DispatchQueue.main.async { self.cambiando = true }
            self.monta(f)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { self.cambiando = false }
        }
    }
    private func elige(_ f: Double) -> AVCaptureDevice? {
        if f < 23, let u = ultra { return u }
        if Opciones.x3, let t = tele, baseTele > 0, f >= baseTele * 0.985 { return t }      // apagado de serie: en algunos iPhone falla
        return ancha
    }

    private func monta(_ f: Double) {
        if ancha == nil {
            ancha = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
            tele = AVCaptureDevice.default(.builtInTelephotoCamera, for: .video, position: .back)
            ultra = AVCaptureDevice.default(.builtInUltraWideCamera, for: .video, position: .back)
            if let t = tele { baseTele = Self.equivale(t, 77) }
            #if targetEnvironment(simulator)
            let (u, t): (Bool, Double?) = (true, 77)
            #else
            let (u, t): (Bool, Double?) = (ultra != nil, tele != nil ? baseTele : nil)
            #endif
            DispatchQueue.main.async { self.hayUltra = u; self.mmTele = t }
        }
        focal = f
        guard let d = elige(f) else { DispatchQueue.main.async { self.sinCamara = true }; return }
        sesion.beginConfiguration()
        if disp !== d {
            sesion.inputs.forEach { sesion.removeInput($0) }
            guard let e = try? AVCaptureDeviceInput(device: d), sesion.canAddInput(e) else { sesion.commitConfiguration(); disp = nil; if d === tele { tele = nil; DispatchQueue.main.async { self.mmTele = nil }; monta(f) } else if d === ultra { ultra = nil; DispatchQueue.main.async { self.hayUltra = false }; monta(max(f, 24)) } else { DispatchQueue.main.async { self.sinCamara = true } }; return }
            sesion.addInput(e)
            if !sesion.outputs.contains(salida) { guard sesion.canAddOutput(salida) else { sesion.commitConfiguration(); DispatchQueue.main.async { self.sinCamara = true }; return }; sesion.addOutput(salida) }
            disp = d
            if sesion.canSetSessionPreset(.photo) { sesion.sessionPreset = .photo }
            if salida.isAppleProRAWSupported {
                let grande = { (x: AVCaptureDevice.Format) in x.supportedMaxPhotoDimensions.contains { $0.width >= 8000 } }
                if !grande(d.activeFormat), let g = d.formats.first(where: { grande($0) && CMVideoFormatDescriptionGetDimensions($0.formatDescription).width >= 4000 }), (try? d.lockForConfiguration()) != nil { d.activeFormat = g; d.unlockForConfiguration() }
                if let e = intenta({ self.salida.isAppleProRAWEnabled = true }) { print("SIN PRORAW", e) }
            }
            let m = d.activeFormat.supportedMaxPhotoDimensions.sorted { Int($0.width) * Int($0.height) < Int($1.width) * Int($1.height) }
            if let x = salida.isAppleProRAWEnabled ? m.last : (m.last { $0.width <= 4100 } ?? m.first) { if let e = intenta({ self.salida.maxPhotoDimensions = x }) { print("SIN TAMAÑO", e) } }
            salida.maxPhotoQualityPrioritization = .quality
            seguidas()
        }
        // la imagen para el visor con carrete: solo si se ha activado. Apagado, todo como siempre
        if Opciones.visor, vivo.enciende() { if !sesion.outputs.contains(vivo.salida), sesion.canAddOutput(vivo.salida) { sesion.addOutput(vivo.salida) } } else if sesion.outputs.contains(vivo.salida) { sesion.removeOutput(vivo.salida) }
        sesion.commitConfiguration()
        llave.lock(); paraVisor = (d, d === ultra ? "ultra" : d === tele ? "tele" : "ancha", !salida.availableRawPhotoPixelFormatTypes.isEmpty); llave.unlock()
        prepara()
        if (try? d.lockForConfiguration()) != nil {
            if d.isFocusModeSupported(.continuousAutoFocus) { d.focusMode = .continuousAutoFocus }
            if d.isExposureModeSupported(.continuousAutoExposure) { d.exposureMode = .continuousAutoExposure }
            d.isSubjectAreaChangeMonitoringEnabled = true; d.unlockForConfiguration()
        }
        let b = Self.equivale(d, d === tele ? 77 : d === ultra ? 13 : 24); enCola = b
        if !sesion.isRunning { sesion.startRunning() }
        DispatchQueue.main.async { self.base = b }
    }

    /// Fotos seguidas: la siguiente puede empezar mientras se procesa la anterior, y el iPhone baja un punto el procesado si se dispara muy rápido. En este orden: cada cosa depende de la de antes.
    private func seguidas() {
        solapa = false
        if salida.isZeroShutterLagSupported { _ = intenta { self.salida.isZeroShutterLagEnabled = true } }
        if salida.isResponsiveCaptureSupported, intenta({ self.salida.isResponsiveCaptureEnabled = true }) == nil { solapa = salida.isResponsiveCaptureEnabled }
        if salida.isFastCapturePrioritizationSupported { _ = intenta { self.salida.isFastCapturePrioritizationEnabled = true } }
        print("FOTOS SEGUIDAS", solapa, "sin retardo", salida.isZeroShutterLagEnabled, "rápidas", salida.isFastCapturePrioritizationEnabled)
        if portero == nil { DispatchQueue.main.async { let p = AVCapturePhotoOutputReadinessCoordinator(photoOutput: self.salida); p.delegate = self; self.portero = p } }
    }
    /// Que la primera foto no tenga que esperar a que el iPhone reserve memoria.
    private func prepara() {
        guard salida.isAppleProRAWEnabled, let t = salida.availableRawPhotoPixelFormatTypes.first(where: { AVCapturePhotoOutput.isAppleProRAWPixelFormat($0) }) else { return }
        let a = AVCapturePhotoSettings(rawPixelFormatType: t); a.photoQualityPrioritization = .quality
        if let x = medida(false) { a.maxPhotoDimensions = x }
        _ = intenta { self.salida.setPreparedPhotoSettingsArray([a], completionHandler: nil) }
    }
    /// 12 o 48 megapíxeles, de los que da la lente puesta.
    private func medida(_ grande: Bool) -> CMVideoDimensions? {
        guard let d = disp else { return nil }
        let cabe = d.activeFormat.supportedMaxPhotoDimensions.filter { $0.width <= salida.maxPhotoDimensions.width }.sorted { $0.width < $1.width }
        return grande ? cabe.last : (cabe.last { $0.width <= 4100 } ?? cabe.first)
    }
    func readinessCoordinator(_ c: AVCapturePhotoOutputReadinessCoordinator, captureReadinessDidChange r: AVCapturePhotoOutput.CaptureReadiness) {
        DispatchQueue.main.async { self.lista = r == .ready || r == .sessionNotRunning; self.ocupada = r == .notReadyWaitingForProcessing }
    }

    private var hayTomas: Bool { llave.lock(); defer { llave.unlock() }; return !tomas.isEmpty }
    private func toma(_ id: Int64) -> Toma? { llave.lock(); defer { llave.unlock() }; return tomas[id] }
    private func apunta(_ id: Int64, _ t: Toma?) { llave.lock(); tomas[id] = t; llave.unlock() }
    /// Cierra una toma una sola vez, con su foto o con lo que haya fallado.
    private func entrega(_ t: Toma, _ d: Data?, _ f: Foto, _ mal: String?) {
        llave.lock(); let ya = t.entregada; t.entregada = true; llave.unlock()
        guard !ya else { return }
        DispatchQueue.main.async { if let d { t.hecho(d, f) } else { self.fallo = mal ?? "La cámara no ha devuelto la foto."; self.llego() } }
    }
    /// La foto ya está en el carrete, o se ha perdido.
    func llego() { enMarcha = max(0, enMarcha - 1); Turno.sale() }

    func enfoca(_ p: CGPoint) {
        cola.async {
            guard let d = self.disp, (try? d.lockForConfiguration()) != nil else { return }
            if d.isFocusPointOfInterestSupported, d.isFocusModeSupported(.autoFocus) { d.focusPointOfInterest = p; d.focusMode = .autoFocus }
            if d.isExposurePointOfInterestSupported { d.exposurePointOfInterest = p; d.exposureMode = .continuousAutoExposure }
            d.unlockForConfiguration()
        }
    }

    /// Tras la foto, o si cambia lo que hay delante, vuelve a enfocar y medir sola: si no, el iPhone se queda clavado a la última distancia.
    func sueltaFoco() {
        cola.async {
            guard let d = self.disp, (try? d.lockForConfiguration()) != nil else { return }
            let medio = CGPoint(x: 0.5, y: 0.5)
            if d.isFocusPointOfInterestSupported { d.focusPointOfInterest = medio }
            if d.isFocusModeSupported(.continuousAutoFocus) { d.focusMode = .continuousAutoFocus }
            if d.isExposurePointOfInterestSupported { d.exposurePointOfInterest = medio }
            if d.isExposureModeSupported(.continuousAutoExposure) { d.exposureMode = .continuousAutoExposure }
            d.unlockForConfiguration()
        }
    }

    /// Se puede llamar sin esperar a que llegue la foto anterior.
    func dispara(flash: Bool, foto f: Foto, angulo: CGFloat, _ hecho: @escaping (Data, Foto) -> Void) {
        enMarcha += 1; Turno.entra()
        #if targetEnvironment(simulator)
        if let u = Prueba.visor, let d = try? Data(contentsOf: u) { finge(d, f, hecho); return }
        #endif
        cola.async {
            guard let d = self.disp, self.sesion.isRunning else { DispatchQueue.main.async { self.fallo = self.denegado ? "Falta el permiso de la cámara: Ajustes, Carrete, Cámara." : "La cámara aún se estaba abriendo. Prueba otra vez."; self.llego() }; return }
            let t = Toma(f, hecho), r = min(1, self.enCola / (f.focal ?? self.focal)); t.foto.recorte = r; t.foto.solapa = self.solapa
            if let x = t.foto.focal, x < self.enCola * 0.93 { t.foto.focal = self.enCola; t.foto.redondo = nil }       // se ha disparado antes de que entrara el 0,5
            let tipos = self.salida.availableRawPhotoPixelFormatTypes
            let pro = self.salida.isAppleProRAWEnabled ? tipos.first { AVCapturePhotoOutput.isAppleProRAWPixelFormat($0) } : nil
            let bayer = tipos.first { AVCapturePhotoOutput.isBayerRAWPixelFormat($0) }
            let a: AVCapturePhotoSettings
            if let x = pro ?? bayer { a = AVCapturePhotoSettings(rawPixelFormatType: x); t.foto.raw = true } else { a = AVCapturePhotoSettings(); t.foto.raw = false }
            a.photoQualityPrioritization = pro != nil ? .quality : bayer != nil ? .speed : .balanced      // sin .quality no da los 48 MP; con .speed respeta la exposición
            // 48 MP solo si se va a recortar mucho (pesan el triple) y no se está disparando seguido
            if let x = self.medida(pro != nil && self.toca48(r) && !self.hayTomas) { a.maxPhotoDimensions = x }
            let conFlash = flash && self.salida.supportedFlashModes.contains(.on)
            a.flashMode = conFlash ? .on : .off; t.foto.flash = conFlash
            if let c = self.salida.connection(with: .video), c.isVideoRotationAngleSupported(angulo) { c.videoRotationAngle = angulo }
            self.apunta(a.uniqueID, t)
            // una sola toma RAW: medio paso atrás de luz para no quemar el cielo (la película aguanta más que el sensor)
            let m = CMTimeMultiplyByFloat64(d.exposureDuration, multiplier: 0.5)
            if pro == nil, bayer != nil, !conFlash, d.isExposureModeSupported(.custom) {
                if d.exposureMode == .custom { t.mitad = true; self.pide(a, t); return }       // foto seguida: la luz ya está puesta a la mitad
                if m >= d.activeFormat.minExposureDuration, (try? d.lockForConfiguration()) != nil {
                    t.mitad = true; var salio = false
                    let una = { self.cola.async { if !salio { salio = true; self.pide(a, t) } } }
                    d.setExposureModeCustom(duration: m, iso: min(max(d.iso, d.activeFormat.minISO), d.activeFormat.maxISO)) { _ in una() }
                    d.unlockForConfiguration()
                    self.cola.asyncAfter(deadline: .now() + 0.8) { if !salio { salio = true; self.pide(a, t) } }
                    return
                }
            }
            self.pide(a, t)
        }
    }
    private func pide(_ a: AVCapturePhotoSettings, _ t: Toma) {
        cola.asyncAfter(deadline: .now() + 30) { if !t.entregada { self.apunta(a.uniqueID, nil); self.entrega(t, nil, t.foto, "La cámara no ha devuelto la foto.") } }      // al salir de la app a medias, por ejemplo
        DispatchQueue.main.async {
            self.portero?.startTrackingCaptureRequest(using: a)
            self.cola.async {
                guard let motivo = intenta({ self.salida.capturePhoto(with: a, delegate: self) }) else { return }
                // la cámara no acepta el RAW así: una foto normal, y que no se pierda el momento
                print("SIN RAW", motivo); t.foto.raw = false; t.mitad = false
                self.apunta(a.uniqueID, nil); DispatchQueue.main.async { self.portero?.stopTrackingCaptureRequest(using: a.uniqueID) }
                let n = AVCapturePhotoSettings(); self.apunta(n.uniqueID, t)
                if let otro = intenta({ self.salida.capturePhoto(with: n, delegate: self) }) { self.apunta(n.uniqueID, nil); self.entrega(t, nil, t.foto, otro) }
            }
        }
    }
    #if targetEnvironment(simulator)
    /// El simulador no tiene cámara: una foto de mentira, que tarda en procesarse como las de verdad.
    private func finge(_ d: Data, _ f: Foto, _ hecho: @escaping (Data, Foto) -> Void) { var g = f; g.recorte = 1; DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { hecho(d, g) } }
    #endif

    // el momento exacto de la foto: a qué distancia estaba el objetivo (solo se sabe traducir en la cámara principal)
    func photoOutput(_ output: AVCapturePhotoOutput, willCapturePhotoFor s: AVCaptureResolvedPhotoSettings) {
        guard let t = toma(s.uniqueID), let d = disp, d === ancha else { return }
        let q = (0.80 - Double(d.lensPosition)) * 8.5; t.foto.distancia = q < 0.7 ? Distancias.lejos : 1 / q
    }
    func photoOutput(_ output: AVCapturePhotoOutput, didCapturePhotoFor s: AVCaptureResolvedPhotoSettings) {
        guard toma(s.uniqueID)?.mitad == true else { return }
        // la luz se suelta un poco después de la última, para no medir entre foto y foto
        cola.async { self.soltar += 1; let n = self.soltar
            self.cola.asyncAfter(deadline: .now() + 0.9) {
                guard n == self.soltar, let d = self.disp, d.exposureMode == .custom, (try? d.lockForConfiguration()) != nil else { return }
                if d.isExposureModeSupported(.continuousAutoExposure) { d.exposureMode = .continuousAutoExposure }; d.unlockForConfiguration()
            } }
    }
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto p: AVCapturePhoto, error: Error?) {
        let id = p.resolvedSettings.uniqueID
        guard let t = toma(id) else { return }
        let datos = error == nil ? p.fileDataRepresentation() : nil
        var f = t.foto; let ex = p.metadata[kCGImagePropertyExifDictionary as String] as? [String: Any] ?? [:]
        func n(_ v: Any?) -> Double? { (v as? NSNumber)?.doubleValue ?? (v as? [NSNumber])?.first?.doubleValue }
        if let N = n(ex[kCGImagePropertyExifFNumber as String]), let s = n(ex[kCGImagePropertyExifExposureTime as String]), let i = n(ex[kCGImagePropertyExifISOSpeedRatings as String]), s > 0, i > 0, N > 0 {
            f.ev = log2(N * N / s) - log2(i / 100) - (t.mitad ? 1 : 0)
        }
        entrega(t, datos, f, error?.localizedDescription)
        if t.fin { apunta(id, nil) }
    }
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishCaptureFor s: AVCaptureResolvedPhotoSettings, error: Error?) {
        guard let t = toma(s.uniqueID) else { return }
        t.fin = true
        if let error { entrega(t, nil, t.foto, error.localizedDescription) }
        if t.entregada { apunta(s.uniqueID, nil) }
    }
}

struct Previa: UIViewRepresentable {
    let sesion: AVCaptureSession
    let boton: () -> Void
    final class V: UIView { override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }; var capa: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer } }
    func makeUIView(context: Context) -> V {
        let v = V(); v.capa.session = sesion; v.capa.videoGravity = .resizeAspectFill; v.backgroundColor = .black
        if #available(iOS 17.2, *) { v.addInteraction(AVCaptureEventInteraction { e in if e.phase == .ended { boton() } }) }   // los botones de volumen disparan
        return v
    }
    func updateUIView(_ v: V, context: Context) {}
}

/// De pie o tumbado, por la gravedad: la pantalla no gira, pero la foto sí.
final class Postura: ObservableObject {
    private let mm = CMMotionManager()
    @Published var angulo: CGFloat = 90           // 90 de pie; 0 y 180 tumbado
    func empieza() {
        guard mm.isDeviceMotionAvailable else { return }
        mm.deviceMotionUpdateInterval = 0.2
        mm.startDeviceMotionUpdates(to: .main) { [weak self] m, _ in
            guard let g = m?.gravity, let self, abs(g.z) < 0.85 else { return }
            let a: CGFloat = g.x < -0.65 ? 0 : g.x > 0.65 ? 180 : abs(g.y) > 0.65 ? 90 : self.angulo
            if a != self.angulo { self.angulo = a }
        }
    }
    func acaba() { mm.stopDeviceMotionUpdates() }
    var giro: Angle { .degrees(angulo == 0 ? 90 : angulo == 180 ? -90 : 0) }
}
