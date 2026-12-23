# Compara cielo.rs con el SkyFinder.swift de verdad (antes: sh ../../tools/procesador/cielo/compilar.sh ; cargo build --release).   python3 cielo.py foto.png …
import sys, os, subprocess, numpy as np, cv2
A = os.path.dirname(os.path.abspath(__file__)); peor = 0
for f in sys.argv[1:]:
    a = cv2.imread(f)[..., ::-1].astype(np.float32) / 255; w = 256; h = round(a.shape[0] * 256 / a.shape[1]); p = np.dstack([cv2.resize(a, (w, h), interpolation=cv2.INTER_AREA), np.ones((h, w), np.float32)]); p.tofile('/tmp/c.f32')
    su = np.zeros((h, w), np.float32); su[h // 2:, w // 3:w // 2] = 1; su.tofile('/tmp/su.f32')
    for q in ([], ['/tmp/su.f32']):
        r = [(lambda z: z.stdout.strip().split('\n')[-1] if z.returncode == 0 else f'FALLO {z.returncode} {z.stderr[:300]}')(subprocess.run(c + [str(w), str(h), '/tmp/c.f32', o] + q, capture_output=True, text=True)) for c, o in (([A + '/../../tools/procesador/salida/cielo'], '/tmp/o1.f32'), ([A + '/../target/release/editor2-prueba', '--cielo'], '/tmp/o2.f32'))]
        if 'sin cielo' in r: print(os.path.basename(f), 'con sujeto' if q else '', *r, sep=' | '); assert r[0] == r[1]; continue
        x, y = (np.fromfile(o, np.float32) for o in ('/tmp/o1.f32', '/tmp/o2.f32')); n = w * h; d = np.abs(x - y); m = [d[:4 * n].max(), d[4 * n:5 * n].max(), d[5 * n:].max()]; peor = max(peor, *m); print(f"{os.path.basename(f):24s} {'sujeto' if q else '      '} {r[0]} | {r[1]} | dif máx color {m[0]:.4f} alcance {m[1]:.4f} luna {m[2]:.4f}")
print('peor', peor)
