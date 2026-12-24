import Photos
import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Una foto elegida, venga de la pantalla de importar o del selector de iOS.
enum PickedPhoto {
    case asset(PHAsset)
    case item(PhotosPickerItem)

    /// El archivo tal cual está en Fotos (el RAW si lo hay; si está editada en Fotos, la editada), con su nombre y su identificador.
    func load() async -> (data: Data, name: String?, id: String?)? {
        switch self {
        case .item(let p):
            guard let d = try? await p.loadTransferable(type: Data.self) else { return nil }
            var name: String?
            let st = PHPhotoLibrary.authorizationStatus(for: .readWrite)
            if let id = p.itemIdentifier, st == .authorized || st == .limited,
               let a = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject {
                name = Self.name(PHAssetResource.assetResources(for: a))
            }
            return (d, name, p.itemIdentifier)
        case .asset(let a):
            let all = PHAssetResource.assetResources(for: a)
            let edited = all.first { $0.type == .fullSizePhoto }
            let raw = all.first { UTType($0.uniformTypeIdentifier)?.conforms(to: .rawImage) ?? false }
            let plain = all.first { $0.type == .photo } ?? all.first { $0.type == .alternatePhoto }
            guard let r = edited ?? raw ?? plain, let d = await Self.bytes(r) else { return nil }
            return (d, Self.name(all), a.localIdentifier)
        }
    }

    private static func name(_ all: [PHAssetResource]) -> String? {
        (all.first { $0.type == .photo } ?? all.first).map { ($0.originalFilename as NSString).deletingPathExtension }
    }

    private final class Box { var data = Data() }

    /// Lee el archivo (si está en iCloud, lo descarga).
    private static func bytes(_ r: PHAssetResource) async -> Data? {
        let opts = PHAssetResourceRequestOptions()
        opts.isNetworkAccessAllowed = true
        let box = Box()
        return await withCheckedContinuation { cont in
            PHAssetResourceManager.default().requestData(for: r, options: opts, dataReceivedHandler: { box.data.append($0) },
                                                         completionHandler: { e in cont.resume(returning: e == nil && !box.data.isEmpty ? box.data : nil) })
        }
    }
}

/// Elegir fotos del iPhone viéndolas enteras (al poner `ask` a true). Si la app no tiene permiso para verlas, abre el selector de iOS, que
/// no lo necesita.
struct PhotosFlow: ViewModifier {
    @Binding var ask: Bool
    var limit = 1
    let picked: ([PickedPhoto]) -> Void
    @State private var showOwn = false
    @State private var showSystem = false
    @State private var items: [PhotosPickerItem] = []

    func body(content: Content) -> some View {
        content
        .onChange(of: ask) { on in
            guard on else { return }
            ask = false
            Task {
                let st = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
                if st == .authorized || st == .limited { showOwn = true } else { showSystem = true }
            }
        }
        .fullScreenCover(isPresented: $showOwn) {
            ImportScreen(limit: limit) { picked($0.map { PickedPhoto.asset($0) }) }
        }
        .photosPicker(isPresented: $showSystem, selection: $items, maxSelectionCount: limit, matching: .images,
                      preferredItemEncoding: .current, photoLibrary: .shared())
        .onChange(of: items) { it in
            guard !it.isEmpty else { return }
            items = []
            picked(it.map { PickedPhoto.item($0) })
        }
    }
}

/// Botón que abre las fotos del iPhone.
struct PhotosButton<Label: View>: View {
    var limit = 1
    let picked: ([PickedPhoto]) -> Void
    @ViewBuilder let label: () -> Label
    @State private var ask = false

    var body: some View {
        Button { ask = true } label: { label() }
            .modifier(PhotosFlow(ask: $ask, limit: limit, picked: picked))
    }
}

// MARK: - Álbumes

@MainActor
final class AlbumList: NSObject, ObservableObject, PHPhotoLibraryChangeObserver {
    struct Album: Identifiable {
        let id: String
        let title: String
        let col: PHAssetCollection
    }

    @Published private(set) var list: [Album] = []
    @Published private(set) var assets: PHFetchResult<PHAsset>?
    @Published private(set) var raws = Set<String>()
    @Published var current = "" { didSet { if current != oldValue { fetch() } } }

    var title: String { list.first { $0.id == current }?.title ?? "Recientes" }
    let limited = PHPhotoLibrary.authorizationStatus(for: .readWrite) == .limited

    override init() {
        super.init()
        PHPhotoLibrary.shared().register(self)
        Task { await load() }
    }

    deinit { PHPhotoLibrary.shared().unregisterChangeObserver(self) }

    nonisolated func photoLibraryDidChange(_ change: PHChange) {
        Task { @MainActor in
            if let a = self.assets, let d = change.changeDetails(for: a) { self.assets = d.fetchResultAfterChanges }
        }
    }

