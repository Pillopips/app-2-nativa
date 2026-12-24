# ¿Se ajusta primero la foto y después se le pone el filtro? Ajustar y filtrar de una vez tiene que dar lo mismo que ajustar la foto, guardarla,
# volver a abrirla y ponerle el filtro. (Comparar con el iPhone no basta: hasta la 0.43 los tres lo hacían al revés y salían «iguales».)
#   python3 ../../tools/procesador/build.py ; python3 orden.py foto1.png [foto2.png …]          (con el código del iPhone)
#   … --motor        lo mismo con el motor de Android y PC (antes, cargo build --release)
from comparar import *
AJ = {'exposición −': G(exposure=-.8), 'exposición +': G(exposure=.6), 'balance': G(temp=.5, tint=-.3), 'altas luces y sombras': G(highlights=-.8, shadows=.5), 'blancos y negros': G(whites=.4, blacks=-.4), 'contraste': G(contrast=.5), 'saturación': G(saturation=-.6, vibrance=.4),
      'tono de piel': G(skin=-1), 'HSL': G(hslH0=.5, hslS3=-.6, hslL5=.5), 'suavizar luces': G(rolloff=.6), 'todo a la vez': G(exposure=-.4, temp=.3, highlights=-.5, contrast=.3, saturation=.3, skin=.5)}
FI = ['Agfa AU1', 'P5 (VSCO)', 'Fuji FP1', 'Kodak KP1'] if any(f['id'] == 'Kodak KP1' for f in FIL) else [f['id'] for f in FIL][:200:50]
if __name__ == '__main__':
    motor = '--motor' in sys.argv; mal = 0; tmp = f'/tmp/orden-{os.getpid()}.png'
    def hace(foto, a, e): return nuestro(foto, e) if motor else original(a, e)
    for foto in [x for x in sys.argv[1:] if not x.startswith('--')]:
        a = lee(foto); print(os.path.basename(foto))
        for n, e in AJ.items():
            b = np.round(np.clip(hace(foto, a, e), 0, 1) * 255) / 255; cv2.imwrite(tmp, np.round(b * 255).astype(np.uint8)[..., ::-1]); d = []
            for f in FI: d.append(np.abs(hace(foto, a, {**e, 'filterId': f, 'moon': 0}) - hace(tmp, b.astype(np.float32), dict(filterId=f, moon=0))) * 255)
            m = max(x.mean() for x in d); q = max(np.quantile(x, .99) for x in d); ok = m < 1.5 and q < 8; mal += not ok; print(f'  {n:24s} media {m:.2f}   99 % por debajo de {q:.0f}   {"bien" if ok else "MAL"}')
    print('ORDEN bien' if not mal else f'ORDEN MAL en {mal}'); sys.exit(mal > 0)
