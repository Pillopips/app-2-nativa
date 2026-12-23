#!/bin/sh
# Compila Luna.swift para Linux (el compilador, como en cielo/compilar.sh) para compararlo con luna.py y luna.rs.
cd "$(dirname "$0")" && mkdir -p ../salida && swiftc -O ../../../nativa/Sources/Luna.swift main.swift -o ../salida/luna
