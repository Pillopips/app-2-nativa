# La máscara del pincel frente al BrushMask.swift de la app (antes: tools/procesador/pincel/compilar.sh y cargo build --release).
import numpy as np, random, subprocess, os
A = os.path.dirname(os.path.abspath(__file__)); r = random.Random(3); mal = 0
for w, h in ((900, 600), (4000, 3000), (601, 2300)):
    k = min(1, 2048 / max(w, h)); mw, mh = max(1, int(w * k + .5)), max(1, int(h * k + .5)); l = []
    for i in range(6): R = r.uniform(.04, .12) * max(mw, mh); p = [r.uniform(0, mw), r.uniform(0, mh)]; q = p[:]; [q.extend([(q := q)[-2] + r.gauss(0, R), q[-1] + r.gauss(0, R)]) for _ in range(25)]; l.append(f"{r.choice('LD')} {R:.4f} " + ' '.join(f'{v:.3f}' for v in q))
    z = []; R = .08 * max(mw, mh)                                   # rellenar un cielo en zigzag
    for j in range(8): y = R + j * R * .9; z += ([0, y, mw, y] if j % 2 == 0 else [mw, y, 0, y])
    l.append(f'D {R:.4f} ' + ' '.join(f'{v:.3f}' for v in z)); open('/tmp/t.txt', 'w').write('\n'.join(l))
    a = subprocess.run([A + '/../target/release/editor2-prueba', '--pincel', str(w), str(h), '/tmp/t.txt', '/tmp/r.f32'], capture_output=True, text=True); b = subprocess.run([A + '/../../tools/procesador/salida/pincel', str(w), str(h), '/tmp/t.txt', '/tmp/s.f32'], capture_output=True, text=True); assert not a.returncode and not b.returncode, a.stderr + b.stderr
    x, y = np.fromfile('/tmp/r.f32', np.float32), np.fromfile('/tmp/s.f32', np.float32); d = np.abs(x - y).max(); mal += d > 1e-6; print(w, h, x.shape == y.shape, 'pintado', round(float((np.abs(y) > .01).mean()), 3), 'diferencia máxima', d, a.stdout.strip())
print('PINCEL bien' if not mal else 'PINCEL MAL')
