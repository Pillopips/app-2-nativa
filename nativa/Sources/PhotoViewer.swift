import Photos
import SwiftUI
import UIKit

/// Una foto del iPhone a pantalla completa, sin salir de la pantalla de importar (se abre manteniéndola pulsada): dos dedos o dos toques la
/// amplían, de lado se pasa a la siguiente, hacia abajo se cierra, y se elige desde aquí mismo.
struct PhotoViewer: View {
    let assets: PHFetchResult<PHAsset>
    let raws: Set<String>
    let start: Int
    let limit: Int
    let picked: [String]
    let toggle: (PHAsset) -> Void
    let finish: ([String]) -> Void
    let close: (Int) -> Void
    @State private var index: Int
    @State private var fade: CGFloat = 1          // al arrastrar hacia abajo se va viendo la rejilla de detrás

    init(assets: PHFetchResult<PHAsset>, raws: Set<String>, start: Int, limit: Int, picked: [String], toggle: @escaping (PHAsset) -> Void,
         finish: @escaping ([String]) -> Void, close: @escaping (Int) -> Void) {
        self.assets = assets; self.raws = raws; self.start = start; self.limit = limit; self.picked = picked
        self.toggle = toggle; self.finish = finish; self.close = close
        _index = State(initialValue: start)
    }

    private var asset: PHAsset? { index >= 0 && index < assets.count ? assets.object(at: index) : nil }

    var body: some View {
        let id = asset?.localIdentifier ?? "", on = picked.contains(id)
        ZStack {
            Color.bg.opacity(fade).ignoresSafeArea()
            PhotoPager(assets: assets, start: start, moved: { index = $0 }, dragged: { fade = $0 }, closed: { close(index) })
                .ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button { close(index) } label: {
                        Icon("i-x", size: 22, lw: 1.8).frame(width: 40, height: 40)
                            .background(Color.black.opacity(0.5), in: Circle())
                            .frame(width: 52, height: 52).contentShape(Rectangle())
                    }
                    .accessibilityLabel("Volver a las fotos")
                    Spacer()
                    if raws.contains(id) {
                        Text("RAW").font(.system(size: 11.5, weight: .bold))
                            .padding(.horizontal, 9).frame(height: 24)
                            .background(Color.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 6))
                            .padding(.trailing, 12)
                    }
                }
                .foregroundStyle(Color.white)
                .padding(.horizontal, 4)
                Spacer()
                HStack(spacing: 10) {
                    if limit == 1 {
                        pill("Usar esta foto") { finish([id]) }
                    } else {
                        Button { if let a = asset { toggle(a) } } label: {
                            HStack(spacing: 9) {
                                ZStack {
                                    Circle().fill(on ? Color.white : Color.clear)
                                    Circle().strokeBorder(Color.white, lineWidth: 1.6)
                                    if on { Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(Color.black) }
                                }
                                .frame(width: 22, height: 22)
                                Text(on ? "Elegida" : "Elegir").font(.system(size: 15.5, weight: .semibold))
                            }
                            .foregroundStyle(Color.white)
                            .padding(.leading, 16).padding(.trailing, 20).frame(height: 50)
                            .background(Color(hex: "#2c2c31"), in: Capsule())
                            .shadow(color: .black.opacity(0.5), radius: 12, y: 6)
                        }
                        if !picked.isEmpty {
                            pill(picked.count == 1 ? "Importar 1 foto" : "Importar \(picked.count) fotos") { finish(picked) }
                        }
                    }
                }
                .padding(.bottom, 22)
            }
            .opacity(fade < 0.98 ? 0 : 1)
            .animation(.easeOut(duration: 0.15), value: fade < 0.98)
        }
    }

    private func pill(_ t: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(t).font(.system(size: 15.5, weight: .semibold)).foregroundStyle(Color.chipOnTxt)
                .padding(.horizontal, 24).frame(height: 50)
                .background(Color.chipOn, in: Capsule())
                .shadow(color: .black.opacity(0.5), radius: 12, y: 6)
        }
    }
}

private struct PhotoPager: UIViewControllerRepresentable {
    let assets: PHFetchResult<PHAsset>
    let start: Int
    let moved: (Int) -> Void
    let dragged: (CGFloat) -> Void
    let closed: () -> Void

