import PhotosUI
import SwiftUI

struct ContentView: View {
    @StateObject private var model = EditorModel()
    @State private var pick: PhotosPickerItem?

    var body: some View {
        VStack(spacing: 10) {
            MetalCanvas(source: model.source, sourceID: model.sourceID, adjustments: model.adjustments)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay { if model.busy { ProgressView().tint(.white) } }

            Text(model.info)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if model.source != nil {
                slider("Exposición", $model.adjustments.exposure, -2...2, 0)
                slider("Contraste", $model.adjustments.contrast, 0.5...1.5, 1)
                slider("Saturación", $model.adjustments.saturation, 0...2, 1)
            }

            HStack(spacing: 12) {
                PhotosPicker(selection: $pick, matching: .images, photoLibrary: .shared()) {
                    Label("Abrir foto", systemImage: "photo")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                Button {
                    Task { await model.export() }
                } label: {
                    Label("Exportar", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(model.source == nil || model.busy)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .background(Color(red: 0.06, green: 0.06, blue: 0.07).ignoresSafeArea())
        .preferredColorScheme(.dark)
        .onChange(of: pick) { item in
            guard let item else { return }
            Task { await model.load(item) }
        }
    }

    private func slider(_ title: String, _ value: Binding<Double>, _ range: ClosedRange<Double>, _ neutral: Double) -> some View {
        HStack {
            Text(title).font(.subheadline).frame(width: 90, alignment: .leading)
            Slider(value: value, in: range)
            Button { value.wrappedValue = neutral } label: { Image(systemName: "arrow.counterclockwise") }
                .buttonStyle(.plain)
        }
    }
}
