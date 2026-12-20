import Foundation
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// Fotos que llegan de la cámara de la app y tomas de la doble exposición.
extension EditorModel {
    /// Nombre para las fotos de la cámara: CAM_20261217_201530.
    static func cameraName() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd_HHmmss"
        return "CAM_" + f.string(from: Date())
    }

    /// Guarda en el Estudio una foto hecha con la cámara (se queda aquí hasta que la exportes).
    @discardableResult
    func importCaptured(_ data: Data, type: UTType) -> UUID? {
        guard let it = library.add(data: data, type: type, assetId: nil, name: Self.cameraName()) else {
            info = "No hay espacio para guardar la foto"
            return nil
        }
        return it.id
    }

    /// Doble (o triple) exposición hecha con la cámara: la primera toma es la foto base y las demás van como tomas encima.
    /// Devuelve la foto creada (se abre en el editor).
    func importDouble(_ takes: [(Data, UTType)], mode: Int) async -> UUID? {
        guard let first = takes.first, let id = importCaptured(first.0, type: first.1), var it = library.item(id) else { return nil }
        busy = true
        defer { busy = false }
        var layers: [Layer] = []
        for (k, t) in takes.dropFirst().enumerated() {
            let data = t.0
            let name: String? = await Task.detached(priority: .userInitiated) { LayerImages.shared.store(data, maxSide: 4096, quality: 0.95) }.value
            guard let n = name else { continue }
            var L = Layer.take(img: n, name: "Toma \(k + 2)", mode: mode)
            if k > 0 { L.bev = 0 }
            layers.append(L)
        }
        it.edit.layers = layers
        library.update(id, edit: it.edit)
        return id
    }

    /// Tomas de la foto abierta (doble exposición).
    var takes: [Layer] { edit.layers.filter { $0.isTake } }

    /// Añade otra toma desde la galería a la foto abierta (hasta 3 tomas en total contando la foto).
    func addTake(_ pick: PhotosPickerItem) async {
        guard takes.count < 2 else { info = "Como mucho 3 tomas"; return }
        busy = true
        defer { busy = false }
        guard let data = try? await pick.loadTransferable(type: Data.self) else { info = "No se pudo leer la foto"; return }
        let name: String? = await Task.detached(priority: .userInitiated) { LayerImages.shared.store(data, maxSide: 4096, quality: 0.95) }.value
        guard let n = name else { info = "No se pudo usar esa foto"; return }
        let mode = takes.first?.blend ?? 15
        var L = Layer.take(img: n, name: "Toma \(takes.count + 2)", mode: mode)
        if let f = takes.first { L.ev = f.ev; L.bev = 0 }
        edit.layers.append(L)
        commit()
    }

    func updateTake(_ id: UUID, _ f: (inout Layer) -> Void) {
        guard let i = edit.layers.firstIndex(where: { $0.id == id }) else { return }
        f(&edit.layers[i])
    }

    /// Cambia el modo de todas las tomas (la doble exposición tiene un solo modo, como el sistema analógico que imita).
    func setTakeMode(_ mode: Int) {
        let ev = Layer.defaultEV(mode)
        var first = true
        for i in edit.layers.indices where edit.layers[i].isTake {
            edit.layers[i].blend = mode
            edit.layers[i].ev = ev
            edit.layers[i].bev = first ? Layer.defaultBaseEV(mode) : 0
            first = false
        }
        commit()
    }

    func removeTake(_ id: UUID) {
        let wasFirst = takes.first?.id == id
        let bev = takes.first?.bev ?? 0
        edit.layers.removeAll { $0.id == id }
        if wasFirst, let i = edit.layers.firstIndex(where: { $0.isTake }) { edit.layers[i].bev = bev }
        commit()
    }
}

/// Herramienta «Doble exposición»: modo (como el sistema analógico), exposición de cada toma, tamaño, film swap y blanco y negro.
/// Un dedo sobre la foto mueve la toma elegida.
struct DoubleExposurePanel: View {
    @ObservedObject var model: EditorModel
    @Binding var idx: Int
    @State private var pick: PhotosPickerItem?

