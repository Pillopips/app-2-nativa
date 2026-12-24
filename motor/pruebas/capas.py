# Capas, doble exposición y pincel frente al código ORIGINAL del iPhone.
#   (antes: ../../tools/procesador/build.py y cargo build --release)      python3 capas.py foto.png otra.png [otra2.png]     (fotos de menos de 1024 px)
#   La máscara del pincel se compara aparte, con el BrushMask.swift de la app: pincel.py
from comparar import *
import zlib, tempfile
if __name__ == '__main__':
    foto, *otras = sys.argv[1:]; a = lee(foto); D = tempfile.mkdtemp(); os.environ['CAPAS'] = D; F = {}
    for i, o in enumerate(otras): x = lee(o); n = f'capa-{i}.jpg'; cv2.imwrite(f'{D}/{n}', (x[..., ::-1] * 255).round(), [cv2.IMWRITE_JPEG_QUALITY, 97]); F[n] = cv2.imread(f'{D}/{n}')[..., ::-1].astype(np.float32) / 255
    f0, f1 = 'capa-0.jpg', f'capa-{len(otras) - 1}.jpg'; T = lambda m, **k: dict(kind='photo', img=f0, blend=m, ev=-1.4 if m < 17 else 0, bev=-.4 if m < 17 else 0, **k); E = lambda k, **v: dict(kind=k, over=True, **v)
    x = sujeto = None; from sujeto import mascara; m = mascara(foto, a); H, W = a.shape[:2]; per = Tex(cv2.resize(m, (320, 320), interpolation=cv2.INTER_AREA).astype(np.float32))
    subprocess.run([A + '/../target/release/editor2-prueba', foto, '/tmp/nada.png', '{}'], capture_output=True); per = Tex(np.fromfile('/tmp/s.out', np.float32).reshape(320, 320))
    C1 = {f'toma, modo {k}': dict(layers=[T(k)]) for k in range(15, 23)}
    C1 |= {'tres tomas': dict(layers=[T(15, x=.2, s=.4), {**T(15, rot=20, mono=True), 'img': f1, 'bev': 0}]), 'toma y filtro': dict(filterId='Agfa AU1', layers=[T(16, fx=True, y=.1)]), 'toma, efectos y marco': dict(layers=[T(15)], **G(glow=.4, frStyle=2, frFit=1)), 'toma escondida': dict(layers=[T(15, vis=False)]), 'toma y luna': dict(filterId='Agfa AU1', moon=8, layers=[T(15)])}
    C1 |= {f'foto, mezcla {k}': dict(layers=[E('photo', img=f0, op=.7, blend=k)]) for k in (0, 1, 2, 3, 4, 13)}
    C1 |= {'foto girada': dict(layers=[E('photo', img=f0, op=.8, blend=0, s=-1, rot=30, x=.15, y=-.1, fx=True, mono=True)]), 'filtro': dict(layers=[E('look', look='Agfa AU1', op=.5)]), 'filtro sobre filtro': dict(filterId='P5 (VSCO)', layers=[E('look', look='Agfa AU1', op=.6, blend=3)], **G(exposure=.3)),
           'fuga aleatoria': dict(layers=[E('leak', type=6, seed=1234, hue=20, angle=30, op=.8, blend=2), E('leak', type=6, seed=77, hue=200, op=.8, blend=2)]), 'fuga': dict(layers=[E('leak', type=2, hue=20, angle=30, op=.8, blend=2)]), 'tres capas': dict(filterId='Agfa AU1', layers=[E('look', look='P5 (VSCO)', op=.5), E('photo', img=f0, op=.5, blend=2, s=-.5), E('leak', type=1, amt=.7, op=.9, blend=2)]),
           'capas y marco': dict(layers=[E('look', look='Agfa AU1', op=.7), E('photo', img=f0, op=.6, blend=2)], **G(frStyle=2, frFit=1)), 'capas y marco dentro': dict(layers=[E('look', look='Agfa AU1', op=.7)], **G(frStyle=1, frFit=0)), 'capa y recorte': dict(geo=dict(angle=7, aspect='1:1'), layers=[E('look', look='Agfa AU1', op=.7), E('photo', img=f0, op=.5, blend=1)]), 'capa y toma': dict(filterId='Agfa AU1', layers=[T(15), E('look', look='P5 (VSCO)', op=.5)])}
    p = []; ex = '--exporta' in otras
    for n, e in C1.items(): mide(n, original(a, e, F, persona=per if 'modo 22' in n and (m > .5).mean() > .002 else None), nuestro(foto, e), p)
    # el pincel: una máscara cualquiera, con aclarar y oscurecer
    y, xx = np.mgrid[0:H, 0:W].astype(np.float32); ms = np.clip(np.sin(xx / 60) * np.cos(y / 45), -1, 1); b = np.round(ms * 127).astype(np.int8); q = b.astype(np.float32) / 127; z = zlib.compressobj(5, zlib.DEFLATED, -15); mf = D + '/m.bin'
    open(mf, 'wb').write(b'PMSK' + W.to_bytes(4, 'little') + H.to_bytes(4, 'little') + z.compress(b.tobytes() + bytes(W * H)) + z.flush()); os.environ['MASCARA'] = mf; r8 = lambda v: np.round(np.clip(v, 0, 1) * 255) / 255; mt = Tex(np.dstack([r8(q), r8(-q), 0 * q, 0 * q + 1]).astype(np.float32))
    for n, e in {'pincel': {}, 'pincel y filtro': dict(filterId='Agfa AU1', moon=0), 'pincel, efectos y marco': G(glow=.4, halation=.3, frStyle=1, frFit=1), 'pincel y toma': dict(layers=[T(15)]), 'pincel y capa': dict(filterId='P5 (VSCO)', moon=0, layers=[E('look', look='Agfa AU1', op=.5)]), 'pincel y recorte': dict(geo=dict(angle=7, aspect='1:1', flip=True))}.items(): mide(n, original(a, e, F, mt), nuestro(foto, e), p)
    print('peor media:', *max(p))
