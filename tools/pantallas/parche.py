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
            if env["PRUEBA_MODO"] == "elegir" { selecting = true; selected = library.items.prefix(5).map(\\.id) }
            if env["PRUEBA_MODO"] == "editar", let f = library.items.first(where: { $0.edit.filterId != nil }) { await model.open(f.id) }
            print("PRUEBA LISTA")
        }''')
