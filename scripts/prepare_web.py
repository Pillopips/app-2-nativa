#!/usr/bin/env python3
"""Copia el editor (web/*.html) a la carpeta de la app como index.html y le añade el puente nativo.
Uso: python3 scripts/prepare_web.py <carpeta_destino>"""
import pathlib, shutil, sys

dest = pathlib.Path(sys.argv[1])
dest.mkdir(parents=True, exist_ok=True)
web = pathlib.Path('web')
cands = [web / 'index.html', web / 'editor-fotos-hdr.html'] + sorted(p for p in web.glob('*.html'))
src = next((p for p in cands if p.exists()), None)
if src is None:
    sys.exit('ERROR: falta el editor. Sube editor-fotos-hdr.html a la carpeta web/ del repositorio.')
html = src.read_text(encoding='utf-8')
tag = '<script src="native-bridge.js"></script>'
if tag not in html:
    i = html.rfind('</body>')
    if i < 0:
        sys.exit('ERROR: el HTML del editor no tiene </body>')
    html = html[:i] + tag + html[i:]
(dest / 'index.html').write_text(html, encoding='utf-8')
shutil.copy(web / 'native-bridge.js', dest / 'native-bridge.js')
print('Editor preparado desde', src, '->', dest, '(%d bytes)' % len(html))
