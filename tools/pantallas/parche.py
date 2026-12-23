# Solo para las capturas de prueba en el simulador (el código de la app no lleva nada de esto).
def ed(p, a, b):
    s = open(p, encoding="utf-8").read(); assert s.count(a) == 1, (p, a, s.count(a)); open(p, "w", encoding="utf-8").write(s.replace(a, b))
S = "nativa/Sources/"
ed(S + "GalleryView.swift", "        .task { await model.ensureThumbnails() }", '''        .task {
            let env = ProcessInfo.processInfo.environment
            if let d = env["PRUEBA_FOTOS"], library.items.isEmpty {
                let fs = (try? FileManager.default.contentsOfDirectory(at: URL(fileURLWithPath: d), includingPropertiesForKeys: nil)) ?? []
                let fid = FilterLibrary.shared.filters.map(\\.id)
                for (i, f) in fs.sorted(by: { $0.path < $1.path }).enumerated() {
                    guard let data = try? Data(contentsOf: f), let it = library.add(data: data, type: .jpeg, assetId: nil, name: f.lastPathComponent) else { continue }
                    if i % 2 == 0 { var e = Edit(); e.filterId = fid[i % 4]; library.update(it.id, edit: e) }
                }
            }
            await model.ensureThumbnails()
            let modo = env["PRUEBA_MODO"] ?? ""
            if modo == "elegir" || modo == "guardar" { selecting = true; selected = library.items.prefix(modo == "guardar" ? 3 : 5).map(\\.id) }
            if modo == "guardar" { showSave = true }
            if ["editar", "dream", "capas", "capa", "siguiente"].contains(modo), let f = library.items.first(where: { $0.edit.filterId != nil }) { await model.open(f.id) }
            print("PRUEBA LISTA")
        }
        .fullScreenCover(isPresented: .constant(ProcessInfo.processInfo.environment["PRUEBA_MODO"] == "importar")) { ImportScreen(limit: 50) { _ in } }''')
ed(S + "ContentView.swift", "        .modifier(PhotosFlow(ask: $askLayerPhoto, picked: { addPhotoLayer($0) }))", '''        .modifier(PhotosFlow(ask: $askLayerPhoto, picked: { addPhotoLayer($0) }))
        .task {
            let modo = ProcessInfo.processInfo.environment["PRUEBA_MODO"] ?? ""
            if modo == "siguiente" { sheet = .next }
            if modo == "dream" { tab = .effects; fxCat = "dream"; model.pickFilter("fx:dream2"); open(Focus(title: "Dream", items: [], special: .strength)) }
            if modo == "capas" || modo == "capa" {
                tab = .effects; fxCat = "layers"
                var L = Layer.filter("fx:dream2"); L.op = 0.6
                model.edit.layers = [L, .leak()]; model.commit()
                if modo == "capa" { open(Focus(title: "Filtro", items: [], special: .layer, layerId: L.id)) }
            }
        }''')
