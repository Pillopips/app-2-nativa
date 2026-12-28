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
        let s = a.switches.firstMatch; XCTAssertEqual(s.value as? String, "0", "el x3 no viene apagado"); s.switches.firstMatch.exists ? s.switches.firstMatch.tap() : s.tap(); sleep(1); XCTAssertEqual(s.value as? String, "1"); captura("13-opciones-tocadas")
        a.buttons["Cerrar"].firstMatch.tap(); sleep(1); a.buttons["Cámara"].tap(); sleep(1); XCTAssert(boton(a, 77).exists, "el x3 no aparece al activarlo"); print("ZOOM opciones: bien")
    }
}
