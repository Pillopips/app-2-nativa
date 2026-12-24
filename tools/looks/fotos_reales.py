# Fotos de verdad (libres, casi todas de Unsplash) para probar los looks: vienen dentro de paquetes públicos de npm. Los looks se enseñan
# SIEMPRE sobre fotos así; las escenas dibujadas de escenas/ engañan (tapaban la piel azul, las luces moradas y la luna a medio pintar).
# uso: python3 fotos_reales.py carpeta   (con npm y Pillow)
import subprocess, shutil, sys, os, glob
from PIL import Image, ImageOps
OUT = sys.argv[1]; T = os.path.join(OUT, "npm"); os.makedirs(T, exist_ok=True)
F = {"soft-ui-design-system": [("jersey", "assets/img/brooke.jpg", (0, 0, 1, .95)), ("gorra", "assets/img/blog7-1.jpg", (.18, 0, .88, 1)), ("azul", "assets/img/ivancik.jpg", (.1, 0, .9, 1))],
     "startbootstrap-one-page-wonder": [("guitarra", "dist/assets/img/02.jpg", (.1, 0, .9, 1))],
     "blk-design-system": [("neon", "assets/img/lora.jpg", (0, 0, 1, 1)), ("taxi", "assets/img/mark-finn.jpg", (.28, 0, .86, 1)), ("puente", "assets/img/fabien-bazanegue.jpg", (.2, 0, .72, 1))],
     "argon-design-system-free": [("tokio", "assets/img/theme/img-1-1200x1000.jpg", (.1, 0, .78, 1)), ("luces", "assets/img/theme/img-2-1200x1000.jpg", (.1, 0, .9, 1)), ("skate", "assets/img/faces/brooke-cagle.jpg", (0, 0, 1, 1))],
     "now-ui-kit-react": [("acantilado", "src/assets/img/login.jpg", (.42, .02, .9, 1)), ("palmeras", "src/assets/img/bg5.jpg", (.4, 0, 1, 1)), ("salon", "src/assets/img/bg6.jpg", (.2, 0, .8, 1))],
     "paper-kit-2": [("rio", "assets/img/daniel-olahh.jpg", (0, 0, .6, 1)), ("venecia", "assets/img/joshua-stannard.jpg", (.1, 0, .68, 1)), ("coche", "assets/img/ilya-yakover.jpg", (0, 0, 1, 1))],
     "material-kit-react": [("lago", "src/assets/img/bg2.jpg", (.2, 0, .7, 1))]}
for p, fs in F.items():
    d = os.path.join(T, p); os.makedirs(d, exist_ok=True)
    subprocess.run([shutil.which("npm"), "pack", p, "--silent"], cwd=d, capture_output=True)
    for t in glob.glob(d + "/*.tgz"): subprocess.run(["tar", "xzf", os.path.basename(t)], cwd=d)
    for n, f, c in fs:
        im = ImageOps.exif_transpose(Image.open(f"{d}/package/{f}")).convert("RGB"); w, h = im.size
        im = im.crop((int(c[0] * w), int(c[1] * h), int(c[2] * w), int(c[3] * h))); k = 1600 / max(im.size)
        im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS).save(f"{OUT}/{n}.png"); print(n, end=" ")
