# Baja un RAW libre (CC0) por cámara de raw.pixls.us, por rsync (la vía que el propio sitio ofrece para pruebas automáticas).
# uso: python3 muestras.py <carpeta>
import subprocess, sys, os, re
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True); URL = "rsync://raw.pixls.us/data/"
# (nombre de la prueba, carpeta del fabricante, modelos por orden de preferencia, extensión)
CAMS = [("iphone", "Apple", ["iPhone 15 Pro", "iPhone 14 Pro", "iPhone 13 Pro", "iPhone 12 Pro"], "dng"),
        ("fuji", "Fujifilm", ["X-T5", "X-H2", "X100V", "X-T4", "X-T3", "X-T30"], "raf"),
        ("fuji-x100", "Fujifilm", ["X100F", "X-E3", "X-T20", "X-Pro2", "X-T2"], "raf"),
        ("canon-cr3", "Canon", ["EOS R6", "EOS R5", "EOS R", "EOS RP", "EOS M50"], "cr3"),
        ("canon-cr2", "Canon", ["EOS 5D Mark IV", "EOS 80D", "EOS 6D", "EOS 5D Mark III"], "cr2"),
        ("sony", "Sony", ["ILCE-7M4", "ILCE-7M3", "ILCE-7RM3", "ILCE-6400", "ILCE-6000"], "arw"),
        ("nikon-z", "Nikon", ["Z f", "Z 6_2", "Z 6", "Z 7", "Z 50"], "nef"),
        ("nikon-d", "Nikon", ["D850", "D750", "D780", "D5600", "D610"], "nef"),
        ("panasonic", "Panasonic", ["DC-S5", "DC-G9", "DC-GH5", "DMC-GX85"], "rw2"),
        ("olympus", "Olympus", ["E-M1MarkIII", "E-M1MarkII", "E-M10MarkIII", "E-M5MarkII"], "orf"),
        ("pixel", "Google", ["Pixel 7 Pro", "Pixel 7", "Pixel 6", "Pixel 5", "Pixel 4a", "Pixel 3"], "dng"),
        ("samsung", "Samsung", ["SM-S918B", "SM-G998B", "SM-G991B", "SM-G975F"], "dng"),
        ("dji", "DJI", ["FC3582", "FC3411", "FC3170", "FC7303", "L2D-20c"], "dng"),
        ("leica", "Leica", ["LEICA Q2", "Q2", "LEICA M10", "M10", "LEICA SL2"], "dng"),
        ("ricoh", "Ricoh", ["GR III", "RICOH GR III", "GR IIIx", "GR II"], "dng"),
        ("gopro", "GoPro", ["HERO9 Black", "HERO8 Black", "HERO7 Black", "HERO6 Black", "HERO5 Black"], "gpr"),
        ("pentax", "Pentax", ["K-1", "K-3 Mark III", "K-3 II", "K-70", "KP", "K-3"], "pef")]

def ls(path):
    r = subprocess.run(["rsync", "-L", "--list-only", "--timeout=60", URL + path], capture_output=True, text=True)
    out = []
    for l in r.stdout.splitlines():
        m = re.match(r"([dl-])\S+\s+([\d,.]+)\s+\S+\s+\S+\s+(.+?)(?: -> .*)?$", l)
        if m and m[3] != ".": out.append((m[1], int(re.sub(r"\D", "", m[2])), m[3]))
    return out

makers = {n.lower(): n for t, _, n in ls("") if t == "d"}
print("fabricantes:", len(makers))
for name, maker, models, ext in CAMS:
    real = makers.get(maker.lower())
    if not real: print("SIN", name, "no está", maker); continue
    have = {n.lower(): n for _, _, n in ls(real + "/")}
    got = False
    order = [m for m in models if m.lower() in have] or [n for n in have.values() if any(m.split()[0].lower() in n.lower() for m in models)][:4]
    for m in order:
        d = f"{real}/{have.get(m.lower(), m)}/"
        fs = sorted((s, n) for _, s, n in ls(d) if n.lower().endswith("." + ext) and 3_000_000 < s < 110_000_000)
        if not fs: continue
        size, f = fs[len(fs) // 2]
        r = subprocess.run(["rsync", "-L", "--timeout=120", URL + d + f, f"{OUT}/{name}.{ext}"], capture_output=True, text=True)
        if r.returncode == 0:
            print(f"OK {name}: {have.get(m.lower(), m)} · {f} · {size / 1e6:.1f} MB"); got = True; break
    if not got: print("SIN", name)
