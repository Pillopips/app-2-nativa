import PhotosUI
import SwiftUI

extension Color {
    init(hex: String) {
        var s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        if s.count == 3 { s = s.map { "\($0)\($0)" }.joined() }
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        self.init(red: Double((v >> 16) & 255) / 255, green: Double((v >> 8) & 255) / 255, blue: Double(v & 255) / 255)
    }
}

enum PanelTab: String, CaseIterable, Identifiable {
    case filters = "Filtros"
    case adjust = "Ajustes"
    var id: String { rawValue }
}

struct ContentView: View {
    @StateObject private var model = EditorModel()
    @State private var pick: PhotosPickerItem?
    @State private var tab: PanelTab = .filters

    var body: some View {
        VStack(spacing: 8) {
            header
            MetalCanvas(image: model.preview, tick: model.previewTick)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay { if model.busy { ProgressView().tint(.white) } }
            Text(model.info)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
            if model.hasPhoto {
                Picker("", selection: $tab) {
                    ForEach(PanelTab.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 12)
                Group {
                    if tab == .filters { FiltersPanel(model: model) } else { AdjustPanel(model: model) }
                }
                .frame(height: 210)
            }
        }
        .padding(.bottom, 6)
        .background(Color(red: 0.06, green: 0.06, blue: 0.07).ignoresSafeArea())
        .preferredColorScheme(.dark)
        .onChange(of: pick) { item in
            guard let item else { return }
            Task { await model.load(item) }
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Text("Editor 2 · v\(AppInfo.version)").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
            Spacer()
            PhotosPicker(selection: $pick, matching: .images, photoLibrary: .shared()) {
                Label("Abrir", systemImage: "photo")
            }
            .buttonStyle(.borderedProminent)
            Menu {
                Button("Guardar SDR (JPEG)") { Task { await model.export(hdr: false) } }
                Button("Guardar HDR (HEIC)") { Task { await model.export(hdr: true) } }
            } label: {
                Label("Exportar", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.bordered)
            .disabled(!model.hasPhoto || model.busy)
        }
        .padding(.horizontal, 12)
        .padding(.top, 4)
    }
}

struct FiltersPanel: View {
    @ObservedObject var model: EditorModel
    @State private var col = "Instant"
    private let lib = FilterLibrary.shared

    var body: some View {
        VStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(lib.collections, id: \.self) { c in
                        Button(c) { col = c }
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(col == c ? Color.white : Color.white.opacity(0.12), in: Capsule())
                            .foregroundStyle(col == c ? Color.black : Color.white)
                    }
                }
                .padding(.horizontal, 12)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    tile(name: "Sin filtro", colors: ["#333", "#999"], selected: model.edit.filterId == nil) {
                        model.edit.filterId = nil
                    }
                    ForEach(lib.filters.filter { $0.col == col }) { f in
                        tile(name: f.name, colors: f.c, selected: model.edit.filterId == f.id) {
                            model.edit.filterId = f.id
                        }
                    }
                }
                .padding(.horizontal, 12)
            }
            if model.edit.filterId != nil {
                HStack {
                    Text("Intensidad").font(.caption).frame(width: 80, alignment: .leading)
                    Slider(value: $model.edit.strength, in: 0...2)
                    Text(String(format: "%.0f%%", model.edit.strength * 100))
                        .font(.caption.monospacedDigit()).frame(width: 44, alignment: .trailing)
                }
                .padding(.horizontal, 12)
            }
            Spacer(minLength: 0)
        }
    }

    private func tile(name: String, colors: [String], selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(colors: colors.map { Color(hex: $0) }, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 64, height: 64)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(selected ? Color.white : Color.clear, lineWidth: 2))
                Text(name).font(.caption2).lineLimit(1).frame(width: 64)
            }
        }
        .buttonStyle(.plain)
    }
}

struct AdjustPanel: View {
    @ObservedObject var model: EditorModel
    @State private var group = "Luz"
    private let groups = ["Luz", "Detalle", "Color", "Look", "Tono dividido", "HSL"]
    private let hidden: Set<String> = ["skin", "skinRange"]

    var body: some View {
        VStack(spacing: 6) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(groups, id: \.self) { g in
                        Button(g) { group = g }
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(group == g ? Color.white : Color.white.opacity(0.12), in: Capsule())
                            .foregroundStyle(group == g ? Color.black : Color.white)
                    }
                }
                .padding(.horizontal, 12)
            }
            ScrollView {
                VStack(spacing: 2) {
                    ForEach(ParamTable.group(group).filter { !hidden.contains($0.def.id) }) { item in
                        row(item.index, item.def)
                    }
                }
                .padding(.horizontal, 12)
            }
        }
    }

    private func row(_ i: Int, _ d: ParamDef) -> some View {
        let b = Binding<Float>(get: { model.edit[i] }, set: { model.edit[i] = $0 })
        return HStack {
            Text(d.label).font(.caption).frame(width: 112, alignment: .leading)
                .onTapGesture(count: 2) { b.wrappedValue = d.def }
            Slider(value: b, in: d.min...d.max)
            Text(String(format: "%.2f", b.wrappedValue)).font(.caption.monospacedDigit()).frame(width: 44, alignment: .trailing)
        }
    }
}