    /// Solo fotos, de la más nueva a la más antigua.
    nonisolated private static func options(_ limit: Int = 0) -> PHFetchOptions {
        let o = PHFetchOptions()
        o.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)
        o.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        o.fetchLimit = limit
        return o
    }

    private func fetch() {
        guard let c = list.first(where: { $0.id == current }) else { return }
        assets = PHAsset.fetchAssets(in: c.col, options: Self.options())
    }

    private func load() async {
        let found: ([Album], Set<String>) = await Task.detached(priority: .userInitiated) { () -> ([Album], Set<String>) in
            var out: [Album] = [], raws = Set<String>()
            let smart: [(PHAssetCollectionSubtype, String)] = [(.smartAlbumUserLibrary, "Recientes"), (.smartAlbumFavorites, "Favoritos"), (.smartAlbumRAW, "RAW"),
                                                               (.smartAlbumDepthEffect, "Retratos"), (.smartAlbumScreenshots, "Capturas de pantalla")]
            for (sub, name) in smart {
                guard let c = PHAssetCollection.fetchAssetCollections(with: .smartAlbum, subtype: sub, options: nil).firstObject else { continue }
                if sub == .smartAlbumRAW {
                    PHAsset.fetchAssets(in: c, options: AlbumList.options()).enumerateObjects { a, _, _ in raws.insert(a.localIdentifier) }
                }
                // «Recientes» sale siempre; los demás, si tienen algo
                if sub == .smartAlbumUserLibrary || PHAsset.fetchAssets(in: c, options: AlbumList.options(1)).count > 0 {
                    out.append(Album(id: c.localIdentifier, title: name, col: c))
                }
            }
            PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: nil).enumerateObjects { c, _, _ in
                if PHAsset.fetchAssets(in: c, options: AlbumList.options(1)).count > 0 {
                    out.append(Album(id: c.localIdentifier, title: c.localizedTitle ?? "Álbum", col: c))
                }
            }
            return (out, raws)
        }.value
        list = found.0
        raws = found.1
        if current.isEmpty, let f = list.first { current = f.id }
    }
}

// MARK: - Pantalla de importar

/// Las fotos del iPhone, enteras (sin recortar en cuadrados), en tres columnas como el Estudio. Tocar elige; dos toques abren esa foto;
/// mantenerla pulsada la enseña a pantalla completa (PhotoViewer).
struct ImportScreen: View {
    let limit: Int
    let done: ([PHAsset]) -> Void
    @StateObject private var albums = AlbumList()
    @State private var picked: [String] = []
    @State private var lastTap: (id: String, at: Date)?
    @State private var viewing: Viewing?
    @State private var seen: Int?                 // la última que se ha visto a pantalla completa: al volver, la rejilla la enseña
    @Environment(\.dismiss) private var dismiss

