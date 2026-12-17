import AVFoundation
import AVKit
import CoreMotion
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Cámara: control de la sesión (AVFoundation)

/// Formato de las fotos de la cámara. Por defecto HEIC de 48 MP (solo con el objetivo principal 1×; con los demás sale a 12 MP).
enum CamFormat: String, CaseIterable, Identifiable {
    case heic48, heic12, raw12, raw48
    var id: String { rawValue }
    var title: String {
        switch self {
        case .heic48: return "HEIC 48 MP"
        case .heic12: return "HEIC 12 MP"
        case .raw12: return "ProRAW 12 MP"
        case .raw48: return "ProRAW 48 MP"
        }
    }
    var isRaw: Bool { self == .raw12 || self == .raw48 }
    var is48: Bool { self == .heic48 || self == .raw48 }
}

/// Cámara como la del iPhone: la trasera es el conjunto de objetivos (0,5 · 1× · 2 · 3) con zoom continuo y la frontal aparte.
final class CameraController: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "camara")
    private var input: AVCaptureDeviceInput?
    private var onPhoto: ((Data, UTType) -> Void)?
    private var zoomStart: CGFloat = 1

    @Published var front = false
    @Published var format: CamFormat = {
        CamFormat(rawValue: UserDefaults.standard.string(forKey: "cam.format") ?? "") ?? .heic48
    }() {
        didSet { UserDefaults.standard.set(format.rawValue, forKey: "cam.format"); reconfigure() }
    }
    @Published var denied = false
    @Published var capturing = false
    @Published var bias: Float = 0
    @Published var locked = false            // bloqueo AE/AF (mantener pulsado)
    /// Zoom como lo enseña el iPhone (0,5 = gran angular, 1 = principal…) y los botones que tiene este móvil.
    @Published var zoom: CGFloat = 1
    @Published var stops: [CGFloat] = [1]
    private var base: CGFloat = 1             // factor de zoom del dispositivo que equivale a «1×»
    private var maxZoom: CGFloat = 1

    private func backDevice() -> AVCaptureDevice? {
        for t: AVCaptureDevice.DeviceType in [.builtInTripleCamera, .builtInDualWideCamera, .builtInDualCamera, .builtInWideAngleCamera] {
            if let d = AVCaptureDevice.default(t, for: .video, position: .back) { return d }
        }
        return nil
    }

    func start() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: queue.async { self.configure() }
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { ok in
                if ok { self.queue.async { self.configure() } } else { DispatchQueue.main.async { self.denied = true } }
            }
        default: denied = true
        }
    }

    func stop() { queue.async { if self.session.isRunning { self.session.stopRunning() } } }

    private func configure() {
        session.beginConfiguration()
        session.sessionPreset = .photo
        if session.outputs.isEmpty, session.canAddOutput(output) { session.addOutput(output) }
        session.commitConfiguration()
        setDevice()
        if !session.isRunning { session.startRunning() }
    }

    func flip() {
        front.toggle()
        queue.async { self.setDevice() }
    }

    func reconfigure() { queue.async { self.setDevice() } }

    private func setDevice() {
        guard let dev = front ? AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) : backDevice(),
              let inp = try? AVCaptureDeviceInput(device: dev) else { return }
        session.beginConfiguration()
        if let old = input { session.removeInput(old) }
        if session.canAddInput(inp) { session.addInput(inp); input = inp } else if let old = input { session.addInput(old) }
        session.sessionPreset = .photo
        // la mayor resolución que dé el dispositivo (48 MP con el principal a 1×; con zoom el iPhone saca 12 MP solo, sin avisar)
        let want48 = format.is48
        let big = { (f: AVCaptureDevice.Format) in f.supportedMaxPhotoDimensions.contains { $0.width >= 8000 } }
        if want48, !big(dev.activeFormat), let f = dev.formats.first(where: big), (try? dev.lockForConfiguration()) != nil {
            dev.activeFormat = f; dev.unlockForConfiguration()
        }
        let all = dev.activeFormat.supportedMaxPhotoDimensions
        let pick = want48 ? all.max { $0.width * $0.height < $1.width * $1.height }
                          : (all.filter { $0.width <= 4032 }.max { $0.width * $0.height < $1.width * $1.height } ?? all.first)
        if let d = pick { output.maxPhotoDimensions = d }
        output.maxPhotoQualityPrioritization = .quality
        if output.isAppleProRAWSupported { output.isAppleProRAWEnabled = format.isRaw }
        session.commitConfiguration()
        // zoom: en el conjunto de objetivos el «1×» es el primer cambio de objetivo (2 en el triple: 0,5 = factor 1)
        let sw = dev.virtualDeviceSwitchOverVideoZoomFactors.map { CGFloat(truncating: $0) }
        let b: CGFloat = (!front && dev.isVirtualDevice && dev.constituentDevices.contains { $0.deviceType == .builtInUltraWideCamera }) ? (sw.first ?? 1) : 1
        var st: [CGFloat] = []
        if b > 1 { st.append(0.5) }
        st.append(1)
        if !front { st.append(2) }
        for f in sw.dropFirst() { let z = (f / b * 10).rounded() / 10; if !st.contains(z) { st.append(z) } }
        st.sort()
        let mz = min(dev.activeFormat.videoMaxZoomFactor, b * 15)
        if (try? dev.lockForConfiguration()) != nil {
            dev.videoZoomFactor = b
            dev.unlockForConfiguration()
        }
        DispatchQueue.main.async {
            self.base = b; self.maxZoom = mz; self.stops = st; self.zoom = 1; self.bias = 0; self.locked = false
        }
    }

    /// Botones de zoom: van suaves, como en la cámara del iPhone.
    func setZoom(_ z: CGFloat, animated: Bool = true) {
        let f = min(max(z * base, 1), maxZoom)
        zoom = f / base
        queue.async {
            guard let dev = self.input?.device, (try? dev.lockForConfiguration()) != nil else { return }
            if animated { dev.ramp(toVideoZoomFactor: f, withRate: 6) } else { dev.videoZoomFactor = f }
            dev.unlockForConfiguration()
        }
    }

    func pinch(_ scale: CGFloat, began: Bool) {
        if began { zoomStart = zoom }
        setZoom(zoomStart * scale, animated: false)
    }

    func focus(at p: CGPoint, lock: Bool = false) {
        locked = lock
        bias = 0
        queue.async {
            guard let dev = self.input?.device, (try? dev.lockForConfiguration()) != nil else { return }
            if dev.isFocusPointOfInterestSupported { dev.focusPointOfInterest = p; dev.focusMode = lock ? .autoFocus : .continuousAutoFocus }
            if dev.isExposurePointOfInterestSupported { dev.exposurePointOfInterest = p; dev.exposureMode = lock ? .autoExpose : .continuousAutoExposure }
            dev.setExposureTargetBias(0, completionHandler: nil)
            dev.isSubjectAreaChangeMonitoringEnabled = !lock
            dev.unlockForConfiguration()
            if lock {
                // tras enfocar, se queda fijo
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    self.queue.async {
                        guard (try? dev.lockForConfiguration()) != nil else { return }
                        if dev.isFocusModeSupported(.locked) { dev.focusMode = .locked }
                        if dev.isExposureModeSupported(.locked) { dev.exposureMode = .locked }
                        dev.unlockForConfiguration()
                    }
                }
            }
        }
    }

    func setBias(_ v: Float) {
        bias = max(-2, min(2, v))
        let b = bias
        queue.async {
            guard let dev = self.input?.device, (try? dev.lockForConfiguration()) != nil else { return }
            dev.setExposureTargetBias(max(dev.minExposureTargetBias, min(dev.maxExposureTargetBias, b)), completionHandler: nil)
            dev.unlockForConfiguration()
        }
    }

    func capture(_ done: @escaping (Data, UTType) -> Void) {
        guard !capturing else { return }
        capturing = true
        onPhoto = done
        queue.async {
            let settings: AVCapturePhotoSettings
            if self.format.isRaw && self.output.isAppleProRAWEnabled,
               let raw = self.output.availableRawPhotoPixelFormatTypes.first(where: { AVCapturePhotoOutput.isAppleProRAWPixelFormat($0) }) {
                settings = AVCapturePhotoSettings(rawPixelFormatType: raw)
            } else if self.output.availablePhotoCodecTypes.contains(.hevc) {
                settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.hevc])
            } else {
                settings = AVCapturePhotoSettings()
            }
            settings.maxPhotoDimensions = self.output.maxPhotoDimensions
            settings.photoQualityPrioritization = .balanced
            if let conn = self.output.connection(with: .video), conn.isVideoMirroringSupported {
                conn.automaticallyAdjustsVideoMirroring = false
                conn.isVideoMirrored = self.front
            }
            self.output.capturePhoto(with: settings, delegate: self)
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let data = photo.fileDataRepresentation()
        let type: UTType = photo.isRawPhoto ? (UTType("com.adobe.raw-image") ?? .rawImage) : .heic
        DispatchQueue.main.async {
            self.capturing = false
            if let d = data { self.onPhoto?(d, type) }
            self.onPhoto = nil
        }
    }
}

