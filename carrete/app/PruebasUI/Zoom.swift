import XCTest

/// Dedos de verdad sobre el zoom: pellizcar, arrastrar por los botones y tocarlos.
final class Zoom: XCTestCase {
    private let e = ProcessInfo.processInfo.environment
    private func abre(_ cam: String, _ args: [String] = ["-x3", "NO"]) -> XCUIApplication {
        continueAfterFailure = true
        let a = XCUIApplication(); a.launchArguments = args; a.launchEnvironment = ["PRUEBA_MODO": "objetivos", "PRUEBA_CAM": cam, "PRUEBA_VISOR": e["PRUEBA_VISOR"] ?? "", "PRUEBA_SALIDA": e["SALIDA"] ?? ""]; a.launch(); sleep(3); return a
    }
    private func letrero(_ a: XCUIApplication) -> String {
        let t = a.staticTexts.matching(NSPredicate(format: "label CONTAINS ', ' AND label ENDSWITH ' mm'")).firstMatch
        return t.waitForExistence(timeout: 10) ? t.label : "?"
    }
    private func mm(_ s: String) -> Int { Int(s.split(separator: " ").dropLast().last ?? "") ?? -1 }
    private func boton(_ a: XCUIApplication, _ x: Int) -> XCUIElement { a.buttons["Zoom a \(x) milímetros"] }
    private func captura(_ n: String) { if let d = e["SALIDA"] { try? XCUIScreen.main.screenshot().image.jpegData(compressionQuality: 0.8)?.write(to: URL(fileURLWithPath: d + "/" + n + ".jpg")) } }

