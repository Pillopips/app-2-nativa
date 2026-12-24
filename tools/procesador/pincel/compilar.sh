#!/bin/sh
# Compila el BrushMask.swift de la app para Linux, sin la parte de Metal ni la de comprimir (con `swiftc`: ver ../cielo/compilar.sh).
cd "$(dirname "$0")" && mkdir -p ../salida
sed -e '/^import Compression/d' -e '/^import Metal/d' -e '/private var tex: MTLTexture?/d' -e '/MARK: textura para el sombreador/,$d' ../../../nativa/Sources/BrushMask.swift > ../salida/BrushMask.swift; echo '}' >> ../salida/BrushMask.swift
swiftc -O ../salida/BrushMask.swift main.swift -o ../salida/pincel