// MARK: - Visor (vista previa de la cámara)

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    var onTap: (CGPoint, CGPoint, Bool) -> Void        // punto en la vista, punto para la cámara (0…1), mantener = bloqueo AE/AF
    var onPinch: (CGFloat, Bool) -> Void
    var onSlide: (CGFloat, Bool) -> Void               // arrastre vertical (puntos) para la exposición
    var onShutterKey: () -> Void

    final class V: UIView, UIGestureRecognizerDelegate {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var pl: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
        var parent: CameraPreview?
        @objc func tap(_ g: UITapGestureRecognizer) {
            let p = g.location(in: self)
            parent?.onTap(p, pl.captureDevicePointConverted(fromLayerPoint: p), false)
        }
        @objc func hold(_ g: UILongPressGestureRecognizer) {
            guard g.state == .began else { return }
            let p = g.location(in: self)
            parent?.onTap(p, pl.captureDevicePointConverted(fromLayerPoint: p), true)
        }
        @objc func pinch(_ g: UIPinchGestureRecognizer) {
            if g.state == .began || g.state == .changed { parent?.onPinch(g.scale, g.state == .began) }
        }
        @objc func pan(_ g: UIPanGestureRecognizer) {
            let t = g.translation(in: self)
            if g.state == .began || g.state == .changed { parent?.onSlide(t.y, g.state == .began) }
        }
        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard let p = g as? UIPanGestureRecognizer else { return true }
            let v = p.velocity(in: self)
            return abs(v.y) > abs(v.x)
        }
    }

    func makeUIView(context: Context) -> V {
        let v = V()
        v.pl.session = session
        v.pl.videoGravity = .resizeAspect
        v.backgroundColor = .black
        let tap = UITapGestureRecognizer(target: v, action: #selector(V.tap(_:)))
        let hold = UILongPressGestureRecognizer(target: v, action: #selector(V.hold(_:)))
        hold.minimumPressDuration = 0.6
        let pin = UIPinchGestureRecognizer(target: v, action: #selector(V.pinch(_:)))
        let pan = UIPanGestureRecognizer(target: v, action: #selector(V.pan(_:)))
        pan.maximumNumberOfTouches = 1
        pan.delegate = v
        [tap, hold, pin, pan].forEach { v.addGestureRecognizer($0) }
        if #available(iOS 17.2, *) {
            // los botones de volumen disparan
            let i = AVCaptureEventInteraction { ev in if ev.phase == .ended { onShutterKey() } }
            v.addInteraction(i)
        }
        return v
    }

    func updateUIView(_ v: V, context: Context) { v.parent = self }
}

/// Nivel: lee la gravedad para saber cuánto está girado el móvil.
final class LevelMeter: ObservableObject {
    private let mm = CMMotionManager()
    @Published var angle: Double = 0          // grados (0 = recto)
    @Published var usable = false             // el móvil está de pie (no mirando al suelo o al cielo)

    func start() {
        guard mm.isDeviceMotionAvailable else { return }
        mm.deviceMotionUpdateInterval = 1 / 30
        mm.startDeviceMotionUpdates(to: .main) { [weak self] m, _ in
            guard let g = m?.gravity, let self else { return }
            self.usable = abs(g.z) < 0.8
            self.angle = atan2(g.x, -g.y) * 180 / .pi
        }
    }
    func stop() { mm.stopDeviceMotionUpdates() }
}

// MARK: - Pantalla de la cámara

struct CameraScreen: View {
    @ObservedObject var model: EditorModel
    var close: () -> Void
    @StateObject private var cam = CameraController()
    @StateObject private var level = LevelMeter()
    @State private var double = false
    @State private var takes: [(Data, UTType)] = []
    @State private var ghost: UIImage?
    @State private var deMode = 15
    @State private var lastId: UUID?
    @State private var lastThumb: UIImage?
    @State private var focusPt: CGPoint?
    @State private var flash = false
    @State private var slideStart: Float = 0
    @State private var focusTask = 0
    @State private var pick: PhotosPickerItem?
    @State private var askThird = false

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ZStack {
                CameraPreview(session: cam.session, onTap: { p, dp, lock in
                    cam.focus(at: dp, lock: lock)
                    withAnimation(.easeOut(duration: 0.15)) { focusPt = p }
                    hideFocusLater()
                }, onPinch: { sc, began in
                    cam.pinch(sc, began: began)
                }, onSlide: { dy, began in
                    // como el sol del iPhone: arrastrar arriba aclara, abajo oscurece
                    if began { slideStart = cam.bias }
                    cam.setBias(slideStart - Float(dy) / 120)
                    if focusPt == nil { focusPt = CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.width * 2 / 3) }
                    hideFocusLater()
                }, onShutterKey: shoot)
                .aspectRatio(3 / 4, contentMode: .fit)
                .overlay { if let g = ghost, double { ghostView(g) } }
                .overlay { grid }
                .overlay { levelLine }
                .overlay {
                    GeometryReader { _ in
                        if let p = focusPt {
                            HStack(spacing: 6) {
                                RoundedRectangle(cornerRadius: 3).stroke(Color.yellow, lineWidth: 1.3).frame(width: 74, height: 74)
                                VStack(spacing: 3) {
                                    Image(systemName: "sun.max.fill").font(.system(size: 14)).foregroundStyle(Color.yellow)
                                        .offset(y: CGFloat(-cam.bias) * 18)
                                }
                                .frame(width: 18, height: 74)
                            }
                            .position(x: p.x + 12, y: p.y)
                        }
                    }
                }
                .overlay { if flash { Color.black.opacity(0.75) } }
                .overlay(alignment: .top) {
                    if cam.locked {
                        Text("BLOQUEO AE/AF").font(.system(size: 12, weight: .semibold)).foregroundStyle(.black)
                            .padding(.horizontal, 8).padding(.vertical, 3).background(Color.yellow, in: RoundedRectangle(cornerRadius: 4)).padding(.top, 10)
                    }
                }
                .overlay(alignment: .bottom) {
                    if double {
                        Text(takes.isEmpty ? "Toma 1" : "Toma \(takes.count + 1) · encima de la anterior")
                            .font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                            .padding(.horizontal, 12).padding(.vertical, 6).background(Color.black.opacity(0.55), in: Capsule()).padding(.bottom, 10)
                    }
                }
                if cam.denied {
                    Text("La app no tiene permiso para usar la cámara. Actívalo en Ajustes › Editor 2 › Cámara.")
                        .font(.system(size: 14)).foregroundStyle(Color.soft).multilineTextAlignment(.center).padding(30)
                }
            }
            .frame(maxHeight: .infinity)
            controls
        }
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .onAppear { cam.start(); level.start() }
        .onDisappear { cam.stop(); level.stop() }
        .onChange(of: pick) { p in
            guard let p else { return }
            pick = nil
            Task {
                guard let d = try? await p.loadTransferable(type: Data.self) else { return }
                var t: UTType = .jpeg
                if let src = CGImageSourceCreateWithData(d as CFData, nil), let ty = CGImageSourceGetType(src), let u = UTType(ty as String) { t = u }
                addTake(d, t)
            }
        }
        .confirmationDialog("¿Una tercera toma?", isPresented: $askThird, titleVisibility: .visible) {
            Button("Hacer la 3.ª toma") {}
            Button("Terminar con 2") { finishDouble() }
        } message: { Text("La doble exposición clásica son dos tomas; puedes añadir una tercera encima.") }
    }

    // MARK: barra de arriba: ✕ · formato · modo de mezcla (en Doble)

    private var topBar: some View {
        HStack(spacing: 10) {
            Button(action: close) { Icon("i-x", size: 24, lw: 1.6).frame(width: 46, height: 46) }
            Spacer()
            if double {
                Menu {
                    ForEach(Layer.deModes, id: \.0) { m in
                        Button(m.1 + (deMode == m.0 ? "  ✓" : "")) { deMode = m.0 }
                    }
                } label: {
                    Text(Layer.deModes.first { $0.0 == deMode }?.1 ?? "Negativo")
                        .font(.system(size: 13, weight: .semibold)).padding(.horizontal, 12).frame(height: 30)
                        .background(Color.white.opacity(0.12), in: Capsule())
                }
            }
            Menu {
                ForEach(CamFormat.allCases) { f in
                    Button(f.title + (cam.format == f ? "  ✓" : "")) { cam.format = f }
                }
            } label: {
                Text(cam.format.title).font(.system(size: 13, weight: .semibold)).padding(.horizontal, 12).frame(height: 30)
                    .background(Color.white.opacity(0.12), in: Capsule())
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 8)
        .frame(height: 52)
    }

    // MARK: ayudas del visor: regla de tercios, nivel y la toma anterior en fantasma

    private var grid: some View {
        GeometryReader { g in
            Path { p in
                for k in 1...2 {
                    let x = g.size.width * CGFloat(k) / 3, y = g.size.height * CGFloat(k) / 3
                    p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: g.size.height))
                    p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: g.size.width, y: y))
                }
            }
            .stroke(Color.white.opacity(0.35), lineWidth: 0.7)
        }
        .allowsHitTesting(false)
    }

    /// Línea del horizonte: la del centro va con el móvil y se pone amarilla y entera cuando está recto (como la cámara del iPhone).
    private var levelLine: some View {
        GeometryReader { g in
            let a = level.angle
            let flat = abs(a) < 1.0
            if level.usable && abs(a) < 25 {
                ZStack {
                    if flat {
                        Capsule().fill(Color.yellow).frame(width: 150, height: 1.6)
                    } else {
                        HStack(spacing: 70) {
                            Capsule().fill(Color.white.opacity(0.8)).frame(width: 40, height: 1.4)
                            Capsule().fill(Color.white.opacity(0.8)).frame(width: 40, height: 1.4)
                        }
                        Capsule().fill(Color.white).frame(width: 70, height: 1.4).rotationEffect(.degrees(-a))
                    }
                }
                .position(x: g.size.width / 2, y: g.size.height / 2)
                .animation(.easeOut(duration: 0.1), value: flat)
            }
        }
        .allowsHitTesting(false)
    }

    /// La toma anterior encima del visor, mezclada como saldrá (aprox.): en suma de luz se ve con «trama», en los modos donde
    /// mandan las sombras con «multiplicar».
    @ViewBuilder private func ghostView(_ g: UIImage) -> some View {
        let dark = deMode == 17 || deMode == 18 || deMode == 21
        Image(uiImage: g).resizable().scaledToFill()
            .opacity(deMode == 19 ? 0.5 : 0.85)
            .blendMode(dark ? .multiply : (deMode == 19 ? .normal : .screen))
            .clipped()
            .allowsHitTesting(false)
    }

    // MARK: controles de abajo

    private var controls: some View {
        VStack(spacing: 14) {
            // zoom como el iPhone: 0,5 · 1× · 2 · 3; el que está puesto enseña el valor exacto (también al pellizcar)
            HStack(spacing: 6) {
                ForEach(cam.stops, id: \.self) { z in
                    let next = cam.stops.first { $0 > z } ?? .infinity
                    let on = !cam.front && cam.zoom >= z - 0.01 && cam.zoom < next - 0.01
                    Button { cam.setZoom(z) } label: {
                        Text(on ? Self.zoomText(cam.zoom) + "×" : Self.zoomText(z))
                            .font(.system(size: on ? 12.5 : 11, weight: .bold))
                            .frame(width: on ? 42 : 34, height: on ? 42 : 34)
                            .background(Circle().fill(Color.black.opacity(0.45)))
                            .foregroundStyle(on ? Color.yellow : Color.white)
                    }
                }
            }
            .frame(height: 44)
            .opacity(cam.front ? 0 : 1)
            HStack {
                // izquierda: última foto (Foto) o foto de la galería como toma (Doble)
                Group {
                    if double {
                        if takes.isEmpty {
                            PhotosPicker(selection: $pick, matching: .images, preferredItemEncoding: .current, photoLibrary: .shared()) {
                                sideIcon("i-open")
                            }
                        } else {
                            Button { undoTake() } label: { sideIcon("i-undo") }
                        }
                    } else if let t = lastThumb {
                        Button { if let id = lastId { openInEditor(id) } } label: {
                            Image(uiImage: t).resizable().scaledToFill().frame(width: 48, height: 48).clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    } else {
                        Color.clear.frame(width: 48, height: 48)
                    }
                }
                .frame(width: 70)
                Spacer()
                Button(action: shoot) {
                    ZStack {
                        Circle().stroke(Color.white, lineWidth: 3).frame(width: 74, height: 74)
                        Circle().fill(cam.capturing ? Color.gray : Color.white).frame(width: 60, height: 60)
                    }
                }
                .disabled(cam.capturing || model.busy)
                Spacer()
                Button { cam.flip() } label: { sideIcon("i-reset") }
                    .frame(width: 70)
            }
            .padding(.horizontal, 14)
            // Foto · Doble
            HStack(spacing: 28) {
                modeTab("FOTO", on: !double) { double = false; takes = []; ghost = nil }
                modeTab("DOBLE", on: double) { double = true }
            }
            .padding(.bottom, 6)
        }
        .padding(.top, 10)
        .foregroundStyle(.white)
    }

    static func zoomText(_ z: CGFloat) -> String {
        let r = (z * 10).rounded() / 10
        let t = r == r.rounded() ? String(format: "%.0f", r) : String(format: "%.1f", r)
        return t.replacingOccurrences(of: ".", with: ",")
    }

    private func hideFocusLater() {
        focusTask += 1
        let k = focusTask
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { if focusTask == k { withAnimation { focusPt = nil } } }
    }

    private func sideIcon(_ n: String) -> some View {
        Icon(n, size: 22, lw: 1.6).frame(width: 44, height: 44).background(Circle().fill(Color.white.opacity(0.1)))
    }

    private func modeTab(_ t: String, on: Bool, _ a: @escaping () -> Void) -> some View {
        Button(action: a) {
            Text(t).font(.system(size: 13, weight: .semibold)).tracking(1).foregroundStyle(on ? Color.yellow : Color.white.opacity(0.7))
        }
    }

    // MARK: disparar

    private func shoot() {
        guard !cam.capturing, !cam.denied else { return }
        withAnimation(.easeOut(duration: 0.05)) { flash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { withAnimation(.easeIn(duration: 0.15)) { flash = false } }
        cam.capture { data, type in
            if double {
                addTake(data, type)
            } else {
                if let id = model.importCaptured(data, type: type) {
                    lastId = id
                    lastThumb = Self.preview(data, side: 200)
                }
            }
        }
    }

    private func addTake(_ d: Data, _ t: UTType) {
        takes.append((d, t))
        ghost = Self.preview(d, side: 1400, combineWith: ghost)
        if takes.count == 2 { askThird = true }
        if takes.count >= 3 { finishDouble() }
    }

    private func undoTake() {
        guard !takes.isEmpty else { return }
        takes.removeLast()
        ghost = nil
        for t in takes { ghost = Self.preview(t.0, side: 1400, combineWith: ghost) }
    }

    private func finishDouble() {
        let t = takes
        guard t.count >= 2 else { return }
        Task {
            if let id = await model.importDouble(t, mode: deMode) {
                takes = []; ghost = nil
                openInEditor(id)
            }
        }
    }

    private func openInEditor(_ id: UUID) {
        close()
        Task { await model.open(id) }
    }

    /// Miniatura con la orientación correcta (HEIC o el JPEG que lleva dentro el DNG). Con `combineWith`, la suma de las tomas
    /// anteriores (para el fantasma de la tercera).
    static func preview(_ data: Data, side: CGFloat, combineWith prev: UIImage? = nil) -> UIImage? {
        guard let src = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let opts: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceCreateThumbnailWithTransform: true,
                                     kCGImageSourceThumbnailMaxPixelSize: side]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary) else { return nil }
        let im = UIImage(cgImage: cg)
        guard let p = prev else { return im }
        let r = UIGraphicsImageRenderer(size: im.size)
        return r.image { _ in
            p.draw(in: CGRect(origin: .zero, size: im.size))
            im.draw(in: CGRect(origin: .zero, size: im.size), blendMode: .screen, alpha: 1)
        }
    }
}