    /// Lo que se está viendo a pantalla completa (con su lista: si la fototeca cambia mientras tanto, no se descoloca).
    private struct Viewing { let assets: PHFetchResult<PHAsset>; let start: Int }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Menu {
                    Picker("Álbum", selection: $albums.current) {
                        ForEach(albums.list) { a in Text(a.title).tag(a.id) }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(albums.title).font(.system(size: 16, weight: .semibold)).lineLimit(1)
                        Image(systemName: "chevron.down").font(.system(size: 11, weight: .bold))
                    }
                    .foregroundStyle(Color.txt)
                    .frame(maxWidth: 230).frame(height: 44)
                    .contentShape(Rectangle())
                }
                HStack {
                    Button { dismiss() } label: { Icon("i-x", size: 22, lw: 1.6).frame(width: 48, height: 48).contentShape(Rectangle()) }
                        .foregroundStyle(Color.txt)
                    Spacer()
                }
            }
            .padding(.horizontal, 6)
            .frame(height: 52)
            if albums.limited {
                Text("La app solo ve las fotos que le has dejado ver. Se cambia en Ajustes › Privacidad › Fotos.")
                    .font(.system(size: 11.5)).foregroundStyle(Color.mut).multilineTextAlignment(.center)
                    .padding(.horizontal, 30).padding(.bottom, 8)
            }
            if let a = albums.assets {
                if a.count == 0 {
                    Spacer()
                    Text("No hay fotos aquí").font(.system(size: 15)).foregroundStyle(Color.mut)
                    Spacer()
                } else {
                    AssetGrid(album: albums.current, assets: a, raws: albums.raws, picked: picked, seen: seen, tap: tap, hold: hold)
                        .ignoresSafeArea(edges: .bottom)
                }
            } else {
                Spacer()
                ProgressView().tint(.white)
                Spacer()
            }
        }
        .frame(maxWidth: .infinity)
        .background(Color.bg.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            if !picked.isEmpty {
                Button { finish(picked) } label: {
                    Text(picked.count == 1 ? "Importar 1 foto" : "Importar \(picked.count) fotos")
                        .font(.system(size: 15.5, weight: .semibold)).foregroundStyle(Color.chipOnTxt)
                        .padding(.horizontal, 30).frame(height: 50)
                        .background(Color.chipOn, in: Capsule())
                        .shadow(color: .black.opacity(0.5), radius: 12, y: 6)
                }
                .padding(.bottom, 22)
            }
        }
        .overlay {
            if let v = viewing {
                PhotoViewer(assets: v.assets, raws: albums.raws, start: v.start, limit: limit, picked: picked, toggle: { toggle($0.localIdentifier) }, finish: finish) { i in
                    seen = i
                    withAnimation(.easeOut(duration: 0.2)) { viewing = nil }
                }
                .transition(.opacity)
            }
        }
    }

    private func hold(_ i: Int) {
        guard viewing == nil, let a = albums.assets, i < a.count else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        lastTap = nil
        seen = nil
        withAnimation(.easeOut(duration: 0.18)) { viewing = Viewing(assets: a, start: i) }
    }

    private func toggle(_ id: String) {
        if let i = picked.firstIndex(of: id) { picked.remove(at: i) } else if picked.count < limit { picked.append(id) }
    }

    private func tap(_ a: PHAsset) {
        let id = a.localIdentifier
        if limit == 1 { finish([id]); return }
        // dos toques seguidos: esa foto, directa al editor
        if let l = lastTap, l.id == id, Date().timeIntervalSince(l.at) < 0.4, picked.allSatisfy({ $0 == id }) { finish([id]); return }
        lastTap = (id, Date())
        toggle(id)
    }

    private func finish(_ ids: [String]) {
        var by: [String: PHAsset] = [:]
        PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil).enumerateObjects { a, _, _ in by[a.localIdentifier] = a }
        let out = ids.compactMap { by[$0] }
        dismiss()
        if !out.isEmpty { done(out) }
    }
}

private struct AssetGrid: UIViewControllerRepresentable {
    let album: String
    let assets: PHFetchResult<PHAsset>
    let raws: Set<String>
    let picked: [String]
    let seen: Int?
    let tap: (PHAsset) -> Void
    let hold: (Int) -> Void

    func makeUIViewController(context: Context) -> AssetGridController { AssetGridController() }
    func updateUIViewController(_ vc: AssetGridController, context: Context) {
        vc.tap = tap
        vc.hold = hold
        vc.show(album, assets, raws: raws, picked: Set(picked))
        vc.reveal(seen)
    }
}

/// Rejilla de tres columnas con huecos de 3:4 y la foto entera dentro (UIKit: aguanta bien fototecas de decenas de miles de fotos).
final class AssetGridController: UICollectionViewController, UICollectionViewDataSourcePrefetching {
    var tap: (PHAsset) -> Void = { _ in }
    var hold: (Int) -> Void = { _ in }
    private var revealed: Int?
    private var album = ""
    private var assets: PHFetchResult<PHAsset>?
    private var raws = Set<String>()
    private var picked = Set<String>()
    private let images = PHCachingImageManager()
    private var thumb = CGSize(width: 390, height: 520)

    init() {
        let l = UICollectionViewFlowLayout()
        l.minimumInteritemSpacing = 3
        l.minimumLineSpacing = 3
        super.init(collectionViewLayout: l)
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError("sin storyboard") }

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.backgroundColor = .clear
        collectionView.indicatorStyle = .white
        collectionView.contentInset.bottom = 100
        collectionView.prefetchDataSource = self
        collectionView.register(AssetCell.self, forCellWithReuseIdentifier: "foto")
        let press = UILongPressGestureRecognizer(target: self, action: #selector(held(_:)))
        press.minimumPressDuration = 0.3               // como en el Estudio
        collectionView.addGestureRecognizer(press)
    }

    @objc private func held(_ g: UILongPressGestureRecognizer) {
        guard g.state == .began, let ip = collectionView.indexPathForItem(at: g.location(in: collectionView)) else { return }
        hold(ip.item)
    }

    /// Al volver de ver fotos a pantalla completa: si la última no está a la vista, la rejilla va hasta ella.
    func reveal(_ i: Int?) {
        guard i != revealed else { return }
        revealed = i
        guard let i, i < collectionView.numberOfItems(inSection: 0) else { return }
        let ip = IndexPath(item: i, section: 0)
        if !collectionView.indexPathsForVisibleItems.contains(ip) { collectionView.scrollToItem(at: ip, at: .centeredVertically, animated: false) }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let l = collectionViewLayout as? UICollectionViewFlowLayout, collectionView.bounds.width > 0 else { return }
        let n = max(3, (collectionView.bounds.width / 180).rounded(.down))          // en un iPad, más columnas
        let w = ((collectionView.bounds.width - 3 * (n - 1)) / n).rounded(.down)
        let s = CGSize(width: w, height: (w * 4 / 3).rounded())
        guard l.itemSize != s else { return }
        l.itemSize = s
        let k = view.window?.screen.scale ?? UIScreen.main.scale
        thumb = CGSize(width: s.width * k, height: s.height * k)
    }