    var body: some View {
        let tk = model.takes
        let k = min(max(idx, 0), max(tk.count - 1, 0))
        VStack(spacing: 6) {
            if tk.isEmpty {
                Text("Elige otra foto para exponerla encima, como en un carrete expuesto dos veces.")
                    .font(.system(size: 13)).foregroundStyle(Color.mut).multilineTextAlignment(.center).padding(.vertical, 6)
                addButton(title: "Añadir toma desde la galería")
            } else {
                let L = tk[k]
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Layer.deModes, id: \.0) { m in
                            WebPill(title: m.1, on: L.blend == m.0, height: 34) { model.setTakeMode(m.0) }
                        }
                    }
                }
                if tk.count > 1 {
                    HStack(spacing: 22) {
                        ForEach(tk.indices, id: \.self) { j in
                            Button { idx = j } label: {
                                Text("Toma \(j + 2)").font(.system(size: 13, weight: j == k ? .semibold : .regular))
                                    .foregroundStyle(j == k ? Color.white : Color.mut).frame(height: 30)
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }
                }
                evSlider("Toma 1", get: { tk.first?.bev ?? 0 }, set: { v in if let f = model.takes.first { model.updateTake(f.id) { $0.bev = v } } })
                evSlider("Toma \(k + 2)", get: { L.ev }, set: { v in model.updateTake(L.id) { $0.ev = v } })
                WebSlider(value: Binding(get: { model.takes.first { $0.id == L.id }?.s ?? 0 }, set: { v in model.updateTake(L.id) { $0.s = v } }),
                          range: -1...1, origin: 0, label: "Tamaño",
                          valueText: "\(Int((pow(2, L.s) * 100).rounded()))%", onEnd: { model.commit() })
                HStack(spacing: 6) {
                    WebPill(title: "Film swap", on: false, height: 34) {
                        // carrete reutilizado: la segunda pasada no cae en el mismo sitio
                        let dx = Float.random(in: 0.18...0.42) * (Bool.random() ? 1 : -1)
                        model.updateTake(L.id) { $0.x = dx; $0.y = Float.random(in: -0.03...0.03) }
                        model.commit()
                    }
                    WebPill(title: "Centrar", on: false, height: 34) {
                        model.updateTake(L.id) { $0.x = 0; $0.y = 0; $0.s = 0; $0.rot = 0 }
                        model.commit()
                    }
                    WebPill(title: "B/N", on: L.mono, height: 34) {
                        model.updateTake(L.id) { $0.mono.toggle() }
                        model.commit()
                    }
                    Spacer(minLength: 0)
                    Button { model.removeTake(L.id); idx = 0 } label: { Icon("i-trash", size: 20, lw: 1.6).frame(width: 40, height: 34) }
                        .foregroundStyle(Color.soft)
                }
                if tk.count < 2 { addButton(title: "Añadir 3.ª toma") }
                Text("Arrastra con un dedo sobre la foto para mover la toma.")
                    .font(.system(size: 11.5)).foregroundStyle(Color.dim).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .onChange(of: pick) { p in
            guard let p else { return }
            pick = nil
            Task { await model.addTake(p); idx = max(0, model.takes.count - 1) }
        }
    }

    private func evSlider(_ title: String, get: @escaping () -> Float, set: @escaping (Float) -> Void) -> some View {
        WebSlider(value: Binding(get: get, set: set), range: -2...2, origin: 0, label: title,
                  valueText: String(format: "%+.1f", get()).replacingOccurrences(of: ".", with: ","), onEnd: { model.commit() })
    }

    private func addButton(title: String) -> some View {
        PhotosPicker(selection: $pick, matching: .images, preferredItemEncoding: .current, photoLibrary: .shared()) {
            HStack(spacing: 8) {
                Icon("i-plus", size: 18, lw: 1.8)
                Text(title).font(.system(size: 13.5, weight: .semibold))
            }
            .foregroundStyle(Color.txt)
            .padding(.horizontal, 16).frame(height: 38)
            .background(Color.raise2, in: Capsule())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
