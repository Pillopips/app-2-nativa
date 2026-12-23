import SwiftUI

extension EditorModel {
    /// Capas de la foto abierta, de abajo arriba (sin las tomas de la doble exposición).
    var caps: [Layer] { edit.layers.filter { $0.over } }

    func updateLayer(_ id: UUID, _ f: (inout Layer) -> Void) {
        guard let i = edit.layers.firstIndex(where: { $0.id == id }) else { return }
        f(&edit.layers[i])
    }

    func removeLayer(_ id: UUID) {
        edit.layers.removeAll { $0.id == id }
        commit()
    }

    /// Sube o baja una capa un puesto entre las demás.
    func moveLayer(_ id: UUID, up: Bool) {
        let idx = edit.layers.indices.filter { edit.layers[$0].over }
        guard let k = idx.firstIndex(where: { edit.layers[$0].id == id }), idx.indices.contains(up ? k + 1 : k - 1) else { return }
        edit.layers.swapAt(idx[k], idx[up ? k + 1 : k - 1])
        commit()
    }
}

// MARK: - Fila de Capas (tercera pestaña de Efectos)

/// «+» para añadir y, detrás, una ficha por capa (la de más arriba, la primera), con el mismo aspecto que los preajustes.
struct LayersRow: View {
    @ObservedObject var model: EditorModel
    let add: () -> Void
    let openLayer: (Layer) -> Void

    var body: some View {
        let caps = model.caps
        if caps.count < Layer.maxCount {
            Button(action: add) { NewFormulaTile(title: "Añadir") }.buttonStyle(.plain)
        }
        ForEach(caps.reversed()) { L in
            Button { openLayer(L) } label: {
                PresetTile(name: L.title, image: image(L), colors: colors(L), on: false)
                    .opacity(L.vis ? 1 : 0.4)
            }
            .buttonStyle(.plain)
            .contextMenu {
                Button { model.updateLayer(L.id) { $0.vis.toggle() }; model.commit() } label: {
                    Label(L.vis ? "Ocultar" : "Mostrar", systemImage: L.vis ? "eye.slash" : "eye")
                }
                Button(role: .destructive) { model.removeLayer(L.id) } label: { Label("Eliminar", systemImage: "trash") }
            }
            .task { if L.kind == .look { model.loadThumb(L.look) } }
        }
        if caps.isEmpty {
            Text("Pon encima otro filtro, una foto, una fuga de luz o polvo, y elige cómo se mezcla y cuánto se nota.")
                .font(.system(size: 12.5)).foregroundStyle(Color.mut)
                .frame(width: 236, alignment: .leading).padding(.leading, 8)
        }
    }

    private func image(_ L: Layer) -> UIImage? {
        switch L.kind {
        case .look: return model.thumb(L.look)
        case .photo: return L.img.flatMap { LayerImages.shared.thumb($0) }
        case .leak, .dust: return nil
        }
    }

    private func colors(_ L: Layer) -> [String] {
        switch L.kind {
        case .look: return L.look.flatMap { PresetCatalog.entry($0)?.colors } ?? ["#3a3a40", "#7c7c84"]
        case .photo: return ["#2c2c31", "#55555c"]
        case .leak: return ["#7a2a12", "#ff9a4a"]
        case .dust: return ["#26262a", "#8e8e95"]
        }
    }
}

// MARK: - Controles de una capa

/// Qué lleva, cómo se mezcla y cuánto se nota.
struct LayerPanel: View {
    @ObservedObject var model: EditorModel
    let id: UUID
    let onRemove: () -> Void
    @State private var cat = "all"

    private var layer: Layer? { model.edit.layers.first { $0.id == id } }

    private func bind(_ kp: WritableKeyPath<Layer, Float>, _ k: Float = 1) -> Binding<Float> {
        Binding(get: { (layer?[keyPath: kp] ?? 0) * k }, set: { v in model.updateLayer(id) { $0[keyPath: kp] = v / k } })
    }

    private func change(_ f: (inout Layer) -> Void) {
        model.updateLayer(id, f)
        model.commit()
    }

    private func percent(_ v: Float) -> String { "\(Int((v * 100).rounded()))%" }

