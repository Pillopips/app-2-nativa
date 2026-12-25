import XCTest

/// Dedos de verdad sobre el zoom: pellizcar, arrastrar por los botones y tocarlos.
final class Zoom: XCTestCase {
    private let e = ProcessInfo.processInfo.environment
    private func abre(_ cam: String) -> XCUIApplication {
        continueAfterFailure = true
        let a = XCUIApplication(); a.launchEnvironment = ["PRUEBA_MODO": "objetivos", "PRUEBA_CAM": cam, "PRUEBA_VISOR": e["PRUEBA_VISOR"] ?? "", "PRUEBA_SALIDA": e["SALIDA"] ?? ""]; a.launch(); sleep(3); return a
    }
    private func letrero(_ a: XCUIApplication) -> String {
        let t = a.staticTexts.matching(NSPredicate(format: "label ENDSWITH ' mm'")).firstMatch
        return t.waitForExistence(timeout: 10) ? t.label : "?"
    }
    private func mm(_ s: String) -> Int { Int(s.split(separator: " ").dropLast().last ?? "") ?? -1 }
    private func captura(_ n: String) { if let d = e["SALIDA"] { try? XCUIScreen.main.screenshot().image.jpegData(compressionQuality: 0.8)?.write(to: URL(fileURLWithPath: d + "/" + n + ".jpg")) } }

    func testCompacta() {
        let a = abre("compacta"); XCTAssertEqual(mm(letrero(a)), 35); var v: [Int] = []
        let z = a.otherElements["zona"]; XCTAssert(z.exists)
        for k in [1.2, 1.2, 0.7, 0.7, 3.0, 0.5] { let antes = v.last ?? 35; z.pinch(withScale: k, velocity: k > 1 ? 0.6 : -0.6); sleep(1); v.append(mm(letrero(a))); print("ZOOM compacta, pellizco x\(k):", antes, "->", letrero(a))
            if k > 1 { XCTAssertGreaterThanOrEqual(v.last!, antes) } else { XCTAssertLessThan(v.last!, max(antes, 36), "no cierra el zoom") }
            if v.count == 1 { captura("8-zoom-compacta") } }
        XCTAssert(v.allSatisfy { (35...105).contains($0) }); XCTAssert(v.contains { ![35, 50, 70, 105].contains($0) }, "solo pasa por los botones")
        a.buttons["Zoom a 35 milímetros"].tap(); sleep(1); XCTAssertEqual(mm(letrero(a)), 35)
        a.buttons["Zoom a 35 milímetros"].press(forDuration: 0.05, thenDragTo: a.buttons["Zoom a 70 milímetros"]); sleep(1); let d = letrero(a); print("ZOOM compacta, arrastrando por los botones:", d); XCTAssertGreaterThan(mm(d), 40)
        a.buttons["Zoom a 105 milímetros"].tap(); sleep(1); XCTAssertEqual(mm(letrero(a)), 105)
    }
    func testReflex() {
        let a = abre("reflex"); XCTAssertEqual(letrero(a), "Réflex, 50 mm")
        a.otherElements["zona"].pinch(withScale: 1.2, velocity: 0.6); sleep(1); let z = letrero(a); print("ZOOM réflex, pellizco:", z); captura("9-zoom-reflex"); XCTAssert(z.hasPrefix("Réflex, zoom a "))
        a.buttons["Objetivo de 85 milímetros"].tap(); sleep(1); print("ZOOM réflex, botón 85:", letrero(a)); XCTAssertEqual(letrero(a), "Réflex, 85 mm")
    }
}