    func testCompacta() {
        let a = abre("compacta"); XCTAssertEqual(mm(letrero(a)), 24); var v: [Int] = []
        let z = a.otherElements["zona"]; XCTAssert(z.exists)
        for k in [1.2, 1.2, 0.7, 0.7, 4.0, 0.5] { let antes = v.last ?? 24; z.pinch(withScale: k, velocity: k > 1 ? 0.6 : -0.6); sleep(1); v.append(mm(letrero(a))); print("ZOOM compacta, pellizco x\(k):", antes, "->", letrero(a))
            if k > 1 { XCTAssertGreaterThanOrEqual(v.last!, antes) } else { XCTAssertLessThan(v.last!, max(antes, 14), "no cierra el zoom") }
            if v.count == 1 { captura("8-zoom-compacta") } }
        XCTAssert(v.allSatisfy { (13...70).contains($0) }); XCTAssert(v.contains { ![13, 24, 48, 70].contains($0) }, "solo pasa por los botones")
        boton(a, 24).tap(); sleep(1); XCTAssertEqual(mm(letrero(a)), 24)
        boton(a, 24).press(forDuration: 0.05, thenDragTo: boton(a, 48)); sleep(1); let d = letrero(a); print("ZOOM compacta, arrastrando por los botones:", d); XCTAssertGreaterThan(mm(d), 27)
        boton(a, 48).tap(); sleep(1); XCTAssertEqual(mm(letrero(a)), 48); XCTAssertFalse(boton(a, 77).exists, "el x3 sale sin haberlo activado")
    }
    /// El 0,5 normal y en redondo.
    func testMedio() {
        let a = abre("compacta"), r = a.buttons["Redondo"]; XCTAssertFalse(r.exists)
        boton(a, 13).tap(); sleep(1); XCTAssertEqual(mm(letrero(a)), 13); XCTAssert(r.exists)
        r.tap(); sleep(1); captura("9-redondo"); XCTAssert(r.isSelected); a.buttons["Disparar"].tap()
        let as1 = a.buttons["asoma"]; XCTAssert(as1.waitForExistence(timeout: 40), "no se asoma la prueba"); as1.tap(); sleep(1); captura("9-redondo-prueba"); a.buttons["Disparar"].tap(); sleep(1)
        r.tap(); sleep(1); XCTAssertFalse(r.isSelected); XCTAssertEqual(mm(letrero(a)), 13); r.tap()
        boton(a, 24).tap(); sleep(1); XCTAssertFalse(r.exists); XCTAssertEqual(mm(letrero(a)), 24); boton(a, 13).tap(); sleep(1); XCTAssertFalse(r.isSelected, "sigue redondo tras cambiar de zoom"); print("ZOOM medio: bien")
    }
    /// Cinco toques seguidos en el disparador: salen las cinco, la prueba se asoma sin tapar y se puede seguir disparando.
    func testRafaga() {
        let a = abre("compacta"), d = a.buttons["Disparar"]; XCTAssert(d.waitForExistence(timeout: 10))
        let tapa = a.buttons.matching(NSPredicate(format: "label CONTAINS 'Ver tus carretes'")).firstMatch
        let quedan = { Int(tapa.label.components(separatedBy: "quedan ").last?.prefix { $0.isNumber } ?? "") ?? -1 }
        XCTAssertEqual(quedan(), 12)
        let t = Date(); d.tap(withNumberOfTaps: 5, numberOfTouches: 1); print("ZOOM ráfaga: cinco toques, quedan", quedan(), "a los", Date().timeIntervalSince(t)); XCTAssertEqual(quedan(), 7)
        let as1 = a.buttons["asoma"]; XCTAssert(as1.waitForExistence(timeout: 40), "no se asoma la prueba"); captura("10-rafaga"); XCTAssert(d.isHittable)
        d.tap(); XCTAssertEqual(quedan(), 6)
        if as1.waitForExistence(timeout: 40) { as1.tap(); sleep(1); captura("11-prueba-grande"); d.tap(); sleep(1); captura("12-tras-disparar"); print("ZOOM ráfaga: disparando con la prueba en grande, quedan", quedan()); XCTAssertEqual(quedan(), 5) } else { XCTFail("la prueba no vuelve a asomarse") }
        sleep(8); print("ZOOM ráfaga, al final quedan", quedan()); XCTAssertEqual(quedan(), 5)
    }
    func testReflex() {
        let a = abre("reflex"); XCTAssertEqual(letrero(a), "Réflex, 48 mm")
        a.otherElements["zona"].pinch(withScale: 1.2, velocity: 0.6); sleep(1); let z = letrero(a); print("ZOOM réflex, pellizco:", z); XCTAssert(mm(z) > 48 && mm(z) <= 70)
        boton(a, 24).tap(); sleep(1); XCTAssertEqual(letrero(a), "Réflex, 24 mm")
    }
    func testX3() {
        let a = abre("reflex", ["-x3", "YES"]); XCTAssert(boton(a, 77).exists); boton(a, 77).tap(); sleep(1); XCTAssertEqual(letrero(a), "Réflex, 77 mm"); captura("9-x3")
        a.otherElements["zona"].pinch(withScale: 3, velocity: 1); sleep(1); let z = letrero(a); print("ZOOM réflex con x3, pellizco:", z); XCTAssert(mm(z) > 77 && mm(z) <= 135)
    }
    func testOpciones() {
        let a = abre("compacta", []); a.buttons.matching(NSPredicate(format: "label CONTAINS 'Ver tus carretes'")).firstMatch.tap(); sleep(1)
        a.buttons["Opciones"].tap(); sleep(1); let raw = a.buttons.matching(NSPredicate(format: "label BEGINSWITH 'RAW'")).firstMatch, foto = a.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Foto normal'")).firstMatch
        XCTAssert(foto.isSelected, "de serie no es la foto normal"); raw.tap(); XCTAssert(raw.isSelected); XCTAssertFalse(foto.isSelected); foto.tap()
        let s = a.switches["Usar el x3 del iPhone"]; for _ in 0..<7 where !s.isHittable { a.swipeUp() }; XCTAssertEqual(s.value as? String, "0", "el x3 no viene apagado"); s.switches.firstMatch.exists ? s.switches.firstMatch.tap() : s.tap(); sleep(1); XCTAssertEqual(s.value as? String, "1"); captura("13-opciones-tocadas")
        a.buttons["Cerrar"].firstMatch.tap(); sleep(1); a.buttons["Cámara"].tap(); sleep(1); XCTAssert(boton(a, 77).exists, "el x3 no aparece al activarlo"); print("ZOOM opciones: bien")
    }
    private func lanza(_ env: [String: String], _ args: [String] = []) -> XCUIApplication {
        continueAfterFailure = true
        let a = XCUIApplication(); a.launchArguments = args; a.launchEnvironment = env.merging(["PRUEBA_VISOR": e["PRUEBA_VISOR"] ?? "", "PRUEBA_SALIDA": e["SALIDA"] ?? "", "PRUEBA_FOTOS": e["PRUEBA_FOTOS"] ?? ""]) { x, _ in x }; a.launch(); sleep(3); return a
    }
    private func toca(_ s: XCUIElement) { s.switches.firstMatch.exists ? s.switches.firstMatch.tap() : s.tap() }
    /// El visor con el carrete: apagado de serie, se enciende en Opciones y aparece en la cámara.
    func testVisor() {
        let a = lanza(["PRUEBA_MODO": "objetivos", "PRUEBA_PELI": "trix400", "PRUEBA_CAM": "compacta", "PRUEBA_OPCIONES": "-"]); XCTAssertFalse(a.otherElements["vivo"].exists, "el visor con carrete no viene apagado")
        captura("20-visor-apagado")
        a.buttons.matching(NSPredicate(format: "label CONTAINS 'Ver tus carretes'")).firstMatch.tap(); sleep(1); a.buttons["Opciones"].tap(); sleep(1)
        let s = a.switches["Ver el carrete en el visor"]; XCTAssertEqual(s.value as? String, "0"); toca(s); sleep(1); XCTAssertEqual(s.value as? String, "1"); captura("20-opciones-visor")
        a.buttons["Cerrar"].firstMatch.tap(); sleep(1); a.buttons["Cámara"].tap()
        XCTAssert(a.descendants(matching: .any)["vivo"].waitForExistence(timeout: 20), "no aparece el visor con el carrete"); sleep(2); captura("20-visor-trix")
        boton(a, 48).tap(); sleep(2); captura("20-visor-trix-48"); a.buttons["Más luz"].tap(); a.buttons["Más luz"].tap(); sleep(2); captura("20-visor-trix-mas"); a.buttons["Disparar"].tap(); XCTAssert(a.buttons["asoma"].waitForExistence(timeout: 40)); captura("20-visor-disparo"); print("ZOOM visor: bien")
    }
    /// El carrete completo: la película en grande, que se pasa con el dedo, y la hoja. Antes hay que tener uno revelado.
    func testTerminado() {
        let a = lanza(["PRUEBA_MODO": "copias", "PRUEBA_OPCIONES": "completo"]); let n = a.buttons["Negativos"]; XCTAssert(n.waitForExistence(timeout: 15)); n.tap(); sleep(6); captura("21-negativos")
        let p = a.descendants(matching: .any)["pelicula"], cual = a.staticTexts["cual"]; XCTAssert(p.exists); XCTAssertEqual(cual.label, "1 de 9"); print("ZOOM película", Int(p.frame.width), "x", Int(p.frame.height), "de", Int(a.frame.width)); XCTAssertGreaterThan(p.frame.width, a.frame.width - 2, "la película no va de borde a borde")
        p.swipeLeft(); sleep(2); XCTAssertEqual(cual.label, "2 de 9", "no pasa al siguiente"); captura("21-negativos-2"); p.swipeRight(); sleep(2); XCTAssertEqual(cual.label, "1 de 9")
        let otra = a.buttons["Ir a la foto 4"]; XCTAssert(otra.exists); otra.tap(); sleep(3); XCTAssertEqual(cual.label, "4 de 9", "el índice no salta"); captura("21-negativos-4")
        a.buttons["Abrir la foto"].tap(); sleep(2); XCTAssert(a.buttons["Sin papel"].exists, "no abre la foto"); XCTAssert(a.staticTexts["4 de 9"].exists, "abre otra foto que no es la 4"); a.buttons["Cerrar"].firstMatch.tap(); sleep(1); XCTAssertEqual(cual.label, "4 de 9")
        a.buttons["Hoja"].tap(); XCTAssert(a.buttons["Guardar la hoja en Fotos"].waitForExistence(timeout: 90), "no sale la hoja"); sleep(2); captura("21-hoja"); print("ZOOM terminado: bien")
    }
    /// El álbum: iOS pregunta, se le da acceso completo, y las copias tienen que acabar dentro.
    func testAlbum() {
        let a = lanza(["PRUEBA_MODO": "album", "PRUEBA_OPCIONES": "-"]), s = XCUIApplication(bundleIdentifier: "com.apple.springboard"), si = s.buttons["Permitir acceso total"]
        if si.waitForExistence(timeout: 40) { captura("27-permiso"); si.tap() } else { print("ZOOM álbum: iOS no pregunta") }
        let u = (e["SALIDA"] ?? "") + "/dedos.txt"; var t = ""; for _ in 0..<60 { sleep(2); t = (try? String(contentsOfFile: u, encoding: .utf8)) ?? ""; if t.contains("ÁLBUM LISTO") { break } }
        for l in t.split(separator: "\n") where l.contains("ÁLBUM") { print("ZOOM", l) }
        XCTAssert(t.contains("1 álbumes «Carrete» con 2"), "las dos fotos no están en el álbum"); XCTAssert(t.contains(" / 1 álbumes «") && t.contains("» con 1"), "no sale el álbum de ese carrete"); XCTAssert(t.contains("copias nuevas: 1\n"), "dos toques seguidos guardan la foto dos veces"); _ = a.exists
        let f = XCUIApplication(bundleIdentifier: "com.apple.mobileslideshow"); f.launch(); sleep(4); for _ in 0..<3 where f.buttons["Continuar"].exists { f.buttons["Continuar"].tap(); sleep(3) }; captura("27-fotos"); f.swipeUp(); sleep(2); captura("27-fotos-2"); f.terminate()
    }
    /// Papeles y luz en una foto.
    func testPapel() {
        let a = lanza(["PRUEBA_MODO": "foto", "PRUEBA_OPCIONES": "-"]); let sin = a.buttons["Sin papel"], fuji = a.buttons["Papel Fuji Crystal"]; XCTAssert(sin.waitForExistence(timeout: 15)); sin.tap(); sleep(2); XCTAssert(sin.isSelected); captura("22-sin-papel")
        fuji.tap(); sleep(8); XCTAssert(fuji.isSelected, "no se pone el papel"); captura("22-fuji"); a.buttons["Papel Kodak 2393"].tap(); sleep(8); captura("22-2393"); sin.tap(); sleep(2); XCTAssert(sin.isSelected); captura("22-vuelta")
        // dos papeles seguidos sin esperar: manda el último
        let pre = a.buttons["Papel Kodak Premier"], por = a.buttons["Papel Kodak Portra"]; pre.tap(); por.tap(); XCTAssert(por.isSelected, "no se puede tocar otro papel sin esperar"); captura("22-al-momento"); sleep(8); XCTAssert(por.isSelected); XCTAssertFalse(pre.isSelected); captura("22-portra"); sin.tap(); sleep(1)
        let o = a.buttons["original"]; XCTAssert(o.exists, "no sale el botón de la original"); o.tap(); sleep(1); XCTAssert(a.buttons["Foto normal"].exists); captura("22-original"); a.buttons["Foto normal"].tap(); sleep(6); captura("22-original-guardada"); XCTAssert(a.alerts.firstMatch.waitForExistence(timeout: 30), "no dice nada al guardar la original"); print("ZOOM original:", a.alerts.firstMatch.label); XCTAssertEqual(a.alerts.firstMatch.label, "La original está en Fotos."); a.alerts.buttons["Vale"].tap(); sleep(1)
        a.buttons["luz"].tap(); XCTAssert(a.images["prueba-luz"].waitForExistence(timeout: 60), "no sale la prueba de luz"); captura("22-luz-0"); let mas = a.buttons["luz-mas"]; for _ in 0..<5 { mas.tap() }; XCTAssertEqual(a.staticTexts["pasos"].label, "+2"); sleep(5); captura("22-luz-mas")
        let menos = a.buttons["luz-menos"]; for _ in 0..<9 { menos.tap() }; XCTAssertEqual(a.staticTexts["pasos"].label, "−2"); sleep(5); captura("22-luz-menos"); a.buttons["Dejarla como está"].tap(); sleep(1); XCTAssert(sin.exists); print("ZOOM papel: bien")
    }
    /// Una foto de la galería, sin gastar carrete.
    func testSuelta() {
        let a = lanza(["PRUEBA_MODO": "suelta", "PRUEBA_OPCIONES": "-"]); XCTAssert(a.images["boceto"].waitForExistence(timeout: 90), "no sale la prueba"); sleep(20); captura("23-suelta")
        let tri = a.buttons["Kodak Tri-X 400"].firstMatch; for _ in 0..<9 where tri.frame.maxX > a.frame.width - 10 { let q = a.buttons["Compacta"].coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: -1.6)); q.press(forDuration: 0.05, thenDragTo: q.withOffset(CGVector(dx: -110, dy: 0))); sleep(1) }; tri.tap(); a.buttons["Réflex"].tap(); sleep(6); captura("23-suelta-trix"); a.buttons["Revelar con Tri-X"].tap(); sleep(6); captura("23-suelta-revelando"); XCTAssert(a.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Revelando'")).firstMatch.waitForExistence(timeout: 20), "no se revela")
        a.buttons["Carretes"].firstMatch.tap(); sleep(1); captura("23-carretes-suelta"); XCTAssert(a.staticTexts["Fotos sueltas"].exists); print("ZOOM suelta: bien")
    }
}