    var body: some View {
        if let L = layer {
            switch L.kind {
            case .look: looks(L)
            case .photo: photo(L)
            case .leak: leak(L)
            case .dust:
                WebSlider(value: bind(\.amt, 100), range: 0...100, origin: 60, label: "Cantidad", valueText: percent(L.amt), onEnd: { model.commit() })
            }
            if L.kind != .dust {
                pills {
                    ForEach(Layer.mixes, id: \.0) { m in
                        WebPill(title: m.1, on: L.blend == m.0, height: 34) { change { $0.blend = m.0 } }
                    }
                }
            }
            WebSlider(value: bind(\.op, 100), range: 0...100, origin: 100, label: "Opacidad", valueText: percent(L.op), onEnd: { model.commit() })
            HStack(spacing: 6) {
                if L.kind == .leak || L.kind == .dust {
                    WebPill(title: "Otra", on: false, height: 34) {
                        change { $0.seed = Layer.randomSeed(); if $0.kind == .leak { $0.angle = Float.random(in: 0..<360).rounded() } }
                    }
                }
                if model.caps.count > 1 {
                    WebPill(title: "Subir", on: false, height: 34) { model.moveLayer(id, up: true) }
                        .disabled(model.caps.last?.id == id).opacity(model.caps.last?.id == id ? 0.35 : 1)
                    WebPill(title: "Bajar", on: false, height: 34) { model.moveLayer(id, up: false) }
                        .disabled(model.caps.first?.id == id).opacity(model.caps.first?.id == id ? 0.35 : 1)
                }
                Spacer(minLength: 0)
                Button { change { $0.vis.toggle() } } label: {
                    Icon(L.vis ? "i-eye" : "i-eyeoff", size: 21, lw: 1.6).frame(width: 44, height: 40).contentShape(Rectangle())
                }
                .accessibilityLabel(L.vis ? "Ocultar la capa" : "Mostrar la capa")
                Button { model.removeLayer(id); onRemove() } label: { Icon("i-trash", size: 20, lw: 1.6).frame(width: 44, height: 40).contentShape(Rectangle()) }
                    .accessibilityLabel("Eliminar la capa")
            }
            .foregroundStyle(Color.soft)
        }
    }

    private func pills<C: View>(@ViewBuilder _ c: () -> C) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) { c() }.padding(.horizontal, 26)
        }
        .padding(.horizontal, -26)
    }

    // la misma foto con otro preajuste: las mismas fichas que en Preajustes y en Dream
    @ViewBuilder private func looks(_ L: Layer) -> some View {
        TextTabs(items: [("all", "Todos"), ("vsco", "VSCO"), ("film", "Película"), ("trend", "Tendencia"), ("look", "Looks"), ("dream", "Dream")], sel: cat) { cat = $0 }
            .padding(.horizontal, -26)
        FilterStrip(model: model, cat: cat, openStrength: { _ in }, layer: (L.look, { f in change { $0.look = f } }))
            .frame(height: 100)
            .padding(.horizontal, -26)
            .id(cat)
            .onAppear { if cat == "all", let f = L.look, let h = PresetCatalog.home(f) { cat = h } }
    }

    @ViewBuilder private func photo(_ L: Layer) -> some View {
        WebSlider(value: bind(\.s), range: -2...2, origin: 0, label: "Tamaño", valueText: "\(Int((pow(2, L.s) * 100).rounded()))%", onEnd: { model.commit() })
        WebSlider(value: bind(\.rot), range: -180...180, origin: 0, label: "Giro", valueText: "\(Int(L.rot.rounded()))°", onEnd: { model.commit() })
        pills {
            WebPill(title: "Espejo", on: L.fx, height: 34) { change { $0.fx.toggle() } }
            WebPill(title: "B/N", on: L.mono, height: 34) { change { $0.mono.toggle() } }
            WebPill(title: "Centrar", on: false, height: 34) { change { $0.s = 0; $0.rot = 0; $0.x = 0; $0.y = 0 } }
        }
    }

    @ViewBuilder private func leak(_ L: Layer) -> some View {
        pills {
            ForEach(UIData.leakTypes.indices, id: \.self) { k in
                WebPill(title: UIData.leakTypes[k], on: L.type == k, height: 34) { change { $0.type = k } }
            }
        }
        WebSlider(value: bind(\.hue), range: 0...360, origin: nil, hue: true, label: "Color", valueText: "\(Int(L.hue.rounded()))°", onEnd: { model.commit() })
    }
}