    func show(_ album: String, _ a: PHFetchResult<PHAsset>, raws: Set<String>, picked: Set<String>) {
        let other = album != self.album, changed = a !== assets || raws != self.raws, marks = picked != self.picked
        self.album = album; assets = a; self.raws = raws; self.picked = picked
        if changed {
            collectionView.reloadData()
            if other { collectionView.setContentOffset(CGPoint(x: 0, y: -collectionView.adjustedContentInset.top), animated: false) }
        } else if marks {
            for c in collectionView.visibleCells { if let c = c as? AssetCell { c.mark(picked.contains(c.assetId)) } }
        }
    }

    override func collectionView(_ v: UICollectionView, numberOfItemsInSection section: Int) -> Int { assets?.count ?? 0 }

    override func collectionView(_ v: UICollectionView, cellForItemAt ip: IndexPath) -> UICollectionViewCell {
        let cell = v.dequeueReusableCell(withReuseIdentifier: "foto", for: ip)
        guard let c = cell as? AssetCell, let a = assets, ip.item < a.count else { return cell }
        let x = a.object(at: ip.item), id = x.localIdentifier
        images.cancelImageRequest(c.request)
        c.assetId = id
        c.image.image = nil
        c.raw.isHidden = !raws.contains(id)
        c.mark(picked.contains(id))
        c.request = images.requestImage(for: x, targetSize: thumb, contentMode: .aspectFit, options: Self.options) { [weak c] im, _ in
            if let c, let im, c.assetId == id { c.image.image = im }
        }
        return c
    }

    override func collectionView(_ v: UICollectionView, didSelectItemAt ip: IndexPath) {
        v.deselectItem(at: ip, animated: false)
        if let a = assets, ip.item < a.count { tap(a.object(at: ip.item)) }
    }

    private static let options: PHImageRequestOptions = {
        let o = PHImageRequestOptions()
        o.deliveryMode = .opportunistic
        o.resizeMode = .fast
        o.isNetworkAccessAllowed = true
        return o
    }()

    private func some(_ ips: [IndexPath]) -> [PHAsset] {
        guard let a = assets else { return [] }
        return ips.compactMap { $0.item < a.count ? a.object(at: $0.item) : nil }
    }

    func collectionView(_ v: UICollectionView, prefetchItemsAt ips: [IndexPath]) {
        images.startCachingImages(for: some(ips), targetSize: thumb, contentMode: .aspectFit, options: Self.options)
    }

    func collectionView(_ v: UICollectionView, cancelPrefetchingForItemsAt ips: [IndexPath]) {
        images.stopCachingImages(for: some(ips), targetSize: thumb, contentMode: .aspectFit, options: Self.options)
    }
}

final class AssetCell: UICollectionViewCell {
    let image = UIImageView()
    let raw = UILabel()
    private let shade = UIView()
    private let check = UIImageView(image: UIImage(systemName: "checkmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .bold)))
    var request: PHImageRequestID = PHInvalidImageRequestID
    var assetId = ""

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = UIColor(white: 0.075, alpha: 1)
        image.contentMode = .scaleAspectFit
        raw.text = "R"
        raw.font = .systemFont(ofSize: 12, weight: .bold)
        raw.textColor = .white
        raw.textAlignment = .center
        raw.backgroundColor = UIColor(white: 0, alpha: 0.55)
        raw.layer.cornerRadius = 5
        raw.clipsToBounds = true
        shade.backgroundColor = UIColor(white: 0, alpha: 0.45)          // la misma marca que en el Estudio
        shade.layer.borderColor = UIColor.white.cgColor
        shade.layer.borderWidth = 3
        check.tintColor = .black
        check.backgroundColor = .white
        check.contentMode = .center
        check.layer.cornerRadius = 12
        check.clipsToBounds = true
        for v in [image, raw, shade, check] { contentView.addSubview(v) }
        mark(false)
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError("sin storyboard") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let b = contentView.bounds
        image.frame = b
        shade.frame = b
        raw.frame = CGRect(x: b.maxX - 26, y: b.maxY - 26, width: 20, height: 20)
        check.frame = CGRect(x: b.maxX - 33, y: 9, width: 24, height: 24)
    }

    func mark(_ on: Bool) {
        shade.isHidden = !on
        check.isHidden = !on
    }
}
