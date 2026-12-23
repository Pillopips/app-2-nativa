# Baja RAW de muestra de varias cámaras, de repositorios públicos de GitHub hechos para probar programas. Solo se usan durante la prueba.
# (raw.pixls.us sería lo natural, pero no deja conectar desde GitHub.)   uso: python3 muestras.py <carpeta>
import subprocess, sys, os, urllib.parse
from concurrent.futures import ThreadPoolExecutor
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
I, M, C, D = "immich-app/test-assets", "drewnoakes/metadata-extractor-images", "lclevy/canon_cr3", "darktable-org/darktable-tests"
R = {"apple-iphone15pro": (I, "formats/raw/Apple/iPhone_15_Pro/Apple_iPhone15_pro_jpegxl_linear_no_opcodes.dng"),
     "canon-30d": (I, "formats/raw/Canon/EOS_30D.CR2"), "canon-70d": (I, "formats/raw/Canon/EOS_70D.CR2"), "canon-g12": (I, "formats/raw/Canon/PowerShot_G12.CR2"),
     "canon-m50": (C, "samples/canon_eos_m50_02.cr3"), "canon-r3": (M, "cr3/Canon EOS R3.cr3"), "canon-cr3-36": (M, "cr3/IMG_0036.CR3"),
     "fuji-x100v": (I, "formats/raw/Fujifilm/X100V_compressed.RAF"), "fuji-xtrans": (D, "images/mire1-xtrans.raf"), "fuji-xtrans4": (D, "images/xtransIV.raf"),
     "nikon-d700": (I, "formats/raw/Nikon/D700/philadelphia.nef"), "nikon-d80": (I, "formats/raw/Nikon/D80/glarus.nef"), "nikon-d810": (M, "nef/Nikon D810.nef"), "nikon-d5100": (M, "nef/Nikon D5100.nef"),
     "sony-a6300": (I, "formats/raw/Sony/ILCE-6300/12bit-compressed-(3_2).arw"), "sony-a7ii": (I, "formats/raw/Sony/ILCE-7M2/14bit-uncompressed-(3_2).arw"),
     "sony-a7iii": (M, "arw/Sony ILCE-7M3 (A7M3).arw"), "sony-a7iv": (M, "arw/Sony ILCE-7M4 (A7M4).ARW"),
     "panasonic-gh4": (I, "formats/raw/Panasonic/DMC-GH4/4_3.rw2"), "ricoh-gr3": (I, "formats/raw/Ricoh/GR3/Ricoh_GR3-450.DNG"), "ricoh-gr": (M, "dng/Ricoh GR.dng"),
     "olympus-em10": (M, "orf/Olympus E-M10.orf"), "om-1": (M, "orf/OM Sytem OM-1.orf"), "om-tg7": (M, "orf/OM System TG-7.ORF"),
     "samsung-s24": (I, "formats/raw/Samsung/Galaxy_S24/Samsung_Galaxy_S24_12_MB_T_16bit_jpegxl.dng"), "google-nexus5x": (M, "dng/LG Nexus 5X.dng"),
     "dji-phantom4": (M, "dng/DJI Phantom 4 (1).dng"), "leica-t": (M, "dng/Leica T (Typ 701).dng"), "pentax-qs1": (M, "dng/Pentax QS1.dng")}

def baja(n):
    r, p = R[n]; f = f"{OUT}/{n}{os.path.splitext(p)[1].lower()}"
    ok = subprocess.run(["curl", "-sfL", "--retry", "3", "-o", f, f"https://raw.githubusercontent.com/{r}/HEAD/" + urllib.parse.quote(p)]).returncode == 0
    return f"{'OK' if ok and os.path.getsize(f) > 1_000_000 else 'SIN'} {n}"
with ThreadPoolExecutor(6) as ex:
    for l in ex.map(baja, R): print(l)
