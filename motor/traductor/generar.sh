#!/bin/sh
# Vuelve a sacar los sombreadores de Android y PC a partir de los del iPhone. Hace falta: python3, Rust y `cargo install naga-cli`.
set -e
cd "$(dirname "$0")"
T=${TMPDIR:-/tmp}/e2-glsl; rm -rf "$T"
python3 metal2glsl.py "$T"
(cd glsl && cargo build -q --release)
glsl/target/release/glsl "$T"/*.comp
for f in "$T"/*.spv; do ${NAGA:-naga} "$f" ../shaders/"$(basename "$f" .spv)".wgsl >/dev/null; done
cp "$T"/kernels.json ../shaders/
ls ../shaders/*.wgsl | wc -l