    func makeUIViewController(context: Context) -> PhotoPagerController { PhotoPagerController(assets: assets, start: start) }
    func updateUIViewController(_ vc: PhotoPagerController, context: Context) {
        vc.moved = moved; vc.dragged = dragged; vc.closed = closed
    }
}

/// Las fotos una al lado de otra (UIKit: solo tiene cargadas la que se ve y las dos vecinas).
final class PhotoPagerController: UIPageViewController, UIPageViewControllerDataSource, UIPageViewControllerDelegate, UIGestureRecognizerDelegate {
    var moved: (Int) -> Void = { _ in }
    var dragged: (CGFloat) -> Void = { _ in }
    var closed: () -> Void = {}
    private let assets: PHFetchResult<PHAsset>
    private let start: Int
    private lazy var drag = UIPanGestureRecognizer(target: self, action: #selector(pull(_:)))

    init(assets: PHFetchResult<PHAsset>, start: Int) {
        self.assets = assets; self.start = start
        super.init(transitionStyle: .scroll, navigationOrientation: .horizontal, options: [.interPageSpacing: 18])
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError("sin storyboard") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        dataSource = self
        delegate = self
        drag.delegate = self
        drag.maximumNumberOfTouches = 1
        view.addGestureRecognizer(drag)
        if let p = page(start) { setViewControllers([p], direction: .forward, animated: false) }
    }

    private func page(_ i: Int) -> PhotoPage? {
        i >= 0 && i < assets.count ? PhotoPage(asset: assets.object(at: i), index: i) : nil
    }

    func pageViewController(_ p: UIPageViewController, viewControllerBefore vc: UIViewController) -> UIViewController? { (vc as? PhotoPage).flatMap { page($0.index - 1) } }
    func pageViewController(_ p: UIPageViewController, viewControllerAfter vc: UIViewController) -> UIViewController? { (vc as? PhotoPage).flatMap { page($0.index + 1) } }

    func pageViewController(_ p: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers old: [UIViewController], transitionCompleted done: Bool) {
        guard done, let now = viewControllers?.first as? PhotoPage else { return }
        for o in old { (o as? PhotoPage)?.fit(animated: false) }
        moved(now.index)
    }

    // MARK: arrastrar hacia abajo para cerrar

    func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
        guard g === drag else { return true }
        guard let p = viewControllers?.first as? PhotoPage, !p.zoomed else { return false }      // ampliada, un dedo mueve la foto
        let v = drag.velocity(in: view)
        return v.y > 0 && v.y > 1.4 * abs(v.x)
    }

    @objc private func pull(_ g: UIPanGestureRecognizer) {
        guard let p = viewControllers?.first as? PhotoPage else { return }
        let t = g.translation(in: view), h = max(view.bounds.height, 1), y = max(0, t.y)
        switch g.state {
        case .began, .changed:
            let k = 1 - 0.35 * min(1, y / h)
            p.scroll.transform = CGAffineTransform(translationX: t.x, y: y).scaledBy(x: k, y: k)
            dragged(1 - min(0.9, 1.6 * y / h))
        case .ended where y > 0.16 * h || g.velocity(in: view).y > 1000:
            closed()
        default:
            UIView.animate(withDuration: 0.28, delay: 0, usingSpringWithDamping: 0.86, initialSpringVelocity: 0) { p.scroll.transform = .identity }
            dragged(1)
        }
    }
}

/// Una página: la foto entera, que se amplía con dos dedos o con dos toques.
final class PhotoPage: UIViewController, UIScrollViewDelegate {
    let asset: PHAsset
    let index: Int
    let scroll = UIScrollView()
    private let image = UIImageView()
    private let spinner = UIActivityIndicatorView(style: .medium)
    private var request: PHImageRequestID = PHInvalidImageRequestID
    private var side: CGFloat = 0                 // lado largo pedido hasta ahora, en píxeles
    private var laid = CGSize.zero
    private var good = false                      // ya ha llegado la versión buena

    init(asset: PHAsset, index: Int) {
        self.asset = asset; self.index = index
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError("sin storyboard") }

    deinit { PHImageManager.default().cancelImageRequest(request) }

