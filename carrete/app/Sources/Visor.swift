import AVFoundation
import AVKit
import CoreMotion
import ImageIO
import SwiftUI

// MARK: - La cámara de verdad: el gran angular y el tele del iPhone, en ProRAW si lo tiene (varias tomas juntas: más margen en las luces y menos ruido) o en RAW

final class Objetivo: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    let sesion = AVCaptureSession()
    private let salida = AVCapturePhotoOutput()
    private let cola = DispatchQueue(label: "camara")
    private var disp: AVCaptureDevice?
    private var alAcabar: ((Data, Foto) -> Void)?
    private var foto = Foto()
    private var mitad = false                     // se expuso a la mitad para no quemar las luces
    private var focal = 35.0, enCola = 24.0        // enCola: la focal del iPhone, para usar dentro de la cola
    private var ancha: AVCaptureDevice?, tele: AVCaptureDevice?, baseTele = 0.0
    @Published var denegado = false
    @Published var sinCamara = false
    @Published var cambiando = false             // pasando de una lente del iPhone a otra
    @Published var fallo: String?
    @Published var disparando = false
    @Published var base = 24.0                    // focal equivalente del iPhone, por el ancho

    func arranca(focal f: Double) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: cola.async { self.monta(f) }
        case .notDetermined: AVCaptureDevice.requestAccess(for: .video) { ok in if ok { self.cola.async { self.monta(f) } } else { DispatchQueue.main.async { self.denegado = true } } }
        default: denegado = true
        }
    }
    func para() { cola.async { if self.sesion.isRunning { self.sesion.stopRunning() } } }

    /// Focal equivalente a 35 mm, por el ancho que ve.
    private static func equivale(_ d: AVCaptureDevice, _ si: Double) -> Double { let v = Double(d.activeFormat.videoFieldOfView) * .pi / 180; return v > 0.1 ? 36 / (2 * tan(v / 2)) : si }
    private func toca48(_ r: Double) -> Bool { r < 0.56 }     // si se aprovecha poco del encuadre, hacen falta los 48 MP

    /// El zoom o el objetivo puesto: si hace falta, se pasa al tele del iPhone.
    /// Con el dedo aún moviéndose no se salta al tele, que corta la imagen un momento: se salta al soltar.
    func pon(focal f: Double, moviendo: Bool = false) {
        cola.async {
            self.focal = f; let d = self.elige(f)
            guard self.sesion.isRunning, self.disp !== d, !(moviendo && d === self.tele) else { return }
            if self.alAcabar != nil { self.cola.asyncAfter(deadline: .now() + 0.3) { if self.focal == f { self.pon(focal: f, moviendo: moviendo) } }; return }      // con una foto a medias no se cambia de cámara
            DispatchQueue.main.async { self.cambiando = true }
            self.monta(f)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { self.cambiando = false }
        }
    }
    private func elige(_ f: Double) -> AVCaptureDevice? { if let t = tele, baseTele > 0, f >= baseTele * 0.985 { return t }; return ancha }

    private func monta(_ f: Double) {
        if ancha == nil {
            ancha = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
            tele = AVCaptureDevice.default(.builtInTelephotoCamera, for: .video, position: .back)
            if let t = tele { baseTele = Self.equivale(t, 77) }
        }
        focal = f
        guard let d = elige(f) else { DispatchQueue.main.async { self.sinCamara = true }; return }
        sesion.beginConfiguration()
        if disp !== d {
            sesion.inputs.forEach { sesion.removeInput($0) }
            guard let e = try? AVCaptureDeviceInput(device: d), sesion.canAddInput(e) else { sesion.commitConfiguration(); disp = nil; if d === tele { tele = nil; monta(f) } else { DispatchQueue.main.async { self.sinCamara = true } }; return }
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
        }
        sesion.commitConfiguration()
        if (try? d.lockForConfiguration()) != nil {
            if d.isFocusModeSupported(.continuousAutoFocus) { d.focusMode = .continuousAutoFocus }
            if d.isExposureModeSupported(.continuousAutoExposure) { d.exposureMode = .continuousAutoExposure }
            d.isSubjectAreaChangeMonitoringEnabled = true; d.unlockForConfiguration()
        }
        let b = Self.equivale(d, d === tele ? 77 : 24); enCola = b
        if !sesion.isRunning { sesion.startRunning() }
        DispatchQueue.main.async { self.base = b }
    }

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

    func dispara(flash: Bool, foto f: Foto, angulo: CGFloat, _ hecho: @escaping (Data, Foto) -> Void) {
        guard !disparando else { return }
        disparando = true
        cola.async {
            guard let d = self.disp, self.sesion.isRunning else { DispatchQueue.main.async { self.disparando = false }; return }
            self.foto = f; self.alAcabar = hecho; self.mitad = false
            let r = min(1, self.enCola / (f.focal ?? self.focal)); self.foto.recorte = r
            let tipos = self.salida.availableRawPhotoPixelFormatTypes
            let pro = self.salida.isAppleProRAWEnabled ? tipos.first { AVCapturePhotoOutput.isAppleProRAWPixelFormat($0) } : nil
            let bayer = tipos.first { AVCapturePhotoOutput.isBayerRAWPixelFormat($0) }
            let a: AVCapturePhotoSettings
            if let t = pro ?? bayer { a = AVCapturePhotoSettings(rawPixelFormatType: t); self.foto.raw = true } else { a = AVCapturePhotoSettings(); self.foto.raw = false }
            a.photoQualityPrioritization = pro != nil ? .quality : bayer != nil ? .speed : .balanced      // sin .quality no da los 48 MP; con .speed respeta la exposición
            // 48 MP solo si se va a recortar mucho: pesan el triple
            let cabe = d.activeFormat.supportedMaxPhotoDimensions.filter { $0.width <= self.salida.maxPhotoDimensions.width }.sorted { $0.width < $1.width }
            if let x = pro != nil && self.toca48(r) ? cabe.last : (cabe.last { $0.width <= 4100 } ?? cabe.first) { a.maxPhotoDimensions = x }
            let conFlash = flash && self.salida.supportedFlashModes.contains(.on)
            a.flashMode = conFlash ? .on : .off; self.foto.flash = conFlash
            if let c = self.salida.connection(with: .video), c.isVideoRotationAngleSupported(angulo) { c.videoRotationAngle = angulo }
            let ya = {
                guard let motivo = intenta({ self.salida.capturePhoto(with: a, delegate: self) }) else { return }
                // la cámara no acepta el RAW así: una foto normal, y que no se pierda el momento
                print("SIN RAW", motivo); self.foto.raw = false; self.mitad = false
                let n = AVCapturePhotoSettings()
                if let otro = intenta({ self.salida.capturePhoto(with: n, delegate: self) }) { DispatchQueue.main.async { self.disparando = false; self.fallo = otro } }
            }
            // una sola toma RAW: medio paso atrás de luz para no quemar el cielo (la película aguanta más que el sensor)
            let t = CMTimeMultiplyByFloat64(d.exposureDuration, multiplier: 0.5)
            if pro == nil, bayer != nil, !conFlash, d.isExposureModeSupported(.custom), t >= d.activeFormat.minExposureDuration, (try? d.lockForConfiguration()) != nil {
                self.mitad = true; var salio = false
                let una = { self.cola.async { if !salio { salio = true; ya() } } }
                d.setExposureModeCustom(duration: t, iso: min(max(d.iso, d.activeFormat.minISO), d.activeFormat.maxISO)) { _ in una() }
                d.unlockForConfiguration()
                self.cola.asyncAfter(deadline: .now() + 0.8) { if !salio { salio = true; ya() } }
            } else { ya() }
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto p: AVCapturePhoto, error: Error?) {
        let datos = error == nil ? p.fileDataRepresentation() : nil
        var f = foto; let ex = p.metadata[kCGImagePropertyExifDictionary as String] as? [String: Any] ?? [:]
        func n(_ v: Any?) -> Double? { (v as? NSNumber)?.doubleValue ?? (v as? [NSNumber])?.first?.doubleValue }
        if let N = n(ex[kCGImagePropertyExifFNumber as String]), let t = n(ex[kCGImagePropertyExifExposureTime as String]), let i = n(ex[kCGImagePropertyExifISOSpeedRatings as String]), t > 0, i > 0, N > 0 {
            f.ev = log2(N * N / t) - log2(i / 100) - (mitad ? 1 : 0)
        }
        // por si la foto no trae la distancia: la posición del objetivo (con el tele no se sabe traducir)
        if let d = disp, d !== tele { let q = (0.80 - Double(d.lensPosition)) * 8.5; f.distancia = q < 0.7 ? Distancias.lejos : 1 / q }
        let hecho = alAcabar; alAcabar = nil
        DispatchQueue.main.async { if let datos { hecho?(datos, f) } else { self.fallo = error?.localizedDescription ?? "La cámara no ha devuelto la foto." } }
    }
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishCaptureFor s: AVCaptureResolvedPhotoSettings, error: Error?) {
        cola.async {
            if self.mitad, let d = self.disp, (try? d.lockForConfiguration()) != nil { if d.isExposureModeSupported(.continuousAutoExposure) { d.exposureMode = .continuousAutoExposure }; d.unlockForConfiguration() }
            DispatchQueue.main.async { self.disparando = false }
        }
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
