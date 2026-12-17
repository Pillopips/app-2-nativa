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

enum CamLens: String, CaseIterable, Identifiable {
    case ultra, wide, tele, front
    var id: String { rawValue }
    var label: String {
        switch self {
        case .ultra: return "0,5"
        case .wide: return "1×"
        case .tele: return "3"
        case .front: return "Frontal"
        }
    }
}

final class CameraController: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "camara")
    private var input: AVCaptureDeviceInput?
    private var onPhoto: ((Data, UTType) -> Void)?

    @Published var lens: CamLens = .wide
    @Published var format: CamFormat = {
        CamFormat(rawValue: UserDefaults.standard.string(forKey: "cam.format") ?? "") ?? .heic48
    }() {
        didSet { UserDefaults.standard.set(format.rawValue, forKey: "cam.format"); reconfigure() }
    }
    @Published var available: [CamLens] = []
    @Published var denied = false
    @Published var capturing = false
    @Published var bias: Float = 0
    @Published var note = ""            // p. ej. «48 MP solo con 1×»

    private func device(for l: CamLens) -> AVCaptureDevice? {
        switch l {
        case .ultra: return AVCaptureDevice.default(.builtInUltraWideCamera, for: .video, position: .back)
        case .wide: return AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
        case .tele: return AVCaptureDevice.default(.builtInTelephotoCamera, for: .video, position: .back)
        case .front: return AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
        }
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
        let avail = CamLens.allCases.filter { device(for: $0) != nil }
        DispatchQueue.main.async { self.available = avail }
        session.beginConfiguration()
        session.sessionPreset = .photo
        if session.outputs.isEmpty, session.canAddOutput(output) { session.addOutput(output) }
        session.commitConfiguration()
        setLensOnQueue(lens)
        if !session.isRunning { session.startRunning() }
    }

    func setLens(_ l: CamLens) {
        lens = l
        queue.async { self.setLensOnQueue(l) }
    }

    func reconfigure() { queue.async { self.setLensOnQueue(self.lens) } }

    /// Pone el objetivo y prepara el formato (48 MP, ProRAW) según lo que permita ese objetivo.
    private func setLensOnQueue(_ l: CamLens) {
        guard let dev = device(for: l), let inp = try? AVCaptureDeviceInput(device: dev) else { return }
        session.beginConfiguration()
        if let old = input { session.removeInput(old) }
        if session.canAddInput(inp) { session.addInput(inp); input = inp } else if let old = input { session.addInput(old) }
        session.sessionPreset = .photo
        let fmt = format
        var msg = ""
        // 48 MP: buscar un formato del objetivo que lo permita
        var dims = dev.activeFormat.supportedMaxPhotoDimensions.max { $0.width * $0.height < $1.width * $1.height }
        if fmt.is48 {
            let has48 = { (f: AVCaptureDevice.Format) in f.supportedMaxPhotoDimensions.contains { $0.width >= 8000 } }
            if !has48(dev.activeFormat), let f = dev.formats.first(where: has48) {
                if (try? dev.lockForConfiguration()) != nil { dev.activeFormat = f; dev.unlockForConfiguration() }
            }
            dims = dev.activeFormat.supportedMaxPhotoDimensions.max { $0.width * $0.height < $1.width * $1.height }
            if (dims?.width ?? 0) < 8000 { msg = "48 MP solo con el objetivo 1×: esta foto saldrá a 12 MP" }
        } else {
            dims = dev.activeFormat.supportedMaxPhotoDimensions.filter { $0.width <= 4032 }.max { $0.width * $0.height < $1.width * $1.height } ?? dims
        }
        if let d = dims { output.maxPhotoDimensions = d }
        output.maxPhotoQualityPrioritization = .quality
        if output.isAppleProRAWSupported { output.isAppleProRAWEnabled = fmt.isRaw }
        if fmt.isRaw && !output.isAppleProRAWEnabled { msg = "Este objetivo no tiene ProRAW: saldrá en HEIC" }
        session.commitConfiguration()
        let b = dev.exposureTargetBias
        DispatchQueue.main.async { self.note = msg; self.bias = b }
    }

    func focus(at p: CGPoint) {
        queue.async {
            guard let dev = self.input?.device, (try? dev.lockForConfiguration()) != nil else { return }
            if dev.isFocusPointOfInterestSupported { dev.focusPointOfInterest = p; dev.focusMode = .autoFocus }
            if dev.isExposurePointOfInterestSupported { dev.exposurePointOfInterest = p; dev.exposureMode = .autoExpose }
            dev.unlockForConfiguration()
        }
    }

    func setBias(_ v: Float) {
        bias = v
        queue.async {
            guard let dev = self.input?.device, (try? dev.lockForConfiguration()) != nil else { return }
            dev.setExposureTargetBias(max(dev.minExposureTargetBias, min(dev.maxExposureTargetBias, v)), completionHandler: nil)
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
            settings.photoQualityPrioritization = self.format.is48 ? .balanced : .quality
            if let conn = self.output.connection(with: .video), conn.isVideoMirroringSupported, self.lens == .front {
                conn.isVideoMirrored = true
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
    var onTap: (CGPoint, CGPoint) -> Void          // punto en la vista, punto para la cámara (0…1)
    var onShutterKey: () -> Void

    final class V: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var pl: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
        var onTap: ((CGPoint, CGPoint) -> Void)?
        @objc func tap(_ g: UITapGestureRecognizer) {
            let p = g.location(in: self)
            onTap?(p, pl.captureDevicePointConverted(fromLayerPoint: p))
        }
    }

    func makeUIView(context: Context) -> V {
        let v = V()
        v.pl.session = session
        v.pl.videoGravity = .resizeAspect
        v.backgroundColor = .black
        v.addGestureRecognizer(UITapGestureRecognizer(target: v, action: #selector(V.tap(_:))))
        if #available(iOS 17.2, *) {
            // los botones de volumen disparan
            let i = AVCaptureEventInteraction { ev in if ev.phase == .ended { onShutterKey() } }
            v.addInteraction(i)
        }
        return v
    }

    func updateUIView(_ v: V, context: Context) { v.onTap = onTap }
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
    @State private var showBias = false
    @State private var pick: PhotosPickerItem?
    @State private var askThird = false

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ZStack {
                CameraPreview(session: cam.session, onTap: { p, dp in
                    cam.focus(at: dp)
                    withAnimation(.easeOut(duration: 0.15)) { focusPt = p }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { withAnimation { focusPt = nil } }
                }, onShutterKey: shoot)
                .aspectRatio(3 / 4, contentMode: .fit)
                .overlay { if let g = ghost, double { ghostView(g) } }
                .overlay { grid }
                .overlay { levelLine }
                .overlay {
                    GeometryReader { _ in
                        if let p = focusPt {
                            RoundedRectangle(cornerRadius: 3).stroke(Color.yellow, lineWidth: 1.4).frame(width: 74, height: 74).position(p)
                        }
                    }
                }
                .overlay { if flash { Color.black.opacity(0.75) } }
                .overlay(alignment: .top) {
                    if !cam.note.isEmpty {
                        Text(cam.note).font(.system(size: 12, weight: .medium)).foregroundStyle(.white)
                            .padding(.horizontal, 12).padding(.vertical, 6).background(Color.black.opacity(0.6), in: Capsule()).padding(.top, 10)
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
            if showBias {
                HStack(spacing: 10) {
                    Text("Exposición").font(.system(size: 12)).foregroundStyle(Color.mut)
                    WebSlider(value: Binding(get: { cam.bias }, set: { cam.setBias($0) }), range: -2...2, origin: 0, label: nil,
                              valueText: String(format: "%+.1f", cam.bias).replacingOccurrences(of: ".", with: ","))
                }
                .padding(.horizontal, 22)
            }
            HStack(spacing: 8) {
                ForEach(cam.available.filter { $0 != .front }) { l in
                    Button { cam.setLens(l) } label: {
                        Text(l.label).font(.system(size: 12, weight: .bold))
                            .frame(width: 38, height: 38)
                            .background(Circle().fill(Color.white.opacity(cam.lens == l ? 0.22 : 0.08)))
                            .foregroundStyle(cam.lens == l ? Color.yellow : Color.white)
                    }
                }
            }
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
                HStack(spacing: 4) {
                    Button { withAnimation { showBias.toggle() } } label: { sideIcon("t-exp") }
                    if cam.available.contains(.front) {
                        Button { cam.setLens(cam.lens == .front ? .wide : .front) } label: { sideIcon("i-reset") }
                    }
                }
                .frame(width: 92)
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
