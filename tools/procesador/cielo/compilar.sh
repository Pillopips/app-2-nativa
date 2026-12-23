#!/bin/sh
# Compila el SkyFinder.swift de la app para Linux. Hace falta `swiftc`; si no hay, sirve el de SwiftWasm, que está en GitHub:
#   https://github.com/swiftwasm/swift/releases (swift-wasm-5.10.0-RELEASE-ubuntu22.04_x86_64.tar.gz, 740 MB) → usr/bin/swiftc
# Con ese mismo compilador, `swiftc -frontend -parse nativa/Sources/*.swift` avisa de los errores de escritura de toda la app.
cd "$(dirname "$0")" && mkdir -p ../salida && swiftc -O apoyo.swift ../../../nativa/Sources/SkyFinder.swift main.swift -o ../salida/cielo