    var zoomed: Bool { scroll.zoomScale > scroll.minimumZoomScale + 0.01 }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        scroll.delegate = self
        scroll.showsVerticalScrollIndicator = false
        scroll.showsHorizontalScrollIndicator = false
        scroll.contentInsetAdjustmentBehavior = .never
        scroll.decelerationRate = .fast
        scroll.panGestureRecognizer.isEnabled = false          // sin ampliar, un dedo pasa de foto o cierra
        scroll.isAccessibilityElement = true
        scroll.accessibilityLabel = "Foto a pantalla completa"
        image.contentMode = .scaleAspectFit
        image.clipsToBounds = true
        scroll.addSubview(image)
        view.addSubview(scroll)
        spinner.color = .white
        spinner.hidesWhenStopped = true
        view.addSubview(spinner)
        let two = UITapGestureRecognizer(target: self, action: #selector(twice(_:)))
        two.numberOfTapsRequired = 2
        scroll.addGestureRecognizer(two)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let b = view.bounds
        guard b.width > 0, b.height > 0, laid != b.size else { return }
        laid = b.size
        scroll.zoomScale = 1
        scroll.bounds.size = b.size                            // (no `frame`: al arrastrar lleva una transformación)
        scroll.center = CGPoint(x: b.midX, y: b.midY)
        spinner.center = CGPoint(x: b.midX, y: b.midY)
        let w = CGFloat(max(asset.pixelWidth, 1)), h = CGFloat(max(asset.pixelHeight, 1)), k = min(b.width / w, b.height / h)
        let s = CGSize(width: w * k, height: h * k), px = view.window?.screen.scale ?? UIScreen.main.scale
        image.frame = CGRect(origin: .zero, size: s)
        scroll.contentSize = s
        scroll.minimumZoomScale = 1
        scroll.maximumZoomScale = max(3, 1.5 / (k * px))       // hasta ver los píxeles de la foto
        center()
        load(max(s.width, s.height) * px)
    }

    /// Pide la foto a ese tamaño (en píxeles). Llega primero una versión rápida y luego la buena; si está en iCloud, la descarga.
    private func load(_ long: CGFloat) {
        let full = CGFloat(max(asset.pixelWidth, asset.pixelHeight)), want = min(long, full, 6000)
        guard want > side * 1.05 else { return }
        side = want
        let k = want / max(full, 1), o = PHImageRequestOptions()
        o.deliveryMode = .opportunistic
        o.resizeMode = .exact
        o.isNetworkAccessAllowed = true
        if image.image == nil {                                 // si tarda (iCloud), se nota que está en ello
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in if let self, !self.good { self.spinner.startAnimating() } }
        }
        PHImageManager.default().cancelImageRequest(request)
        request = PHImageManager.default().requestImage(for: asset, targetSize: CGSize(width: CGFloat(asset.pixelWidth) * k, height: CGFloat(asset.pixelHeight) * k),
                                                        contentMode: .aspectFit, options: o) { [weak self] im, info in
            guard let self else { return }
            let quick = (info?[PHImageResultIsDegradedKey] as? Bool) ?? false
            // una versión rápida no sustituye a otra mejor que ya esté puesta
            if let im, !quick || self.image.image == nil { self.image.image = im }
            if !quick { self.good = true; self.spinner.stopAnimating() }
        }
    }

    private func center() {
        let b = scroll.bounds.size, c = scroll.contentSize
        scroll.contentInset = UIEdgeInsets(top: max(0, (b.height - c.height) / 2), left: max(0, (b.width - c.width) / 2),
                                           bottom: max(0, (b.height - c.height) / 2), right: max(0, (b.width - c.width) / 2))
    }

    func viewForZooming(in s: UIScrollView) -> UIView? { image }

    func scrollViewDidZoom(_ s: UIScrollView) {
        center()
        s.panGestureRecognizer.isEnabled = zoomed
    }

    func scrollViewDidEndZooming(_ s: UIScrollView, with view: UIView?, atScale k: CGFloat) {
        s.panGestureRecognizer.isEnabled = zoomed
        // ampliada: hace falta la foto más grande para que se vea nítida
        if k > 1.2 { load(max(image.bounds.width, image.bounds.height) * k * (self.view.window?.screen.scale ?? 3)) }
    }

    func fit(animated: Bool) { scroll.setZoomScale(1, animated: animated) }

    @objc private func twice(_ g: UITapGestureRecognizer) {
        if zoomed { fit(animated: true); return }
        let p = g.location(in: image), z = min(scroll.maximumZoomScale, 2.5), b = scroll.bounds.size
        scroll.zoom(to: CGRect(x: p.x - b.width / z / 2, y: p.y - b.height / z / 2, width: b.width / z, height: b.height / z), animated: true)
    }
}
