#!/usr/bin/env python3
"""Abre y exporta los RAW de muestra (29 cámaras) con el motor y dice cómo ha ido cada uno.
uso: python3 tools/raw/muestras.py /tmp/raws; python3 motor/pruebas/raw.py /tmp/raws [carpeta con las láminas de Apple]
Las láminas salen en el registro del workflow «Prueba de RAW» (entre LAMINA y LAMINA-FIN): JPG de la cámara | la app de iPhone | con un filtro.
Se compara en pequeño: con la misma exposición, los colores medios quedan a unos 3 puntos de 255. La exposición sale del JPG de la cámara y la de Apple no siempre es esa."""
import glob, os, subprocess, sys, tempfile
import numpy as np
from PIL import Image, ImageFilter
AQUI = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(AQUI, "../target/release/editor2-prueba"); D = tempfile.mkdtemp(); mal = 0
P3 = np.array([[1.2249401, -.2249404, 0], [-.0420569, 1.0420571, 0], [-.0196376, -.0786361, 1.0982735]])
lin = lambda v: np.where(v <= .04045, v / 12.92, ((v + .055) / 1.055) ** 2.4); enc = lambda v: np.where(v <= .0031308, 12.92 * v, 1.055 * np.clip(v, 1e-9, None) ** (1 / 2.4) - .055)
for f in sorted(glob.glob(sys.argv[1] + "/*")):
    n = os.path.splitext(os.path.basename(f))[0]; o = f"{D}/{n}.jpg"; r = subprocess.run([P, f, o, "{}", "1632"], capture_output=True, text=True)
    if not os.path.exists(o): print(f"{n:20s} MAL {r.stderr[-160:]}"); mal += 1; continue
    im = Image.open(o); p3 = "p3=true" in r.stdout; t = f"{n:20s} {im.size} {'' if p3 else 'JPG de la cámara '}{[l for l in r.stdout.splitlines() if l.startswith('exportar')][0]}"; ref = os.path.join(sys.argv[2], n + ".jpg") if len(sys.argv) > 2 else ""
    if ref and os.path.exists(ref):
        L = Image.open(ref).convert("RGB"); w = round(300 * im.width / im.height); a = L.crop((max(0, L.width - 8 - 2 * w), 0, L.width - 8 - w, 300)); g = lambda i: np.asarray(i.resize((w // 4, 75), Image.BOX).filter(ImageFilter.GaussianBlur(1)), float) / 255
        m = g(im.convert("RGB")); m = enc(np.clip(lin(m) @ P3.T, 0, 1)) if p3 else m; d = (m - g(a)) * 255; t += f" · frente a Apple: {np.abs(d).mean():.1f} de media, por color {d.mean((0, 1)).round(1)}"
    print(t, flush=True)
sys.exit(mal > 0)
