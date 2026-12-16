#!/usr/bin/env python3
"""Junta un .metal con sus #include "x.h" locales en un solo texto (para compilarlo en el iPhone con makeLibrary(source:)).
Uso: bundle_shaders.py entrada.metal salida.metal"""
import re, sys, os

def expand(path, seen):
    out = []
    base = os.path.dirname(path)
    for line in open(path, encoding="utf-8"):
        m = re.match(r'\s*#include\s+"([^"]+)"', line)
        if m:
            inc = os.path.normpath(os.path.join(base, m.group(1)))
            if inc not in seen:
                seen.add(inc)
                out.append(f"// ---- {m.group(1)} ----\n")
                out.extend(expand(inc, seen))
            continue
        if re.match(r'\s*#pragma\s+once', line):
            continue
        out.append(line)
    return out

src, dst = sys.argv[1], sys.argv[2]
open(dst, "w", encoding="utf-8").write("".join(expand(src, {os.path.normpath(src)})))
