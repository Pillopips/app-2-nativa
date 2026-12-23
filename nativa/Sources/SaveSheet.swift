import SwiftUI
import UniformTypeIdentifiers

/// En qué formato sale una foto de la app.
enum ExportFormat: Int {
    case hdr, jpg, png

    var title: String {
        switch self { case .hdr: return "HDR"; case .jpg: return "JPG"; case .png: return "PNG" }
    }
    var ext: String {
        switch self { case .hdr: return "heic"; case .jpg: return "jpg"; case .png: return "png" }
    }
    var type: UTType {
        switch self { case .hdr: return .heic; case .jpg: return .jpeg; case .png: return .png }
    }
}

/// «Guardar y compartir»: la misma hoja en el editor y en el Estudio (con una foto o con varias). Formato, calidad y qué hacer.
struct SaveSheet: View {
    @ObservedObject var model: EditorModel
    let title: String
    let hdr: Bool                                   // ¿se puede elegir HDR?
    let note: String?                               // aviso propio del HDR (con varias fotos)
    @State var format: ExportFormat
    let draft: (() -> Void)?                        // solo en el editor: volver al Estudio sin exportar
    let save: (ExportFormat) -> Void
    let share: (ExportFormat) -> Void
    @Environment(\.dismiss) private var dismiss

    private static let qualities: [Double] = [0.85, 0.95, 1]
    private var formats: [ExportFormat] { hdr ? [.hdr, .jpg, .png] : [.jpg, .png] }

    private var about: String {
        switch format {
        case .hdr: return note ?? "Las luces brillan más en pantallas HDR; en las demás se ve normal."
        case .jpg: return "Se ve igual en todas partes y ocupa poco."
        case .png: return "Sin pérdida. Ocupa mucho más."
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.system(size: 18, weight: .bold)).foregroundStyle(Color.txt)
                .padding(.bottom, 18)
            field("Formato") {
                segments(formats.map(\.title), on: formats.firstIndex(of: format) ?? 0) { format = formats[$0] }
            }
            Text(about).font(.system(size: 12.5)).foregroundStyle(Color.mut)
                .frame(height: 34, alignment: .top).padding(.top, 8)
            field("Calidad") {
                segments(["Media", "Alta", "Máxima"], on: Self.qualities.firstIndex { abs($0 - model.exportQuality) < 0.001 } ?? 1) {
                    model.exportQuality = Self.qualities[$0]
                }
            }
            .disabled(format == .png).opacity(format == .png ? 0.35 : 1)
            HStack(spacing: 10) {
                action("Compartir", light: false) { share(format) }
                action("Guardar en Fotos", light: true) { save(format) }
            }
            .padding(.top, 24)
            if let draft {
                Button { dismiss(); draft() } label: {
                    Text("Guardar borrador y volver al Estudio").font(.system(size: 14, weight: .medium)).foregroundStyle(Color.mut)
                        .frame(maxWidth: .infinity).frame(height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain).padding(.top, 6)
            }
        }
        .padding(.horizontal, 20).padding(.top, 26)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color(hex: "#171719").ignoresSafeArea())
        .presentationDetents([.height(draft == nil ? 334 : 384)])
        .presentationDragIndicator(.visible)
    }

    private func action(_ t: String, light: Bool, _ run: @escaping () -> Void) -> some View {
        Button { dismiss(); run() } label: {
            Text(t).font(.system(size: 15, weight: .semibold))
                .foregroundStyle(light ? Color.chipOnTxt : Color.txt)
                .frame(maxWidth: .infinity).frame(height: 48)
                .background(light ? Color.chipOn : Color.raise2, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private func field<C: View>(_ t: String, @ViewBuilder _ c: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(t).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.soft)
            c()
        }
    }

    private func segments(_ opts: [String], on: Int, _ pick: @escaping (Int) -> Void) -> some View {
        HStack(spacing: 4) {
            ForEach(opts.indices, id: \.self) { i in
                Button { pick(i) } label: {
                    Text(opts[i]).font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(i == on ? Color.chipOnTxt : Color.soft)
                        .frame(maxWidth: .infinity).frame(height: 38)
                        .background(i == on ? Color.chipOn : Color.raise, in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
